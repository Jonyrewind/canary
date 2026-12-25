local quest = SummerQuests
local active = {}
local actorRuns = {}
local nextToken = 0

local rooms = {
	inkwing = {
		bounds = { Position(32524, 31765, 9), Position(32539, 31783, 9) },
		entry = Position(32530, 31765, 9),
		exit = Position(32522, 31761, 9),
		objective = { "Inkwing", Position(32528, 31779, 9) },
		adds = {
			{ "Vicious Ink Splash", Position(32527, 31770, 9) },
			{ "Vicious Ink Splash", Position(32532, 31775, 9) },
			{ "Vicious Ink Splash", Position(32529, 31777, 9) },
			{ "Vicious Ink Splash", Position(32536, 31778, 9) },
			{ "Vicious Ink Splash", Position(32525, 31780, 9) },
		},
		storage = quest.book,
		minimum = 1,
		advance = 2,
		cooldown = 7200,
	},
	leonard = {
		bounds = { Position(32664, 32537, 11), Position(32678, 32558, 11) },
		entry = Position(32667, 32554, 11),
		exit = Position(32630, 32558, 11),
		victoryExit = Position(32549, 32626, 11),
		objective = { "Sir Leonard", Position(32670, 32544, 11) },
		storage = quest.book,
		minimum = 7,
		advance = 8,
	},
	tropical = {
		bounds = { Position(32278, 32821, 14), Position(32298, 32843, 14) },
		entry = Position(32287, 32840, 14),
		exit = Position(32316, 32856, 6),
		objective = { "Tropical Desolator", Position(32288, 32826, 14) },
		storage = quest.book,
		minimum = 10,
		cooldown = 72000,
		reward = 51656,
	},
	mariner = {
		bounds = { Position(32147, 32822, 14), Position(32158, 32831, 14) },
		entry = Position(32151, 32827, 14),
		exit = Position(33000, 32033, 4),
		objective = { "Blight Mariner", Position(32152, 32827, 14) },
		storage = quest.book,
		minimum = 10,
		cooldown = 72000,
		reward = 51656,
	},
	archivist = {
		bounds = { Position(32212, 32820, 14), Position(32236, 32842, 14) },
		entry = Position(32235, 32833, 14),
		exit = Position(32821, 31222, 6),
		objective = { "Wrathful Archivist", Position(32230, 32829, 14) },
		storage = quest.book,
		minimum = 10,
		cooldown = 72000,
		reward = 51657,
	},
	monstrosity = {
		bounds = { Position(32910, 31413, 5), Position(32931, 31425, 5) },
		entry = Position(32928, 31418, 5),
		exit = Position(32928, 31418, 5),
		objective = { "Blind Monstrosity", Position(32912, 31420, 5) },
		storage = quest.tusks,
		minimum = 3,
		advance = 4,
	},
	defense = {
		bounds = { Position(32906, 31399, 15), Position(32957, 31410, 15) },
		entry = Position(32916, 31406, 15),
		exit = Position(32897, 31423, 12),
		objective = { "Norcferatu Monstrosity", Position(32909, 31403, 15) },
		waves = {
			{
				{ "Norcferatu Minion", Position(32909, 31403, 15) },
				{ "Norcferatu Minion", Position(32911, 31403, 15) },
				{ "Norcferatu Minion", Position(32910, 31407, 15) },
			},
			{
				{ "Norcferatu Abomination", Position(32909, 31403, 15) },
				{ "Norcferatu Minion", Position(32911, 31403, 15) },
				{ "Norcferatu Abomination", Position(32910, 31407, 15) },
			},
		},
		storage = quest.tusks,
		minimum = 7,
		advance = 8,
	},
	heart = {
		bounds = { Position(32899, 31495, 15), Position(32949, 31532, 15) },
		entry = Position(32900, 31505, 15),
		exit = Position(32950, 31510, 14),
		objective = { "Vampiric Heart", Position(32940, 31501, 15) },
		adds = {
			{ "Vampiric Flesh", Position(32938, 31501, 15) },
			{ "Digestive Ooze", Position(32911, 31499, 15) },
			{ "Digestive Ooze", Position(32929, 31500, 15) },
			{ "Digestive Ooze", Position(32929, 31503, 15) },
			{ "Digestive Ooze", Position(32905, 31511, 15) },
			{ "Digestive Ooze", Position(32903, 31514, 15) },
			{ "Digestive Ooze", Position(32928, 31521, 15) },
			{ "Digestive Ooze", Position(32939, 31522, 15) },
			{ "Digestive Ooze", Position(32941, 31522, 15) },
			{ "Digestive Ooze", Position(32939, 31523, 15) },
			{ "Digestive Ooze", Position(32938, 31525, 15) },
			{ "Digestive Ooze", Position(32939, 31527, 15) },
			{ "Digestive Ooze", Position(32938, 31528, 15) },
			{ "Digestive Ooze", Position(32942, 31528, 15) },
		},
		storage = quest.tusks,
		minimum = 8,
		advance = 9,
	},
	vladrukh = {
		bounds = { Position(32904, 31455, 15), Position(32920, 31471, 15) },
		entry = Position(32912, 31465, 15),
		exit = Position(32950, 31463, 15),
		objective = { "Vladrukh", Position(32912, 31463, 15) },
		essences = { Position(32912, 31455, 15), Position(32904, 31463, 15), Position(32920, 31463, 15), Position(32912, 31471, 15) },
		bats = { Position(32913, 31456, 15), Position(32905, 31464, 15), Position(32919, 31462, 15), Position(32911, 31470, 15) },
		storage = quest.tusks,
		minimum = 9,
		advance = 10,
		cooldown = 72000,
		duration = 900,
	},
}

local function inside(room, pos)
	return pos:isInRange(room.bounds[1], room.bounds[2])
end

local function owned(run, id)
	local actor = run.actors[id]
	local monster = actor and Monster(id)
	if monster and monster:getName() == actor.name and monster:getStorageValue("summer-run") == run.token then
		return monster
	end
end

local function member(run, id)
	local ref = run.team[id]
	local player = ref and Player(id)
	if player and player:getGuid() == ref.guid and player:getLastLoginSaved() == ref.login and inside(run.room, player:getPosition()) then
		return player
	end
end

local function forget(run, id)
	run.actors[id] = nil
	actorRuns[id] = nil
end

local function exitDestination(room, victory)
	return victory and room.victoryExit or room.exit
end

local function exitPlayer(player, room, victory)
	if not quest.travel(player, exitDestination(room, victory)) then
		return false
	end
	quest.data(player):remove("arena")
	return true
end

local function reset(key, run)
	active[key] = nil
	for id in pairs(run.actors) do
		local monster = owned(run, id)
		forget(run, id)
		if monster then
			monster:remove()
		end
	end
	for id in pairs(run.team) do
		local player = member(run, id)
		if player then
			exitPlayer(player, run.room, run.won)
		end
	end
end

local function spawn(run, name, pos, role)
	local monster = Game.createMonster(name, pos, false, false)
	if not monster then
		return nil
	end
	local id = monster:getId()
	monster:setStorageValue("summer-run", run.token)
	monster:registerEvent("SummerQuestObjective")
	run.actors[id] = { name = name, role = role }
	actorRuns[id] = run
	return id
end

local function spawnNext(run)
	local wave = run.room.waves and run.room.waves[run.wave + 1]
	if wave then
		run.wave = run.wave + 1
		run.remaining = #wave
		for _, spec in ipairs(wave) do
			if not spawn(run, spec[1], spec[2], "wave") then
				return false
			end
		end
		return true
	end
	run.objective = spawn(run, run.room.objective[1], run.room.objective[2], "objective")
	return run.objective ~= nil
end

local function eligible(player, key, room)
	if player:isPzLocked() then
		return false
	end
	if player:getAccountType() >= ACCOUNT_TYPE_GAMEMASTER then
		return true
	end
	if player:getStorageValue(room.storage) < room.minimum then
		return false
	end
	return player:getGroup():getId() >= GROUP_TYPE_GOD or (quest.data(player):get("next-" .. key) or 0) <= os.time()
end

function quest.start(player, key, party)
	local room = rooms[key]
	if active[key] or not eligible(player, key, room) then
		player:sendCancelMessage("The encounter is occupied, on cooldown, or unavailable at your current quest stage.")
		return false
	end
	local low, high = room.bounds[1], room.bounds[2]
	for _, occupant in ipairs(Game.getSpectators(low, false, true, 0, high.x - low.x, 0, high.y - low.y) or {}) do
		-- The blood totem is in a public hunting room.
		if inside(room, occupant:getPosition()) and key ~= "monstrosity" then
			player:sendCancelMessage("Someone is still inside the encounter.")
			return false
		end
	end

	local now = os.time()
	nextToken = nextToken + 1
	local run = { room = room, token = nextToken, deadline = now + (room.duration or 600), actors = {}, team = {}, phaseAt = now + 140, wave = 0 }
	active[key] = run
	if not spawnNext(run) then
		reset(key, run)
		player:sendCancelMessage("The encounter could not start.")
		return false
	end
	for _, add in ipairs(room.adds or {}) do
		if not spawn(run, add[1], add[2], "add") then
			reset(key, run)
			player:sendCancelMessage("The encounter could not start.")
			return false
		end
	end
	local teamSize = 0
	local function admit(candidate)
		if quest.travel(candidate, room.entry) then
			teamSize = teamSize + 1
			run.team[candidate:getId()] = { guid = candidate:getGuid(), login = candidate:getLastLoginSaved() }
			if key ~= "monstrosity" then
				quest.data(candidate):set("arena", key)
			end
			if room.cooldown then
				quest.data(candidate):set("next-" .. key, now + room.cooldown)
			end
		end
	end
	local source = player:getPosition()
	admit(player)
	if not next(run.team) then
		reset(key, run)
		return false
	end
	if party then
		local group = player:getParty()
		if group then
			local candidates = group:getMembers()
			candidates[#candidates + 1] = group:getLeader()
			for _, candidate in ipairs(candidates) do
				if teamSize == 5 then
					break
				end
				local pos = candidate:getPosition()
				if candidate ~= player and pos.z == source.z and pos:getDistance(source) <= 3 and eligible(candidate, key, room) then
					admit(candidate)
				end
			end
		end
	end
	return true
end

function quest.leave(player, key)
	local run = active[key]
	if not run or run.won or not member(run, player:getId()) then
		return exitPlayer(player, rooms[key], run and run.won and member(run, player:getId()))
	end
	player:sendCancelMessage("Defeat the objective before leaving through this portal.")
	return false
end

local death = CreatureEvent("SummerQuestObjective")
function death.onDeath(creature)
	local id = creature:getId()
	local run = actorRuns[id]
	if not run or owned(run, id) ~= creature or not inside(run.room, creature:getPosition()) or os.time() >= run.deadline then
		return true
	end
	local actor = run.actors[id]
	forget(run, id)
	if actor.role == "essence" then
		run.essences = run.essences - 1
		if run.essences == 0 then
			run.phaseAt = os.time() + 140
		end
	elseif actor.role == "wave" then
		run.remaining = run.remaining - 1
	end
	if id ~= run.objective then
		return true
	end
	run.won = true
	run.deadline = math.min(run.deadline, os.time() + 60)
	for playerId in pairs(run.team) do
		local player = member(run, playerId)
		if player then
			if run.room.advance then
				quest.advance(player, run.room.storage, run.room.advance)
			end
			if run.room.reward then
				quest.data(player):set("painting-reward-" .. run.room.reward, true)
				player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Ask Wyrdin for the accessory you recovered.")
			end
		end
	end
	return true
end
death:register()

local protection = EventCallback("SummerQuestCombat")
function protection.creatureOnCombat(caster, target, damage)
	if not target then
		return
	end
	local id = target:getId()
	local run = actorRuns[id]
	if run and id == run.objective and run.essences and run.essences > 0 and owned(run, id) == target then
		for _, part in ipairs({ damage.primary, damage.secondary }) do
			if part.type ~= COMBAT_HEALING and part.value < 0 then
				part.value = 0
			end
		end
	end
end
protection:register()

local function phase(run, monster, now)
	if run.essences and run.essences > 0 then
		monster:addHealth(math.ceil(monster:getMaxHealth() / 200))
		return true
	end
	if now < run.phaseAt then
		return true
	end
	run.phaseAt = now + 140
	run.essences = 0
	for _, pos in ipairs(run.room.essences) do
		if not spawn(run, "Vampiric Essence", pos, "essence") then
			return false
		end
		run.essences = run.essences + 1
	end
	for _, pos in ipairs(run.room.bats) do
		spawn(run, "Vampire Bat", pos, "bat")
	end
	monster:getPosition():sendMagicEffect(CONST_ME_MAGIC_RED)
	for id in pairs(run.team) do
		local player = member(run, id)
		if player then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Vladrukh draws strength from four essences. Destroy them to break his protection.")
		end
	end
	return true
end

local recovery = CreatureEvent("SummerQuestArenaLogin")
function recovery.onLogin(player)
	local data = quest.data(player)
	local key = data:get("arena")
	local room = key and rooms[key]
	if room then
		if inside(room, player:getPosition()) then
			local run = active[key]
			if not run or not member(run, player:getId()) then
				exitPlayer(player, room, false)
			end
		else
			data:remove("arena")
		end
	end
	return true
end
recovery:register()

local pulse = GlobalEvent("SummerQuestEncounters")
function pulse.onThink()
	local now = os.time()
	for key, run in pairs(active) do
		local present = false
		for id in pairs(run.team) do
			if member(run, id) then
				present = true
				break
			end
		end
		if now >= run.deadline or not present then
			reset(key, run)
		elseif not run.won then
			local objective = run.objective and owned(run, run.objective)
			if run.room.waves and run.remaining == 0 then
				run.remaining = nil
				if not spawnNext(run) then
					reset(key, run)
				end
			elseif (run.objective and not objective) or (run.room.essences and not phase(run, objective, now)) then
				reset(key, run)
			end
		end
	end
	return true
end
pulse:interval(1000)
pulse:register()

quest.step(Position(32523, 31761, 9), 50339, function(player)
	quest.start(player, "inkwing")
end)
quest.step(Position(32530, 31766, 9), 50339, function(player)
	quest.leave(player, "inkwing")
end)
quest.step(Position(32287, 32843, 14), 1949, function(player)
	quest.leave(player, "tropical")
end)
quest.step(Position(32236, 32833, 14), 1949, function(player)
	quest.leave(player, "archivist")
end)
quest.step(Position(32918, 31457, 15), 36973, function(player)
	quest.leave(player, "vladrukh")
end)
quest.step(Position(32945, 31509, 15), 36973, function(player)
	quest.leave(player, "heart")
end)
quest.fixed(Position(32930, 31418, 5), 51125, function(player)
	quest.start(player, "monstrosity")
end)
quest.fixed(Position(32910, 31423, 12), 13052, function(player)
	quest.start(player, "defense", true)
end)
