local quest = FeasterOfSouls
local name = "The Pale Worm"
local subId = 47019
local weakPosition = Position(33805, 31505, 15)

function quest.removeHex(player)
	if not player:getCondition(CONDITION_GREATERHEX, CONDITIONID_COMBAT, subId) then
		return false
	end
	player:removeCondition(CONDITION_GREATERHEX, CONDITIONID_COMBAT, subId)
	return true
end

local function applyHex(player)
	local hex = Condition(CONDITION_GREATERHEX)
	hex:setParameter(CONDITION_PARAM_SUBID, subId)
	hex:setParameter(CONDITION_PARAM_TICKS, 25 * 60 * 1000)
	hex:setParameter(CONDITION_PARAM_BUFF_DAMAGEDEALT, 50)
	hex:setParameter(CONDITION_PARAM_BUFF_HEALINGRECEIVED, 50)
	hex:setParameter(CONDITION_PARAM_STAT_MAXHITPOINTSPERCENT, 40)
	player:addCondition(hex)
	player:setStorageValue(quest.storage.PaleWormEntrance, -1)
end

local function closeHole(run, key)
	local entry = run.holes[key]
	if entry then
		local tile = Tile(entry.position)
		local ground = tile and tile:getGround()
		if ground and ground:getId() == 385 then
			ground:transform(entry.ground)
		end
		run.holes[key] = nil
	end
end

function quest.cleanWorm(run)
	run:eachPlayer(quest.removeHex)
	for key in pairs(run.holes or {}) do
		closeHole(run, key)
	end
end

local function spawnGreed(run, position)
	run:spawn("Greed Worm", position)
end

local function tick(run)
	local boss = run:monster(run.boss)
	local weak = run:monster(run.proxy)
	if not boss or not weak then
		run:abort()
		return
	end
	weak:setHealth(boss:getHealth())
	local counts = { [14] = 0, [15] = 0 }
	for id, monsterName in pairs(run.monsters) do
		if monsterName == "Greed Worm" then
			local worm = run:monster(id)
			if worm then
				local floor = worm:getPosition().z
				counts[floor] = (counts[floor] or 0) + 1
			else
				run:remove(id)
			end
		end
	end
	if counts[14] < 6 then
		spawnGreed(run, boss:getPosition())
	end
	if run.lower and counts[15] < 6 then
		spawnGreed(run, weakPosition)
	end
	if run.damage >= run.threshold and not run:monster(run.hunger) then
		local hunger = run:spawn("Hunger Worm", boss:getPosition())
		if hunger then
			run.hunger = hunger:getId()
			run.damage = 0
			run.threshold = math.random(5000, 9000)
		end
	end
	run:eachPlayer(function(player)
		local id = player:getId()
		if player:getPosition().z == 15 then
			local steps = math.min((run.steps[id] or 0) + 1, 7)
			run.steps[id] = steps
			local amount = -250 * 2 ^ (steps - 1)
			doTargetCombatHealth(0, player, COMBAT_DEATHDAMAGE, amount, amount, CONST_ME_SMALLCLOUDS)
		else
			run.steps[id] = nil
		end
	end)
	run:after(3000, tick)
end

function quest.startWorm(run, boss)
	run.holes, run.steps = {}, {}
	run.damage, run.threshold = 0, math.random(5000, 9000)
	local weak = run:spawn("A Weak Spot", weakPosition)
	if not weak then
		return false
	end
	run.proxy = weak:getId()
	boss:registerEvent("PaleWormPhase")
	for i = 1, 2 do
		spawnGreed(run, boss:getPosition())
	end
	-- Consume each maze pass only after that player actually arrives.
	BossLever[name:lower()].lever:setTeleportPlayerFunc(function(player)
		if run.zone:isInZone(player:getPosition()) and run:participant(player) then
			applyHex(player)
		end
	end)
	run:after(3000, tick)
	return true
end

local phase = CreatureEvent("PaleWormPhase")
function phase.onHealthChange(creature, attacker, primary, primaryType, secondary, secondaryType)
	local run = quest.run(name, creature)
	if run then
		local hit = (primaryType ~= COMBAT_HEALING and math.max(0, -primary) or 0) + (secondaryType ~= COMBAT_HEALING and math.max(0, -secondary) or 0)
		run.damage = run.damage + hit
	end
	return primary, primaryType, secondary, secondaryType
end
phase:register()

local hunger = CreatureEvent("HungerWormDeath")
function hunger.onDeath(creature)
	local run = quest.run(name, creature)
	if not run or run.hunger ~= creature:getId() then
		return true
	end
	local pos = creature:getPosition()
	local tile = Tile(pos)
	local ground = tile and tile:getGround()
	local below = Tile(Position(pos.x, pos.y, 15))
	if ground and pos.z == 14 and below and below:isWalkable(false, false, true) and ground:getId() ~= 385 and not tile:getItemById(1949) then
		local key = pos:toString()
		run.holes[key] = { position = pos, ground = ground:getId() }
		ground:transform(385)
		run:after(10000, closeHole, key)
		if not run.lower then
			run.lower = true
			for i = 1, 2 do
				spawnGreed(run, weakPosition)
			end
		end
	end
	return true
end
hunger:register()

local login = CreatureEvent("FeasterHexRecovery")
function login.onLogin(player)
	quest.removeHex(player)
	return true
end
login:register()
