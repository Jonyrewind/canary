local quest = WinterQuests
local rooms = {
	{
		name = "Fatal Bug",
		required = 4,
		lever = Position(32744, 31532, 15),
		exit = Position(32747, 31538, 15),
		center = Position(32747, 31562, 15),
		entry = Position(32747, 31566, 15),
		escape = Position(32751, 31555, 15),
		relic = Position(32716, 31553, 15),
		relicId = 52339,
	},
	{
		name = "Eldritch Dragon Lord",
		required = 5,
		lever = Position(32810, 31600, 15),
		exit = Position(32812, 31609, 15),
		center = Position(32778, 31605, 15),
		entry = Position(32778, 31610, 15),
		escape = Position(32787, 31609, 15),
		relic = Position(32747, 31606, 15),
		relicId = 52340,
	},
	{
		name = "Ice Horror",
		required = 6,
		lever = Position(32845, 31532, 15),
		leverId = 52343,
		exit = Position(32845, 31540, 15),
		center = Position(32846, 31481, 15),
		entry = Position(32846, 31516, 15),
		escape = Position(32850, 31519, 15),
		relic = Position(32848, 31450, 15),
		relicId = 52341,
	},
	{
		name = "The Gravedigger",
		required = 7,
		lever = Position(32790, 31534, 15),
		exit = Position(32791, 31542, 15),
		center = Position(32789, 31571, 15),
		entry = Position(32789, 31576, 15),
		escape = Position(32782, 31580, 15),
		relic = Position(32825, 31568, 15),
		relicId = 52342,
	},
	{
		name = "Bone Overlord",
		required = 9,
		lever = Position(32866, 31573, 15),
		exit = Position(32866, 31584, 15),
		center = Position(32852, 31610, 15),
		entry = Position(32852, 31618, 15),
		escape = Position(32858, 31622, 15),
	},
	{
		name = "Court Warlock",
		court = true,
		required = 10,
		lever = Position(33842, 32141, 3),
		exit = Position(33842, 32147, 3),
		center = Position(33838, 32138, 2),
		entry = Position(33838, 32145, 2),
	},
}

local adventurers = {
	{ "Yorik Youngbook", 1593, 0, 0 },
	{ "Percy Peacetinker", 1594, -2, -1 },
	{ "Grendel Greenlunch", 1596, 2, -1 },
	{ "Fiona Firstdream", 1595, -2, 1 },
	{ "Nigel Neverguess", 1823, 2, 1 },
}
local ward = {
	["Frozen Raubritter"] = COMBAT_ICEDAMAGE,
	["Raging Raubritter"] = COMBAT_FIREDAMAGE,
	["Energised Raubritter"] = COMBAT_ENERGYDAMAGE,
	["Poisoned Raubritter"] = COMBAT_EARTHDAMAGE,
}
local knights = { "Frozen Raubritter", "Raging Raubritter", "Energised Raubritter", "Poisoned Raubritter" }
local dragons = {
	{ name = "Zharvorin", pos = Position(32858, 31610, 15), element = COMBAT_DEATHDAMAGE, alternative = COMBAT_PHYSICALDAMAGE, condition = CONDITION_ROOTED },
	{ name = "Elyrax", pos = Position(32858, 31617, 15), element = COMBAT_DEATHDAMAGE, alternative = COMBAT_HOLYDAMAGE, condition = CONDITION_PARALYZE },
	{ name = "Scarith", pos = Position(32848, 31618, 15), element = COMBAT_ICEDAMAGE, condition = CONDITION_DRUNK },
	{ name = "Myzareth", pos = Position(32848, 31610, 15), element = COMBAT_ENERGYDAMAGE, condition = CONDITION_FEARED },
}

-- Only the active run can consume a death. A reset or timeout never calls the victory path.
if WinterArenaReset then
	WinterArenaReset()
end
local active = {}
local function offset(pos, x, y)
	return Position(pos.x + x, pos.y + y, pos.z)
end

local function inPrison(pos)
	return pos.z == 15 and pos.x >= 32837 and pos.x <= 32841 and pos.y >= 31632 and pos.y <= 31639
end

local function inside(room, pos)
	if room.required == 9 and inPrison(pos) then
		return true
	end
	local center = room.center
	return pos.z == center.z and math.abs(pos.x - center.x) <= 10 and pos.y >= center.y - 9 and pos.y <= room.entry.y + 5
end

local function participant(run, id)
	local info = run.team[id]
	local player = Player(id)
	if player and info and player:getGuid() == info.guid and player:getLastLoginSaved() == info.session and player:getHealth() > 0 and inside(run.room, player:getPosition()) then
		return player
	end
end

local function each(run, callback)
	local count = 0
	for id, info in pairs(run.team) do
		local player = participant(run, id)
		if player then
			count = count + 1
			callback(player, info)
		end
	end
	return count
end

local function owned(run, id)
	local actor = run.actors[id]
	local monster = actor and Monster(id)
	if monster and monster:getName() == actor.name and monster:getStorageValue("winter-run") == run.token and table.contains(monster:getEvents(CREATURE_EVENT_DEATH), "WinterObjective") then
		return monster
	end
end

local function forget(run, id)
	run.actors[id] = nil
	local values = monsterStorage[id]
	if values and values["winter-run"] == run.token then
		values["winter-run"] = nil
		if not next(values) then
			monsterStorage[id] = nil
		end
	end
end

local function clear(run)
	for id in pairs(run.actors) do
		local monster = owned(run, id)
		forget(run, id)
		if monster and monster:getHealth() > 0 then
			monster:remove()
		end
	end
end

local function finish(run)
	if active[run.room.name] ~= run then
		return
	end
	active[run.room.name] = nil
	clear(run)
	each(run, function(player)
		quest.travel(player, run.room.exit)
	end)
end

function WinterArenaReset()
	for _, run in pairs(active) do
		finish(run)
	end
end

local function spawn(run, name, pos, role, element)
	local monster = Game.createMonster(name, pos, run.tick > 0, false)
	if not monster then
		return nil
	end
	if not monster:registerEvent("WinterObjective") then
		monster:remove()
		return nil
	end
	local id = monster:getId()
	monster:setStorageValue("winter-run", run.token)
	run.actors[id] = { name = name, role = role, element = element }
	return id
end

local function objective(run, name)
	run.objective = spawn(run, name, run.room.center, "objective")
	return run.objective ~= nil
end

local function wave(run)
	run.wave = run.wave + 1
	local center = run.room.center
	if run.wave == 4 then
		return objective(run, run.room.name)
	end
	for i, dx in ipairs({ -4, -2, 2, 4 }) do
		local name = knights[i]
		if run.wave == 3 then
			name = i % 2 == 0 and "Falcon Knight" or "Falcon Paladin"
		end
		if not spawn(run, name, offset(center, dx, 3), "wave") then
			return false
		end
	end
	return true
end

local function start(run)
	local room = run.room
	if room.court then
		return wave(run)
	elseif room.required == 4 then
		for _, delta in ipairs({ { -4, 0 }, { 4, 0 }, { 0, 2 } }) do
			if not spawn(run, "Bright Crystal", offset(room.center, unpack(delta)), "crystal") then
				return false
			end
		end
		run.remaining = #adventurers
		for _, member in ipairs(adventurers) do
			local id = spawn(run, member[1], offset(room.center, member[3], member[4]), "adventurer")
			if not id then
				return false
			end
			run.actors[id].look = member[2]
		end
		return true
	elseif room.required == 5 then
		for _, dx in ipairs({ -4, 4 }) do
			for _, dy in ipairs({ -4, 4 }) do
				if not spawn(run, "Pulsating Lava", offset(room.center, dx, dy), "lava") then
					return false
				end
			end
		end
	elseif room.required == 6 then
		run.blockades = 2
		for _, pos in ipairs({ Position(32846, 31505, 15), Position(32848, 31498, 15) }) do
			if not spawn(run, "Ice Blockade", pos, "blockade") then
				return false
			end
		end
	elseif room.required == 9 then
		run.cages = 4
		for _, dragon in ipairs(dragons) do
			local id = spawn(run, dragon.name .. "'s Soulcage", dragon.pos, "cage", dragon.element)
			local spirit = spawn(run, dragon.name .. "'s Spirit", offset(dragon.pos, 0, dragon.pos.y == 31610 and 3 or -3), "spirit")
			if not id or not spirit then
				return false
			end
			run.actors[id].spirit = spirit
			run.actors[id].alternative = dragon.alternative
			run.actors[id].condition = dragon.condition
		end
		return true
	end
	return objective(run, room.name)
end

local function won(run)
	run.victory = true
	run.deadline = os.time() + (run.room.court and 10 or 90)
	clear(run)
	local room = run.room
	each(run, function(player, info)
		if room.court then
			if player:getStorageValue(quest.stag) == 10 then
				quest.advance(player, quest.stag, 11)
			end
		elseif room.required == 9 then
			quest.advance(player, quest.roost, 10)
		else
			if room.required == 7 and info.stacks >= 18 and info.stacks < 20 then
				player:addAchievement("Razor's Edge")
			end
			if player:getStorageValue(quest.roost) == room.required then
				quest.data(player):set("relic-" .. room.required, true)
			end
		end
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, room.court and "The court is free. You will leave shortly." or "Victory! Take the portal to leave.")
	end)
end

local function findActor(creature)
	local id = creature:getId()
	for _, run in pairs(active) do
		local actor = run.actors[id]
		if actor and creature:getName() == actor.name and creature:getStorageValue("winter-run") == run.token then
			local current = Monster(id)
			if not current or current == creature then
				return run, actor
			end
		end
	end
end

local death = CreatureEvent("WinterObjective")
function death.onDeath(creature)
	local run, actor = findActor(creature)
	if not run or run.victory or os.time() >= run.deadline then
		return true
	end
	local id = creature:getId()
	forget(run, id)
	if actor.role == "crystal" then
		each(run, function(player, info)
			player:addMana(-1500)
			info.hex = run.tick + 10
		end)
	elseif actor.role == "adventurer" then
		run.remaining = run.remaining - 1
		if run.remaining == 0 then
			run.nextBoss = run.room.name
		end
	elseif actor.role == "wave" then
		for _, other in pairs(run.actors) do
			if other.role == "wave" then
				return true
			end
		end
		run.nextWave = true
	elseif actor.role == "blockade" then
		run.blockades = run.blockades - 1
	elseif actor.role == "cage" then
		local spirit = owned(run, actor.spirit)
		forget(run, actor.spirit)
		if spirit then
			spirit:remove()
		end
		run.cages = run.cages - 1
		if run.cages == 0 then
			run.nextBoss = run.room.name
		end
	elseif actor.role == "objective" and id == run.objective then
		run.objective = nil
		if actor.name == run.room.name then
			won(run)
		end
	end
	return true
end
death:register()

-- The combat hook includes reflected damage that bypasses onHealthChange.
local protection = EventCallback("WinterCombat")
function protection.creatureOnCombat(caster, target, damage)
	if not target or not next(active) then
		return
	end
	if not target:isMonster() then
		if caster and caster:isMonster() and target:isPlayer() then
			local _, attacker = findActor(caster)
			if attacker and attacker.avatar then
				for _, part in ipairs({ damage.primary, damage.secondary }) do
					if part.type ~= COMBAT_HEALING and part.value < 0 then
						part.value = math.floor(part.value * 1.5)
					end
				end
			end
		end
		return
	end
	local run, actor = findActor(target)
	if not run then
		return
	end
	local cannon = run.cannon == target:getId()
	local info = caster and run.team[caster:getId()]
	local totems = 0
	if actor.name == "Eldritch Dragon Lord" then
		for _, other in pairs(run.actors) do
			if other.name == "Flame Totem" then
				totems = totems + 1
			end
		end
	end
	for _, part in ipairs({ damage.primary, damage.secondary }) do
		if part.type ~= COMBAT_HEALING and part.value < 0 then
			if (ward[actor.name] and ward[actor.name] == part.type) or actor.role == "spirit" or (actor.role == "cage" and part.type ~= actor.element and part.type ~= actor.alternative) then
				part.value = 0
			elseif actor.role == "blockade" and not cannon then
				part.value = 0
			elseif actor.name == "Ice Horror" and not cannon and (run.blockades > 0 or target:getHealth() > target:getMaxHealth() / 2) then
				part.value = 0
			elseif (actor.name == "Eldritch Dragon Lord" and part.type == COMBAT_FIREDAMAGE) or (actor.name == "The Gravedigger" and part.type == COMBAT_DEATHDAMAGE) then
				part.value = 0
			elseif totems > 0 then
				part.value = math.ceil(part.value * math.max(0, 3 - totems) / 3)
			elseif actor.avatar or info and info.hex and run.tick < info.hex then
				part.value = math.ceil(part.value / 2)
			end
		end
	end
end
protection:register()

local function strike(creature, element, amount, effect)
	doTargetCombatHealth(0, creature, element, -amount, -amount, effect)
end

local function inflict(player, kind)
	local condition = Condition(kind)
	condition:setParameter(CONDITION_PARAM_TICKS, 3000)
	if kind == CONDITION_PARALYZE then
		condition:setFormula(-0.5, 0, -0.5, 0)
	end
	player:addCondition(condition)
end

local function ice(run)
	if run.mark and run.tick >= run.mark.due then
		local pos = run.mark.position
		run.mark = nil
		pos:sendMagicEffect(CONST_ME_ICEAREA)
		each(run, function(player)
			if player:getPosition():getDistance(pos) <= 2 then
				strike(player, COMBAT_ICEDAMAGE, 850, CONST_ME_ICEAREA)
				inflict(player, CONDITION_ROOTED)
			end
		end)
		for id, actor in pairs(run.actors) do
			local monster = owned(run, id)
			if monster and monster:getPosition():getDistance(pos) <= 2 and (actor.role == "blockade" or actor.name == "Ice Crawler" or (actor.name == "Ice Horror" and run.blockades == 0)) then
				run.cannon = id
				strike(monster, COMBAT_NEUTRALDAMAGE, 35000, CONST_ME_HITAREA)
				run.cannon = nil
			end
		end
	end
	if run.tick % 5 == 0 and not run.mark then
		local targets = {}
		each(run, function(player)
			table.insert(targets, player:getPosition())
		end)
		if #targets > 0 then
			local pos = targets[math.random(#targets)]
			run.mark = { position = pos, due = run.tick + 3 }
			pos:sendMagicEffect(CONST_ME_TUTORIALARROW)
		end
	end
	local boss = owned(run, run.objective)
	if boss and not run.crawlers and boss:getHealth() <= boss:getMaxHealth() / 2 then
		run.crawlers = true
		for dx = -4, 4 do
			for _, dy in ipairs({ -2, 2 }) do
				spawn(run, "Ice Crawler", offset(run.room.center, dx, dy), "add")
			end
		end
	end
end

local function gaze(run)
	local targets = {}
	each(run, function(player, info)
		if not inPrison(player:getPosition()) then
			table.insert(targets, player:getId())
		end
		if info.drain and run.tick <= info.drain and (info.drain - run.tick) % 2 == 0 then
			player:addMana(-math.floor(player:getMaxMana() / 20))
		end
		if info.curse and run.tick <= info.curse and (info.curse - run.tick) % 4 == 0 then
			local center = player:getPosition()
			each(run, function(other)
				if other:getPosition():getDistance(center) <= 1 then
					strike(other, COMBAT_PHYSICALDAMAGE, 850, CONST_ME_HITAREA)
				end
			end)
		end
	end)
	for id, actor in pairs(run.actors) do
		if actor.role == "eye" and run.tick >= actor.due then
			local eye = owned(run, id)
			forget(run, id)
			if eye then
				local pos = eye:getPosition()
				eye:remove()
				each(run, function(player)
					if player:getPosition():getDistance(pos) <= 2 then
						strike(player, COMBAT_NEUTRALDAMAGE, math.floor(player:getMaxHealth() / 4), CONST_ME_MORTAREA)
					end
				end)
			end
		end
	end
	if #targets == 0 or run.tick % 12 ~= 0 then
		return
	end
	local id = targets[math.random(#targets)]
	local player = participant(run, id)
	if not player then
		return
	end
	local info = run.team[id]
	local choice = math.random(5)
	if choice == 1 then
		local prisoner = false
		each(run, function(other)
			prisoner = prisoner or inPrison(other:getPosition())
		end)
		if not prisoner then
			for _, x in ipairs({ 32839, 32840 }) do
				local pos = Position(x, 31633, 15)
				if not Tile(pos):getTopCreature() then
					spawn(run, "Bone Barrier", pos, "barrier")
				end
			end
			quest.travel(player, Position(32840, 31638, 15))
		end
	elseif choice == 2 then
		local eye = spawn(run, "An Eye", player:getPosition(), "eye")
		if eye then
			run.actors[eye].due = run.tick + 4
		end
	elseif choice == 3 then
		strike(player, COMBAT_NEUTRALDAMAGE, math.floor(player:getHealth() * 0.15), CONST_ME_MORTAREA)
	elseif choice == 4 then
		info.drain = run.tick + 10
	else
		info.curse = run.tick + 16
	end
end

local function pulse(run)
	run.tick = run.tick + 1
	if run.nextWave then
		run.nextWave = nil
		if not wave(run) then
			finish(run)
		end
		return
	elseif run.nextBoss then
		local name = run.nextBoss
		run.nextBoss = nil
		if not objective(run, name) then
			finish(run)
		end
		return
	end
	local room = run.room
	if room.court and run.wave <= 2 then
		each(run, function(player, info)
			local pos = player:getPosition()
			if info.last and info.last ~= pos and (quest.at(pos, 20428) or quest.at(pos, 20431) or quest.at(pos, 20434)) then
				strike(player, COMBAT_DEATHDAMAGE, 950, CONST_ME_MORTAREA)
			end
			info.last = pos
		end)
	end
	if room.required == 6 then
		ice(run)
		if run.tick % 8 == 0 then
			each(run, function(player)
				inflict(player, CONDITION_DRUNK)
				inflict(player, math.random(2) == 1 and CONDITION_ROOTED or CONDITION_FEARED)
			end)
		end
	elseif room.required == 4 then
		for id, actor in pairs(run.actors) do
			local monster = owned(run, id)
			if actor.look and not actor.avatar and monster and monster:getHealth() <= monster:getMaxHealth() / 4 then
				actor.avatar = true
				monster:setOutfit({ lookType = actor.look })
			end
		end
	elseif room.court and run.wave <= 2 and run.tick % 7 == 0 then
		each(run, function(player, info)
			if info.slot == 1 then
				spawn(run, knights[math.random(#knights)], player:getPosition(), "add")
			end
		end)
	elseif room.court and run.wave <= 2 and run.tick % 12 == 0 then
		each(run, function(player, info)
			quest.travel(player, offset(room.center, info.slot - 3, 5))
		end)
	elseif room.required == 7 and run.tick % 6 == 0 then
		if run.tick % 30 == 0 then
			spawn(run, "Enthralled Dragon", offset(room.center, -3, 0), "add")
		end
		local boss = owned(run, run.objective)
		if boss then
			local pos = boss:getPosition()
			each(run, function(player, info)
				local p = player:getPosition()
				if math.abs(p.x - pos.x) <= 1 or math.abs(p.y - pos.y) <= 1 then
					info.stacks = info.stacks + 1
					player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Gravedigger marks: " .. info.stacks)
					strike(player, COMBAT_NEUTRALDAMAGE, info.stacks >= 20 and player:getHealth() or 500, CONST_ME_MORTAREA)
				end
			end)
		end
	elseif room.required == 5 and run.tick % 5 == 0 then
		local boss = owned(run, run.objective)
		local changes = {}
		for id, actor in pairs(run.actors) do
			local lava = owned(run, id)
			if boss and lava and actor.role == "lava" then
				local pos = lava:getPosition()
				local radius = actor.name == "Pulsating Lava" and 2 or actor.name == "Eruption" and 4 or 6
				if boss:getPosition():getDistance(pos) <= radius then
					boss:addHealth(2500)
				end
				each(run, function(player)
					if player:getPosition():getDistance(pos) <= radius then
						strike(player, COMBAT_FIREDAMAGE, radius * 160, CONST_ME_FIREAREA)
					end
				end)
				if run.tick % 30 == 0 and radius < 6 then
					changes[id] = { pos, radius == 2 and "Eruption" or "Flame Totem" }
				end
			end
		end
		for id, change in pairs(changes) do
			local old = owned(run, id)
			forget(run, id)
			if old then
				old:remove()
				spawn(run, change[2], change[1], "lava")
			end
		end
	elseif room.required == 9 then
		gaze(run)
		if run.tick % 3 ~= 0 then
			return
		end
		for id, actor in pairs(run.actors) do
			if actor.role == "cage" then
				local cage, spirit = owned(run, id), owned(run, actor.spirit)
				if cage and spirit and not actor.returned and cage:getHealth() <= cage:getMaxHealth() / 2 then
					actor.returned = true
					spirit:teleportTo(offset(cage:getPosition(), 0, 1))
				end
				if cage and run.tick % 9 == 0 and math.random(run.cages) == 1 then
					each(run, function(player)
						inflict(player, actor.condition)
					end)
				end
				if cage and spirit and cage:getPosition():getDistance(spirit:getPosition()) <= 2 then
					cage:addHealth(5000)
				end
			end
		end
	end
end

local function leave(run, player)
	local room = run.room
	if run.victory and room.relic then
		return quest.travel(player, offset(room.relic, 0, 1))
	end
	return quest.travel(player, room.exit)
end

local function enter(room, leader)
	if room.relic and leader:getStorageValue(quest.roost) == room.required and quest.data(leader):get("relic-" .. room.required) then
		quest.travel(leader, offset(room.relic, 0, 1))
		return
	end
	if active[room.name] or #Game.getSpectators(room.center, false, true, 10, 10, 9, room.entry.y + 5 - room.center.y) > 0 then
		leader:sendCancelMessage("The room is in use.")
		return
	end
	local run = { room = room, token = {}, team = {}, actors = {}, wave = 0, tick = 0, deadline = os.time() + 900 }
	local stage = room.court and quest.stag or quest.roost
	for slot = 1, 5 do
		local tile = Tile(offset(room.lever, 0, slot))
		local player = tile and tile:getTopCreature()
		if slot == 1 and player ~= leader then
			leader:sendCancelMessage("Stand on the first stone to lead your team.")
			return
		end
		if player and player:isPlayer() then
			if not player:isPremium() or player:isPzLocked() or player:getLevel() < (room.court and 250 or 450) or player:getStorageValue(stage) < room.required or not player:canFightBoss(room.name) or (room.court and not quest.data(player):get("banner")) or (not room.court and not quest.hasHead(player)) then
				leader:sendCancelMessage(player:getName() .. " is not ready. Check access, level, premium, combat lock, talisman and boss cooldown.")
				return
			end
			run.team[player:getId()] = { guid = player:getGuid(), session = player:getLastLoginSaved(), slot = slot, stacks = 0 }
		end
	end
	active[room.name] = run
	if not start(run) then
		finish(run)
		leader:sendCancelMessage("The encounter could not start.")
		return
	end
	for id, info in pairs(run.team) do
		if not quest.travel(Player(id), offset(room.entry, info.slot - 3, 0)) then
			finish(run)
			return
		end
	end
	each(run, function(player)
		player:setBossCooldown(room.name, os.time() + 20 * 3600)
	end)
end

for _, room in ipairs(rooms) do
	quest.fixed(room.lever, room.leverId or 8911, function(player)
		enter(room, player)
	end, room.court)
	if room.escape then
		quest.step(room.escape, 36973, function(player, previous)
			local run = active[room.name]
			if run and participant(run, player:getId()) then
				if run.victory then
					leave(run, player)
				else
					player:teleportTo(previous, true)
				end
			else
				quest.travel(player, room.exit)
			end
		end)
	end
	if room.relic then
		quest.fixed(room.relic, room.relicId, function(player)
			local key = "relic-" .. room.required
			local data = quest.data(player)
			if data:get(key) and player:getStorageValue(quest.roost) == room.required then
				if not quest.hasHead(player) then
					player:sendCancelMessage("Bring the jade dragon head to attune to this relic.")
					return
				end
				-- One of each access item on the first clear. Retry individual deliveries after a full backpack.
				for _, id in ipairs({ 52708, 52709 }) do
					local delivered = key .. "-" .. id
					if not data:get(delivered) then
						if not quest.give(player, id) then
							return
						end
						data:set(delivered, true)
					end
				end
				data:set("attuned", room.required)
				player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Use your jade dragon head to report the discovery.")
				data:remove(key)
			end
			quest.travel(player, room.exit)
		end)
	end
end

quest.step(Position(32840, 31632, 15), 37001, function(player)
	local run = active["Bone Overlord"]
	if run and participant(run, player:getId()) then
		quest.travel(player, run.room.entry)
	else
		quest.travel(player, Position(32866, 31584, 15))
	end
end)

local recovery = CreatureEvent("WinterArenaLogin")
function recovery.onLogin(player)
	for _, room in ipairs(rooms) do
		if inside(room, player:getPosition()) then
			local run = active[room.name]
			if not run or not participant(run, player:getId()) then
				quest.travel(player, room.exit)
			end
			break
		end
	end
	return true
end
recovery:register()

local generation = WinterArenaReset
local clock = GlobalEvent("WinterArenaClock")
function clock.onThink()
	if generation ~= WinterArenaReset then
		return true
	end
	for _, run in pairs(active) do
		local missing = false
		for id in pairs(run.actors) do
			if not owned(run, id) then
				missing = true
				break
			end
		end
		if missing or each(run, function() end) == 0 or os.time() >= run.deadline then
			if run.victory then
				each(run, function(player)
					leave(run, player)
				end)
			end
			finish(run)
		elseif not run.victory then
			pulse(run)
		end
	end
	return true
end
clock:interval(1000)
clock:register()
