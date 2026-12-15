local D = Tibiadrome
local keys = D.keys
if D.reset then
	D.reset("The Tibiadrome is being reloaded.", true)
end

local roster = {
	{ name = "Murmillion", health = 1100 },
	{ name = "Scissorion", health = 950 },
	{ name = "Hoodinion", health = 800, ranged = true },
	{ name = "Mearidion", health = 850, ranged = true },
	{ name = "Domestikion", health = 750, support = true },
}
local sizes = { 4, 8, 11, 14, 17 }
local seedIntervals = { 20, 17, 14, 11, 8 }
local generation = 1000000
local debuffs = { [7] = CONDITION_DRUNK, [8] = CONDITION_FEARED, [9] = CONDITION_ROOTED }

local function message(player, text)
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, text)
end

local function participants(run)
	local list = {}
	for id in pairs(run.players) do
		local player = Player(id)
		if player and D.isFighting(player) and D.zone:isInZone(player:getPosition()) then
			list[#list + 1] = player
		else
			run.players[id] = nil
		end
	end
	return list
end

local function restore(player)
	local hp = player:getStorageValue(keys.health)
	if hp < 1 then
		return
	end
	for id, kind in pairs(debuffs) do
		player:removeCondition(kind, CONDITIONID_COMBAT, 64000 + id)
		player:removeCondition(CONDITION_ATTRIBUTES, CONDITIONID_COMBAT, 64000 + id)
	end
	player:setHealth(hp)
	player:addMana(D.value(player, keys.mana) - player:getMana())
	player:setStorageValue(keys.health, -1)
	player:setStorageValue(keys.mana, -1)
end

local function returnToHall(player)
	if not D.zone:isInZone(player:getPosition()) or player:teleportTo(D.lobby) then
		return true
	end
	for _, pos in ipairs({ Position(32290, 32205, 11), Position(32292, 32205, 11) }) do
		if player:teleportTo(pos) then
			return true
		end
	end
	return false
end

local function exitPlayer(player, reason, interrupted, alreadyLeft)
	local run = D.run
	if not D.isFighting(player) then
		return
	end
	run.players[player:getId()] = nil
	if not interrupted then
		player:setStorageValue(keys.cooldown, os.time() + 3600)
		player:setStorageValue(keys.start, math.max(0, D.value(player, keys.start) - 5))
	end
	if alreadyLeft or returnToHall(player) then
		player:unregisterEvent("DromeDefeat")
		restore(player)
	else
		-- Keep the death guard and entry snapshot until the hall can accept the player.
		player:setHealth(D.value(player, keys.health))
	end
	message(player, reason .. " Your starting level is " .. D.value(player, keys.start) .. ".")
end

local function owns(run, monster)
	local entry = run.monsters[monster:getId()]
	return entry and monster:getName() == entry.spec.name and monster:getCondition(CONDITION_ATTRIBUTES, CONDITIONID_COMBAT, run.generation)
end

function D.reset(reason, interrupted)
	local run = D.run
	if not run then
		return
	end
	run.closing = true
	for id in pairs(run.players) do
		local player = Player(id)
		if player then
			exitPlayer(player, reason, interrupted)
		end
	end
	D.run = nil
	for id in pairs(run.monsters) do
		local monster = Monster(id)
		if monster and owns(run, monster) then
			monster:remove()
		end
	end
end

local function condition(creature, kind, subId, duration, parameter, value)
	local effect = Condition(kind, CONDITIONID_COMBAT, subId)
	effect:setParameter(CONDITION_PARAM_TICKS, duration)
	if parameter then
		effect:setParameter(parameter, value)
	end
	return creature:addCondition(effect)
end

local function available(run, occupied)
	local choices = {}
	for _, pos in ipairs(run.tiles) do
		local tile = Tile(pos)
		if tile and not tile:hasFlag(TILESTATE_BLOCKSOLID) and (occupied or not tile:getTopCreature()) then
			choices[#choices + 1] = pos
		end
	end
	return choices
end

local function draw(choices)
	if #choices > 0 then
		local i = math.random(#choices)
		local selected = choices[i]
		choices[i] = choices[#choices]
		choices[#choices] = nil
		return selected
	end
end

local function spawnWave(run, players, now)
	local choices = available(run)
	local count = sizes[#players]
	if #choices < count then
		return false
	end
	run.generation = generation
	generation = generation % 2000000000 + 1
	run.kills = 0
	run.expected = count
	run.deadline = now + 120
	run.effects = {}
	run.support = 0
	run.nextBuff = now + 8
	run.nextLeap = now + 2
	for _, id in ipairs(run.pair) do
		if id >= 5 then
			run.effects[id] = { due = now + (id >= 8 and seedIntervals[#players] or 15) }
		end
	end

	-- Bound exponential growth well below the signed combat and health limits.
	local scale = 1.039 ^ math.min(run.wave, 300)
	for i = 1, count do
		local spec = roster[math.random(#roster)]
		local pos = draw(choices)
		local monster = Game.createMonster(spec.name, pos, false, false)
		if not monster then
			return false
		end
		if not D.zone:isInZone(monster:getPosition()) or not condition(monster, CONDITION_ATTRIBUTES, run.generation, -1, CONDITION_PARAM_BUFF_DAMAGEDEALT, math.floor(scale * 100 + 0.5)) or not monster:registerEvent("DromeKill") then
			monster:remove()
			return false
		end
		local health = math.floor(spec.health * scale + 0.5)
		monster:setMaxHealth(health)
		monster:setHealth(health)
		run.monsters[monster:getId()] = { spec = spec }
		pos:sendMagicEffect(CONST_ME_TELEPORT)
	end
	run.phase = "fight"
	for _, player in ipairs(players) do
		message(player, string.format("Wave %d - defeat %d opponents in 120 seconds.", run.wave, count))
	end
	return true
end

local function playerDamage(player, fraction, effect)
	local damage = math.floor(player:getHealth() * fraction)
	player:getPosition():sendMagicEffect(effect)
	if damage > 0 then
		doTargetCombatHealth(0, player, COMBAT_LIFEDRAIN, -damage, -damage, CONST_ME_NONE)
	end
end

local function blast(run, pos, fraction)
	pos:sendMagicEffect(CONST_ME_EXPLOSIONAREA)
	for _, player in ipairs(participants(run)) do
		if player:getPosition():getDistance(pos) <= 1 then
			playerDamage(player, fraction, CONST_ME_HITAREA)
		end
	end
end

local function owner(creature)
	if not creature then
		return nil
	end
	local master = creature:getMaster()
	return creature:getPlayer() or master and master:getPlayer()
end

local function prepare(run, players, now)
	run.phase = "prepare"
	run.due = now + 8
	run.effects = {}
	for _, player in ipairs(players) do
		message(player, string.format("Wave %d starts in 8 seconds.", run.wave))
	end
end

-- Record the final kill immediately, before anyone can leave between clock ticks.
local function clearWave(run, now)
	local players = participants(run)
	if #players == 0 or run.invalid or D.rotation(now) ~= run.rotation then
		return
	end
	if not D.record(run, players) then
		run.invalid = true
		return
	end
	for _, player in ipairs(players) do
		player:setStorageValue(keys.start, math.max(run.wave, D.value(player, keys.start)))
		if run.wave >= 100 and D.value(player, keys.rain) == 0 then
			player:setStorageValue(keys.rain, 1)
			player:setTitleUnlocked(84, true)
		end
		message(player, string.format("Wave %d cleared!", run.wave))
	end
	run.wave = run.wave + 1
	prepare(run, players, now)
end

local kill = CreatureEvent("DromeKill")
function kill.onDeath(monster, corpse, lastHit, mostDamage)
	local run = D.run
	if not run or run.closing or run.phase ~= "fight" or not owns(run, monster) then
		return true
	end
	local killer = owner(lastHit)
	local other = owner(mostDamage)
	if not D.zone:isInZone(monster:getPosition()) or not ((killer and D.isFighting(killer)) or (other and D.isFighting(other))) then
		run.invalid = true
		return true
	end
	run.monsters[monster:getId()] = nil
	local now = os.time()
	if now >= run.deadline then
		return true
	end
	run.kills = run.kills + 1
	if run.active[2] and killer and D.isFighting(killer) then
		blast(run, killer:getPosition(), 0.40)
	end
	if run.active[3] then
		blast(run, monster:getPosition(), 0.25)
	end
	if run.kills == run.expected and next(run.monsters) == nil then
		clearWave(run, now)
	end
	return true
end
kill:register()

local function leap(monster, players)
	local farthest, distance = nil, 1
	for _, player in ipairs(players) do
		local d = monster:getPosition():getDistance(player:getPosition())
		if d > distance then
			farthest, distance = player, d
		end
	end
	if not farthest then
		return
	end
	local target = farthest:getPosition()
	for dx = -1, 1 do
		for dy = -1, 1 do
			local pos = Position(target.x + dx, target.y + dy, 12)
			local tile = Tile(pos)
			if tile and D.zone:isInZone(pos) and tile:getGround() and not tile:getItemById(21298) and pos ~= D.exit and not tile:getTopCreature() and not tile:hasFlag(TILESTATE_BLOCKSOLID) and monster:teleportTo(pos) then
				monster:setTarget(farthest)
				pos:sendMagicEffect(CONST_ME_TELEPORT)
				return
			end
		end
	end
end

local function updateMonsters(run, players, now)
	local supports = 0
	local living = {}
	for id, entry in pairs(run.monsters) do
		local monster = Monster(id)
		if not monster or not owns(run, monster) or not D.zone:isInZone(monster:getPosition()) then
			return false
		end
		living[#living + 1] = monster
		if entry.spec.support then
			supports = supports + 1
		end
		if run.active[1] and not entry.spec.ranged and now >= run.nextLeap and math.random(100) <= 15 then
			leap(monster, players)
		end
		if run.active[4] and not entry.enraged and monster:getHealth() * 4 < monster:getMaxHealth() then
			entry.enraged = condition(monster, CONDITION_ATTRIBUTES, 64104, -1, CONDITION_PARAM_BUFF_DAMAGEDEALT, 121)
			monster:getPosition():sendMagicEffect(CONST_ME_MAGIC_RED)
		end
	end
	if now >= run.nextLeap then
		run.nextLeap = now + 2
	end
	if now >= run.nextBuff then
		run.nextBuff = now + 8
		if supports > 0 then
			run.support = math.min(10, run.support + supports)
			for _, monster in ipairs(living) do
				monster:removeCondition(CONDITION_ATTRIBUTES, CONDITIONID_COMBAT, 64105)
				condition(monster, CONDITION_ATTRIBUTES, 64105, -1, CONDITION_PARAM_BUFF_DAMAGEDEALT, 100 + run.support * 5)
				monster:getPosition():sendMagicEffect(CONST_ME_MAGIC_GREEN)
			end
		end
	end
	return true
end

local function applyHazard(run, id, player)
	if id == 5 then
		playerDamage(player, 0.60, CONST_ME_FIREAREA)
	elseif id == 6 then
		local destination = draw(available(run))
		if destination then
			player:teleportTo(destination)
			destination:sendMagicEffect(CONST_ME_TELEPORT)
		end
	else
		local kind = debuffs[id]
		local duration = id == 7 and 10000 or id == 8 and 2000 or 3000
		condition(player, kind, 64000 + id, duration)
		condition(player, CONDITION_ATTRIBUTES, 64000 + id, duration, CONDITION_PARAM_BUFF_DAMAGERECEIVED, id == 7 and 110 or id == 8 and 115 or 125)
		player:getPosition():sendMagicEffect(id == 9 and CONST_ME_ROOTS or CONST_ME_BLUE_GHOST)
	end
end

local function hazards(run, players, now)
	for id, event in pairs(run.effects) do
		local seed = id >= 8
		if not event.marked and now >= event.due then
			local choices = available(run, not seed)
			event.marked = {}
			for i = 1, math.min(#choices, seed and 1 or 100) do
				event.marked[i] = draw(choices)
			end
			event.trigger = now + (seed and 6 or 3)
			event.due = now + (seed and seedIntervals[#players] or 15)
		end
		if event.marked then
			local hit = {}
			for _, pos in ipairs(event.marked) do
				pos:sendMagicEffect(seed and CONST_ME_MAGIC_GREEN or id == 5 and CONST_ME_MAGIC_RED or CONST_ME_MAGIC_BLUE)
				for _, player in ipairs(players) do
					if player:getPosition() == pos then
						hit[player:getId()] = true
					end
				end
			end
			if seed and next(hit) then
				event.marked = nil
			elseif now >= event.trigger then
				for _, player in ipairs(players) do
					if D.isFighting(player) and (seed or hit[player:getId()]) then
						applyHazard(run, id, player)
					end
				end
				event.marked = nil
			end
		end
	end
end

local function advance(run, now)
	local players = participants(run)
	if #players == 0 then
		D.reset("The arena is empty.")
	elseif run.invalid then
		D.reset("The wave was interrupted.", true)
	elseif run.phase == "prepare" and now >= run.due then
		if not spawnWave(run, players, now) then
			D.reset("A monster could not be placed. Please try again.", true)
		end
	elseif run.phase == "fight" then
		if now >= run.deadline then
			D.reset("Time is up.")
		elseif not updateMonsters(run, players, now) then
			D.reset("A wave monster went missing. Please try again.", true)
		else
			hazards(run, players, now)
		end
	end
end

local function rotation(now)
	local current = D.rotation(now)
	if current ~= D.current then
		if D.run then
			D.reset("A new Tibiadrome rotation has begun.")
		end
		if not D.settle(current) then
			return false
		end
		D.current = current
		for _, player in ipairs(Game.getPlayers()) do
			D.claim(player, current)
		end
	end
	return true
end

local function staging(leader, now)
	local players, low, high, start = {}, math.huge, 0, math.huge
	for i = 1, 5 do
		local pos = Position(D.lever.x, D.lever.y + i, D.lever.z)
		local tile = Tile(pos)
		if not tile or not tile:getGround() or tile:getGround():getId() ~= 429 then
			return nil, "The staging tiles are incomplete."
		end
		if i == 1 and leader:getPosition() ~= pos then
			return nil, "Stand on the first grey tile to pull the lever."
		end
		local occupied = false
		for _, creature in ipairs(tile:getCreatures() or {}) do
			local player = creature:getPlayer()
			if player then
				if occupied then
					return nil, "Only one player can stand on each grey tile."
				end
				occupied = true
				if not player:isPremium() or player:getLevel() < 50 then
					return nil, player:getName() .. " needs premium status and level 50."
				end
				if player:getStorageValue(keys.cooldown) > now then
					return nil, string.format("%s must wait %d more minutes.", player:getName(), math.ceil((player:getStorageValue(keys.cooldown) - now) / 60))
				end
				if not D.claim(player, D.current) then
					return nil, "Drome scores are unavailable. Please try again."
				end
				low = math.min(low, player:getLevel())
				high = math.max(high, player:getLevel())
				start = math.min(start, D.value(player, keys.start))
				players[#players + 1] = player
			end
		end
		if i == 1 and not occupied then
			return nil, "The leader must stand on the first tile."
		end
	end
	if low * 3 < high * 2 then
		return nil, "Your team's levels are too far apart for shared experience."
	end
	return players, start
end

local lever = Action()
function lever.onUse(player, item, fromPosition, target, toPosition)
	if toPosition ~= D.lever or not D.object(D.lever, 8911) then
		return false
	end
	if D.run or next(D.zone:getPlayers()) then
		message(player, "The Tibiadrome is occupied.")
		return true
	end
	local now = os.time()
	if not D.ready or not rotation(now) or not D.object(D.exit, 34111) then
		message(player, "The Tibiadrome is unavailable.")
		return true
	end
	local players, start = staging(player, now)
	if not players then
		message(player, start)
		return true
	end
	local run = { players = {}, monsters = {}, tiles = D.tiles, wave = start + 1, rotation = D.current, pair = D.modifierPair(D.current), active = {} }
	for _, id in ipairs(run.pair) do
		run.active[id] = true
	end
	D.run = run
	local destinations = available(run)
	local center = Position(32290, 32186, 12)
	table.sort(destinations, function(a, b)
		return a:getDistance(center) < b:getDistance(center)
	end)
	for i, member in ipairs(players) do
		if not destinations[i] or not member:registerEvent("DromeDefeat") then
			D.reset("Could not register the team.", true)
			return true
		end
		run.players[member:getId()] = { guid = member:getGuid(), session = member:getLastLoginSaved() }
		member:setStorageValue(keys.health, member:getHealth())
		member:setStorageValue(keys.mana, member:getMana())
		if not member:teleportTo(destinations[i]) or not D.zone:isInZone(member:getPosition()) then
			D.reset("Could not move the team into the arena.", true)
			return true
		end
		message(member, D.modifierText(run.rotation))
	end
	prepare(run, players, now)
	return true
end
lever:position(D.lever)
lever:register()

local defeat = CreatureEvent("DromeDefeat")
function defeat.onPrepareDeath(player)
	if not D.isFighting(player) then
		return player:getStorageValue(keys.health) < 1
	end
	exitPlayer(player, "You were defeated.")
	return false
end
defeat:register()

local leave = MoveEvent()
leave:type("stepin")
function leave.onStepIn(creature, item, position)
	if not creature:isPlayer() or position ~= D.exit or not D.object(D.exit, 34111) then
		return true
	end
	if D.isFighting(creature) then
		exitPlayer(creature, "You left the Tibiadrome.")
	else
		creature:teleportTo(D.lobby)
	end
	return true
end
leave:position(D.exit)
leave:register()

-- This decorative grate also has a generic use action that leads to the Oramond sewers.
local center = Position(32290, 32186, 12)
local grate = Action()
function grate.onUse(player, item, fromPosition, target, toPosition)
	if toPosition ~= center or not D.object(center, 21298) then
		return false
	end
	message(player, "Use the portal on the north side to leave the Tibiadrome.")
	return true
end
grate:position(center)
grate:register()

local boundary = ZoneEvent(D.zone)
function boundary.beforeEnter(_, creature)
	if D.ready and creature:isPlayer() then
		return D.isFighting(creature) or creature:getStorageValue(keys.health) > 0
	end
	return true
end

function boundary.afterLeave(_, creature)
	if creature:isPlayer() and D.isFighting(creature) then
		exitPlayer(creature, "You left the Tibiadrome.", false, true)
	end
end
boundary:register()

local logout = CreatureEvent("DromeLogout")
function logout.onLogout(player)
	if D.isFighting(player) then
		exitPlayer(player, "You left the Tibiadrome.")
	end
	return true
end
logout:register()

local login = CreatureEvent("DromeLogin")
function login.onLogin(player)
	if player:getStorageValue(keys.health) > 0 and not D.isFighting(player) then
		if not returnToHall(player) then
			return false
		end
		player:unregisterEvent("DromeDefeat")
		restore(player)
	end
	if D.ready and rotation(os.time()) then
		D.claim(player, D.current)
	end
	return true
end
login:register()

local function setup()
	local gate = D.object(Position(32291, 32205, 12), 22504)
	local back = D.object(Position(32285, 32205, 11), 1959)
	local exit = D.object(D.exit, 34111)
	if not D.object(D.lever, 8911) or not exit or not back or not Tile(D.lobby) then
		return false
	end
	D.tiles = {}
	for x = 32283, 32298 do
		for y = 32178, 32194 do
			local pos = Position(x, y, 12)
			local tile = Tile(pos)
			if pos ~= D.exit and tile and tile:getGround() and not tile:hasFlag(TILESTATE_BLOCKSOLID) and not tile:hasFlag(TILESTATE_FLOORCHANGE) and not tile:getItemById(21298) then
				D.tiles[#D.tiles + 1] = pos
			end
		end
	end
	if #D.tiles < 100 then
		return false
	end
	-- A north-facing stair below a blank tile needs a down floor change above it.
	-- Keep the mapper's ground if they have already filled the stair opening.
	local top = Position(32291, 32208, 11)
	if D.object(Position(32291, 32208, 12), 1977) and (not Tile(top) or not Tile(top):getGround()) then
		if not Game.createTile(top) or not Game.createItem(469, 1, top) then
			return false
		end
	end
	D.zone:addArea(Position(32283, 32178, 12), Position(32298, 32194, 12))
	D.zone:setRemoveDestination(D.lobby)
	if gate then
		gate:setAttribute(ITEM_ATTRIBUTE_ACTIONID, 1050)
	end
	exit:setDestination(Position(0, 0, 0))
	back:setDestination(Position(32353, 32222, 7))
	local entrance = D.object(Position(32352, 32221, 7), 1959)
	if entrance then
		entrance:setDestination(Position(32286, 32205, 11))
	end
	local counter = Tile(D.counter)
	if counter and not counter:getTopCreature() then
		Game.createNpc("Lorenzo", D.counter)
	end
	return true
end

local startup = GlobalEvent("DromeStartup")
function startup.onStartup()
	D.ready = setup()
	if D.ready then
		rotation(os.time())
	end
	return true
end
startup:register()

local timer = GlobalEvent("DromeWaves")
function timer.onThink()
	-- One clock for the active run. Nothing is scheduled against a previous arena occupant.
	if D.ready == nil then
		D.ready = setup()
	end
	local now = os.time()
	if D.ready then
		for _, player in ipairs(D.zone:getPlayers()) do
			if not D.isFighting(player) and returnToHall(player) then
				player:unregisterEvent("DromeDefeat")
				restore(player)
			end
		end
		if rotation(now) and D.run then
			advance(D.run, now)
		end
	end
	return true
end
timer:interval(1000)
timer:register()

local shutdown = GlobalEvent("DromeShutdown")
function shutdown.onShutdown()
	D.reset("The server is shutting down.", true)
	return true
end
shutdown:register()
