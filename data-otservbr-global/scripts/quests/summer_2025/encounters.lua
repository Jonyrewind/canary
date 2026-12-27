local quest = SummerQuests
local active = {}
local actorRuns = {}
local nextToken = 0

local function familiarExit(player)
	if quest.data(player):get("familiar-freed") then
		return nil
	end
	local voc = VOCATION.BASE_ID
	local vocation = player:getVocation():getBaseId()
	if vocation == voc.KNIGHT or vocation == voc.MONK then
		return Position(32549, 32631, 11)
	elseif vocation == voc.DRUID then
		return Position(32572, 32631, 11)
	elseif vocation == voc.SORCERER then
		return Position(32597, 32631, 11)
	elseif vocation == voc.PALADIN then
		return Position(32633, 32631, 11)
	end
end

local rooms = {
	inkwing = {
		bounds = { Position(32524, 31765, 9), Position(32539, 31783, 9) },
		entry = Position(32530, 31767, 9),
		exit = Position(32522, 31761, 9),
		objective = { "Inkwing", Position(32529, 31779, 9) },
		effect = CONST_ME_INK_EXPLOSION,
		storage = quest.book,
		minimum = 1,
		cooldown = 7200,
		duration = 600,
	},
	leonard = {
		bounds = { Position(32664, 32537, 11), Position(32678, 32558, 11) },
		entry = Position(32669, 32555, 11),
		exit = Position(32631, 32559, 11),
		victoryExit = familiarExit,
		duration = 600,
		objective = { "Sir Leonard", Position(32670, 32539, 11) },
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
		bounds = { Position(32147, 32822, 14), Position(32170, 32847, 14) },
		entry = Position(32160, 32835, 14),
		exit = Position(33000, 32033, 4),
		objective = { "Blight Mariner", Position(32161, 32835, 14) },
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
	defense = {
		bounds = { Position(32917, 31399, 15), Position(32958, 31410, 15) },
		entry = Position(32953, 31403, 15),
		exit = Position(32881, 31437, 10),
		objective = { "Norcferatu Monstrosity", Position(32920, 31405, 15) },
		waves = {
			{
				{ "Norcferatu Minion", Position(32920, 31403, 15) },
				{ "Norcferatu Minion", Position(32920, 31405, 15) },
				{ "Norcferatu Minion", Position(32920, 31407, 15) },
			},
			{
				{ "Norcferatu Abomination", Position(32920, 31403, 15), "leader" },
				{ "Norcferatu Minion", Position(32920, 31405, 15) },
				{ "Norcferatu Abomination", Position(32920, 31407, 15), "leader" },
				{ "Norcferatu Minion", Position(32921, 31404, 15) },
				{ "Norcferatu Minion", Position(32921, 31406, 15) },
			},
			{
				{ "Norcferatu Minion", Position(32920, 31402, 15) },
				{ "Norcferatu Abomination", Position(32920, 31405, 15), "leader" },
				{ "Norcferatu Minion", Position(32920, 31408, 15) },
				{ "Norcferatu Minion", Position(32921, 31403, 15) },
				{ "Norcferatu Minion", Position(32921, 31407, 15) },
			},
		},
		storage = quest.tusks,
		minimum = 7,
		advance = 8,
	},
	heart = {
		bounds = { Position(32899, 31492, 15), Position(32953, 31532, 15) },
		entry = Position(32945, 31505, 15),
		exit = Position(32908, 31422, 12),
		objective = { "Vampiric Heart", Position(32940, 31528, 15) },
		duration = 600,
		adds = {
			{ "Digestive Ooze", Position(32911, 31499, 15), "ooze" },
			{ "Digestive Ooze", Position(32929, 31500, 15), "ooze" },
			{ "Digestive Ooze", Position(32929, 31503, 15), "ooze" },
			{ "Digestive Ooze", Position(32905, 31511, 15), "ooze" },
			{ "Digestive Ooze", Position(32903, 31514, 15), "ooze" },
			{ "Digestive Ooze", Position(32928, 31521, 15), "ooze" },
			{ "Digestive Ooze", Position(32939, 31522, 15), "ooze" },
			{ "Digestive Ooze", Position(32941, 31522, 15), "ooze" },
			{ "Digestive Ooze", Position(32939, 31523, 15), "ooze" },
			{ "Digestive Ooze", Position(32938, 31525, 15), "ooze" },
			{ "Digestive Ooze", Position(32939, 31527, 15), "ooze" },
			{ "Digestive Ooze", Position(32938, 31528, 15), "ooze" },
			{ "Digestive Ooze", Position(32942, 31528, 15), "ooze" },
		},
		storage = quest.tusks,
		minimum = 8,
		advance = 9,
	},
	vladrukh = {
		bounds = { Position(32904, 31455, 15), Position(32920, 31471, 15) },
		entry = Position(32917, 31458, 15),
		exit = Position(32889, 31423, 12),
		objective = { "Vladrukh", Position(32912, 31463, 15) },
		essences = { Position(32912, 31455, 15), Position(32904, 31463, 15), Position(32920, 31463, 15), Position(32912, 31471, 15) },
		bats = { Position(32909, 31465, 15), Position(32909, 31461, 15), Position(32915, 31461, 15), Position(32915, 31465, 15) },
		pools = { Position(32910, 31460, 15), Position(32915, 31463, 15), Position(32910, 31466, 15) },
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
	if player and not ref.left and player:getGuid() == ref.guid and player:getLastLoginSaved() == ref.login and inside(run.room, player:getPosition()) then
		return player
	end
end

local function forget(run, id)
	local actor = run.actors[id]
	run.actors[id] = nil
	if actorRuns[id] ~= run then
		return
	end
	actorRuns[id] = nil
	local values = monsterStorage[id]
	if values and values["summer-run"] == run.token then
		values["summer-run"] = nil
		if actor and actor.role == "bat" and run.vampire then
			values["ignore-challenge"] = nil
		end
		if not next(values) then
			monsterStorage[id] = nil
		end
	end
end

local function exitDestination(player, room, victory)
	if victory and type(room.victoryExit) == "function" then
		return room.victoryExit(player) or room.exit
	end
	return victory and room.victoryExit or room.exit
end

local function exitPlayer(player, room, victory)
	if not quest.travel(player, exitDestination(player, room, victory), room.effect) then
		return false
	end
	quest.data(player):remove("arena")
	return true
end

local function clearActors(run)
	for id in pairs(run.actors) do
		local monster = owned(run, id)
		forget(run, id)
		if monster then
			monster:remove()
		end
	end
end

local function reset(key, run)
	if active[key] ~= run then
		return
	end
	active[key] = nil
	if run.vampire then
		quest.vampire.cleanup(run)
	end
	if run.belly then
		quest.belly.cleanup(run)
	end
	if run.ritual then
		quest.ritual.cleanup(run)
	end
	clearActors(run)
	for id in pairs(run.team) do
		local player = member(run, id)
		if player then
			exitPlayer(player, run.room, run.won and not run.failed)
		end
	end
end

local function spawn(run, name, pos, role)
	-- The south-west end of the last wall overlaps a solid map decoration.
	local overStone = role == "wall" and pos == Position(32935, 31523, 15) and quest.at(pos, 50946) ~= nil
	local force = overStone or (run.vampire and Tile(pos) and Tile(pos):getTopCreature() ~= nil)
	local monster = Game.createMonster(name, pos, false, force == true)
	if not monster then
		return nil
	end
	if (run.belly or run.vampire or run.room == rooms.leonard) and monster:getPosition() ~= pos then
		monster:remove()
		return nil
	end
	local id = monster:getId()
	monster:setStorageValue("summer-run", run.token)
	monster:registerEvent("SummerQuestObjective")
	run.actors[id] = { name = name, role = role, home = pos }
	if run.ritual then
		monster:setMoveLocked(true)
		monster:registerEvent("RitualHealth")
	end
	if run.belly and (role == "wall" or role == "objective") then
		monster:registerEvent("BellyReflection")
	end
	if run.vampire and (role == "objective" or role == "bat" or role == "pool") then
		monster:registerEvent("VampireProtection")
		monster:registerEvent("VampireMortality")
	end
	actorRuns[id] = run
	return id
end

local function spawnNext(run)
	local wave = run.room.waves and run.room.waves[run.wave + 1]
	if wave then
		run.wave = run.wave + 1
		run.remaining = #wave
		for _, spec in ipairs(wave) do
			if not spawn(run, spec[1], spec[2], spec[3] or "wave") then
				return false
			end
		end
		return true
	end
	run.objective = spawn(run, run.room.objective[1], run.room.objective[2], "objective")
	return run.objective ~= nil
end

local function isGameMaster(player)
	return player:getGroup():getId() >= GROUP_TYPE_GAMEMASTER or player:getAccountType() >= ACCOUNT_TYPE_GAMEMASTER
end

local function eligible(player, key, room)
	if isGameMaster(player) then
		return true
	end
	if player:isPzLocked() then
		return false
	end
	if room == rooms.leonard and not quest.data(player):get("book-trial-ready") then
		return false
	end
	if room.essences and not quest.canEnterLair(player) then
		return false
	end
	if player:getStorageValue(room.storage) < room.minimum then
		return false
	end
	if key == "heart" and player:getStorageValue(room.storage) == 8 and not quest.data(player):get("shaman") then
		return false
	end
	return (quest.data(player):get("next-" .. key) or 0) <= os.time()
end

local function leverTeam(leader, first, eligible, retry)
	local team = {}
	for y = first.y, first.y + 4 do
		local tile = Tile(Position(first.x, y, first.z))
		local player = tile and tile:getTopCreature()
		if y == first.y and player ~= leader then
			quest.warn(leader, "Stand immediately south of the lever.")
			return
		end
		if player and player:isPlayer() then
			local wait = retry and (retry:get(tostring(player:getGuid())) or 0) - os.time() or 0
			if wait > 0 and not isGameMaster(player) then
				quest.warn(leader, player:getName() .. " must wait " .. math.ceil(wait / 60) .. " minutes before trying again.")
				return
			end
			if not eligible(player) then
				quest.warn(leader, player:getName() .. " cannot enter the encounter yet.")
				return
			end
			table.insert(team, player)
		end
	end
	return team
end

function quest.start(player, key, party)
	local room = rooms[key]
	if active[key] or not eligible(player, key, room) then
		quest.warn(player, "The encounter is occupied, on cooldown, or unavailable at your current quest stage.")
		return false
	end
	local line
	if key == "defense" or key == "heart" or room.essences then
		local first, lockout
		if key == "defense" then
			first, lockout = Position(32951, 31429, 15), quest.ritual.retry
		elseif key == "heart" then
			first, lockout = Position(32946, 31509, 14), quest.belly.retry
		else
			first = Position(32951, 31464, 15)
		end
		line = leverTeam(player, first, function(candidate)
			return eligible(candidate, key, room)
		end, lockout)
		if not line then
			return false
		end
	end
	local low, high = room.bounds[1], room.bounds[2]
	for _, occupant in ipairs(Game.getSpectators(low, false, true, 0, high.x - low.x, 0, high.y - low.y) or {}) do
		if inside(room, occupant:getPosition()) then
			quest.warn(player, "Someone is still inside the encounter.")
			return false
		end
	end

	local now = os.time()
	nextToken = nextToken + 1
	local run = { room = room, token = nextToken, deadline = now + (room.duration or 600), actors = {}, team = {}, phaseAt = now + 140, wave = 0 }
	active[key] = run
	if key == "defense" and not quest.ritual.prepare(run, owned, member, spawn) then
		reset(key, run)
		quest.warn(player, "The ritual could not start.")
		return false
	end
	if key == "heart" and not quest.belly.prepare(run, owned, member, spawn) then
		reset(key, run)
		quest.warn(player, "The chamber could not be prepared.")
		return false
	end
	if room.essences then
		quest.vampire.prepare(run, owned, member, spawn, forget)
	end
	if not spawnNext(run) then
		reset(key, run)
		quest.warn(player, "The encounter could not start.")
		return false
	end
	for _, add in ipairs(room.adds or {}) do
		local id = spawn(run, add[1], add[2], add[3] or "add")
		if not id then
			reset(key, run)
			quest.warn(player, "The encounter could not start.")
			return false
		end
	end
	local teamSize = 0
	local function admit(candidate)
		if quest.travel(candidate, room.entry, room.effect) then
			teamSize = teamSize + 1
			run.team[candidate:getId()] = { guid = candidate:getGuid(), login = candidate:getLastLoginSaved() }
			if room == rooms.inkwing or room == rooms.leonard then
				candidate:sendTextMessage(MESSAGE_POTION, "You have ten minutes to kill and loot this boss, else you will lose that chance and will be kicked out.")
			elseif run.belly then
				candidate:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Ten minutes to destroy the Vampiric Heart! The Flesh and Heart reflect your damage. Avoid area attacks and stay five squares from the Heart.")
			elseif run.ritual then
				candidate:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Protect Anaztassja! Take both tools from the eastern boxes. Step on one magic sign, then walk over each fallen Abomination to upgrade your spell.")
			end
			quest.data(candidate):set("arena", key)
			if room.cooldown and not line then
				quest.data(candidate):set("next-" .. key, now + room.cooldown)
			end
		end
	end
	local source = player:getPosition()
	if line then
		for _, candidate in ipairs(line) do
			admit(candidate)
		end
		if teamSize ~= #line then
			reset(key, run)
			return false
		end
		run.started = true
		if run.vampire then
			quest.vampire.start(run)
			for _, candidate in ipairs(line) do
				quest.data(candidate):set("next-" .. key, os.time() + room.cooldown)
			end
		end
		run.deadline = os.time() + (room.duration or 600)
	else
		admit(player)
		run.started = next(run.team) ~= nil
	end
	if not next(run.team) then
		reset(key, run)
		return false
	end
	if party and not line then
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
	if run and (run.ritual or run.vampire or run.room == rooms.inkwing or run.room == rooms.leonard) and member(run, player:getId()) then
		if not exitPlayer(player, run.room, run.won) then
			return false
		end
		run.team[player:getId()].left = true
		return true
	end
	if not run or run.won or not member(run, player:getId()) then
		return exitPlayer(player, rooms[key], run and run.won and member(run, player:getId()))
	end
	quest.warn(player, "Defeat the objective before leaving through this portal.")
	return false
end

local death = CreatureEvent("SummerQuestObjective")
function death.onDeath(creature, corpse)
	local id = creature:getId()
	local run = actorRuns[id]
	if not run or run.won or run.failed or owned(run, id) ~= creature or not inside(run.room, creature:getPosition()) or os.time() >= run.deadline then
		return true
	end
	local actor = run.actors[id]
	if (run.belly or run.vampire or run.room == rooms.inkwing or run.room == rooms.leonard) and (not run.started or creature:getHealth() > 0) then
		return true
	end
	forget(run, id)
	if run.belly and actor.role == "ooze" then
		quest.belly.respawn(run, actor.home)
	end
	if run.ritual and not quest.ritual.death(run, actor.role, corpse) then
		return true
	end
	if run.vampire and not quest.vampire.death(run, actor.role, id) then
		return true
	end
	if actor.role == "wave" or actor.role == "leader" then
		run.remaining = run.remaining - 1
	end
	if id ~= run.objective then
		return true
	end
	if run.belly and creature:getPosition() ~= run.room.objective[2] then
		return true
	end
	run.won = true
	if run.vampire then
		quest.vampire.cleanup(run)
		clearActors(run)
	end
	if run.belly then
		quest.belly.cleanup(run)
		clearActors(run)
	end
	if run.ritual then
		quest.ritual.cleanup(run)
	end
	if run.belly or run.vampire then
		run.deadline = os.time() + 60
	elseif run.room ~= rooms.inkwing and run.room ~= rooms.leonard then
		run.deadline = math.min(run.deadline, os.time() + 60)
	end
	for playerId in pairs(run.team) do
		local player = member(run, playerId)
		if player then
			if run.room == rooms.inkwing and player:getStorageValue(quest.book) == 1 then
				quest.data(player):set("inkwing-defeated", true)
			elseif run.room.advance then
				quest.advance(player, run.room.storage, run.room.advance)
			end
			if run.belly then
				player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The Vampiric Heart has been destroyed! Leave through the southern teleport.")
			end
			if run.vampire then
				player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Vladrukh is dead! Return to Anaztassja by the blood pool and greet her.")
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
	if run and run.ritual and owned(run, id) == target then
		for _, part in ipairs({ damage.primary, damage.secondary }) do
			part.value = 0
		end
		return
	end
	if run and run.vampire and owned(run, id) == target then
		quest.vampire.combat(run, id, damage)
	end
end
protection:register()

local recovery = CreatureEvent("SummerQuestArenaLogin")
function recovery.onLogin(player)
	quest.syncTusksJournal(player)
	quest.syncBookJournal(player)
	local data = quest.data(player)
	if player:getStorageValue(quest.tusks) == 2 then
		data:remove("dance")
	end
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
		if now >= run.deadline or not present or run.failed then
			reset(key, run)
		elseif not run.won then
			local objective = run.objective and owned(run, run.objective)
			if run.vampire then
				if not quest.vampire.tick(run, now) then
					reset(key, run)
				end
			elseif run.belly and not quest.belly.tick(run, now) then
				reset(key, run)
			elseif run.ritual and not quest.ritual.tick(run, now) then
				reset(key, run)
			elseif run.room.waves and run.remaining == 0 then
				run.remaining = nil
				if not spawnNext(run) then
					reset(key, run)
				end
			elseif run.objective and not objective then
				reset(key, run)
			end
		end
	end
	return true
end
pulse:interval(1000)
pulse:register()

quest.step(Position(32523, 31761, 9), 50339, function(player, previous)
	if player:getPosition() == Position(32523, 31761, 9) and not quest.start(player, "inkwing") then
		quest.travel(player, previous, CONST_ME_INK_EXPLOSION)
	end
end)
quest.step(Position(32530, 31766, 9), 50339, function(player)
	if player:getPosition() == Position(32530, 31766, 9) then
		quest.leave(player, "inkwing")
	end
end)
quest.step(Position(32287, 32843, 14), 1949, function(player)
	quest.leave(player, "tropical")
end)
quest.step(Position(32167, 32843, 14), 1949, function(player)
	quest.leave(player, "mariner")
end)
quest.step(Position(32236, 32833, 14), 1949, function(player)
	quest.leave(player, "archivist")
end)
quest.fixed(Position(32951, 31463, 15), 2342, function(player)
	quest.start(player, "vladrukh")
end)
quest.step(Position(32918, 31457, 15), 36973, function(player)
	if player:getPosition() == Position(32918, 31457, 15) then
		quest.leave(player, "vladrukh")
	end
end)
quest.fixed(Position(32946, 31508, 14), 2342, function(player)
	quest.start(player, "heart")
end)
quest.fixed(Position(32951, 31428, 15), 2342, function(player)
	quest.start(player, "defense")
end)
