if Tibiadrome and Tibiadrome.reset then
	Tibiadrome.reset("The Tibiadrome is being reloaded.", true)
end

Tibiadrome = {
	lever = Position(32289, 32198, 12),
	exit = Position(32295, 32178, 12),
	lobby = Position(32291, 32205, 11),
	counter = Position(32297, 32203, 11),
	zone = Zone("tibiadrome.arena"),
	-- Reserved Tibiadrome range. The last two flags are also read by PlayerTitle.
	keys = {
		start = 64080,
		cooldown = 64081,
		health = 64082,
		mana = 64083,
		rotation = 64084,
		claimed = 64085,
		points = 64086,
		pending = 64087,
		champion = 64091,
		rain = 64092,
	},
	modifiers = {
		{ name = "Somersault", hint = "Melee opponents can leap to the most distant player." },
		{ name = "Going Down With Me", hint = "Keep clear of the player landing the final hit." },
		{ name = "Exploding Corpses", hint = "Dying monsters hit nearby players." },
		{ name = "That Escalated Quickly", hint = "Wounded monsters strike five waves harder." },
		{ name = "The Floor is Lava", hint = "Leave marked squares before they erupt." },
		{ name = "Beam Me Up!", hint = "Marked squares teleport you." },
		{ name = "Tanked Up", hint = "Marked squares make you drunk and vulnerable." },
		{ name = "Sown Sorrow", hint = "Step on the seed within six seconds to prevent fear." },
		{ name = "Bad Roots", hint = "Step on the seed within six seconds to prevent rooting." },
	},
}

local D = Tibiadrome
local keys = D.keys

function D.isFighting(player)
	local entry = D.run and D.run.players[player:getId()]
	return entry and entry.guid == player:getGuid() and entry.session == player:getLastLoginSaved()
end

function D.value(player, key)
	return math.max(0, player:getStorageValue(key))
end

function D.object(position, id)
	local tile = Tile(position)
	return tile and tile:getItemById(id)
end

-- Count local calendar days so a daylight saving change does not shift server save.
function D.rotation(now)
	local date = os.date("*t", now)
	local hour, minute, second = configManager.getString(configKeys.GLOBAL_SERVER_SAVE_TIME):match("^(%d+):(%d+):?(%d*)")
	local cutoff = (tonumber(hour) or 10) * 3600 + (tonumber(minute) or 0) * 60 + (tonumber(second) or 0)
	local before = date.hour * 3600 + date.min * 60 + date.sec < cutoff
	local noon = os.time({ year = date.year, month = date.month, day = date.day, hour = 12 })
	local anchor = os.time({ year = 2026, month = 12, day = 9, hour = 12 })
	local days = math.floor(os.difftime(noon, anchor) / 86400 + 0.5)
	return 1000 + math.floor((days - (before and 1 or 0)) / 14)
end

function D.modifierPair(rotation)
	-- A stable pair for every server restart, with no duplicate within a rotation.
	local first = (rotation * 7) % #D.modifiers + 1
	local second = (first + rotation % (#D.modifiers - 1)) % #D.modifiers + 1
	return { first, second }
end

function D.modifierText(rotation)
	local lines = {}
	for _, id in ipairs(D.modifierPair(rotation)) do
		local modifier = D.modifiers[id]
		lines[#lines + 1] = modifier.name .. " - " .. modifier.hint
	end
	return table.concat(lines, "\n")
end

function D.record(run, players)
	local values = {}
	for _, player in ipairs(players) do
		values[#values + 1] = string.format("(%d,%d,%d,%.0f)", run.rotation, player:getGuid(), run.wave, player:getExperience())
	end
	-- Preserve the XP of the first clear of the highest wave, including on retries.
	return db.query("INSERT INTO tibiadrome_results (rotation, player_id, best, experience) VALUES " .. table.concat(values, ",") .. " ON DUPLICATE KEY UPDATE experience = IF(VALUES(best) > best, VALUES(experience), experience), best = GREATEST(best, VALUES(best))")
end

function D.ranking(rotation, limit)
	local result = db.storeQuery("SELECT r.player_id, r.best, p.name FROM tibiadrome_results r JOIN players p ON p.id = r.player_id WHERE r.rotation = " .. rotation .. " ORDER BY r.best DESC, r.experience ASC, r.player_id ASC" .. (limit and " LIMIT " .. limit or ""))
	local entries = {}
	if result then
		repeat
			entries[#entries + 1] = { id = Result.getNumber(result, "player_id"), best = Result.getNumber(result, "best"), name = Result.getString(result, "name") }
		until not Result.next(result)
		Result.free(result)
	end
	return entries
end

function D.prizes(entries)
	local pool = {}
	for index, entry in ipairs(entries) do
		entry.potions = index <= 5 and 3 or index <= 10 and 2 or index <= 20 and 1 or 0
		if index > 20 then
			-- Weighted sampling without replacement. A larger best wave increases the chance.
			entry.draw = math.random() ^ (1 / entry.best)
			pool[#pool + 1] = entry
		end
	end
	table.sort(pool, function(a, b)
		return a.draw > b.draw
	end)
	for i = 1, math.min(50, math.floor(#pool / 5)) do
		pool[i].potions = 1
	end
end

local function finishRotation(rotation)
	local entries = D.ranking(rotation)
	if #entries == 0 then
		return false
	end
	D.prizes(entries)
	local places, potions = {}, {}
	for place, entry in ipairs(entries) do
		places[place] = string.format("WHEN %d THEN %d", entry.id, place)
		potions[place] = string.format("WHEN %d THEN %d", entry.id, entry.potions)
	end
	-- One atomic statement, including offline players. Retrying cannot increment a score twice.
	return db.query("UPDATE tibiadrome_results r JOIN players p ON p.id = r.player_id SET p.drome_score = p.drome_score + r.best," .. " r.place = CASE r.player_id " .. table.concat(places, " ") .. " END," .. " r.potions = CASE r.player_id " .. table.concat(potions, " ") .. " END" .. " WHERE r.rotation = " .. rotation .. " AND r.place IS NULL")
end

function D.settle(current)
	local last = 0
	while true do
		local result = db.storeQuery("SELECT COALESCE(MIN(rotation), 0) AS oldest FROM tibiadrome_results WHERE place IS NULL AND rotation < " .. current)
		if not result then
			return false
		end
		local oldest = Result.getNumber(result, "oldest")
		Result.free(result)
		if oldest == 0 then
			return true
		end
		if oldest <= last or not finishRotation(oldest) then
			return false
		end
		last = oldest
	end
end

function D.randomPotion()
	return math.random(36723, 36742)
end

function D.claim(player, current)
	local previous = D.value(player, keys.rotation)
	if previous ~= current then
		if previous > 0 then
			player:setStorageValue(keys.start, math.max(0, D.value(player, keys.start) - 5 * (current - previous)))
		end
		player:setStorageValue(keys.rotation, current)
		player:setStorageValue(keys.champion, 0)
	end

	-- Claim cursor, points and pending deliveries are saved with the character's inventory.
	local last = D.value(player, keys.claimed)
	if last < current - 1 then
		local result = db.storeQuery(string.format(
			[[
			SELECT COALESCE(SUM(best), 0) AS waves, COALESCE(SUM(potions), 0) AS rewards,
				COALESCE(MAX(rotation = %d AND place <= 5), 0) AS champion
			FROM tibiadrome_results WHERE player_id = %d AND rotation > %d AND rotation < %d AND place IS NOT NULL
		]],
			current - 1,
			player:getGuid(),
			last,
			current
		))
		if not result then
			return false
		end
		local points = Result.getNumber(result, "waves") * 10
		local potions = Result.getNumber(result, "rewards")
		player:setStorageValue(keys.champion, Result.getNumber(result, "champion"))
		Result.free(result)
		player:setStorageValue(keys.claimed, current - 1)
		if points > 0 then
			player:setStorageValue(keys.points, D.value(player, keys.points) + points)
			player:setStorageValue(keys.pending, D.value(player, keys.pending) + potions)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("You earned %d Drome Points and %d reward potions.", points, potions))
		end
	end
	player:setTitleUnlocked(33, D.value(player, keys.champion) == 1)
	local pending = D.value(player, keys.pending)
	while pending > 0 do
		local inbox = player:getInbox()
		if not inbox or not inbox:addItem(D.randomPotion(), 1, INDEX_WHEREEVER, FLAG_NOLIMIT) then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Make room in your inbox. Your Tibiadrome rewards will be retried on login.")
			break
		end
		pending = pending - 1
		player:setStorageValue(keys.pending, pending)
	end
	return true
end
