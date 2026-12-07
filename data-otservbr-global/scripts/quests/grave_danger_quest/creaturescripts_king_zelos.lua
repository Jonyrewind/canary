local name = "king zelos"
local kingPosition = Position(33443, 31545, 13)
local cleansePosition = Position(33443, 31539, 13)
local kingRoomFrom = Position(33433, 31535, 13)
local kingRoomTo = Position(33453, 31555, 13)
local hexSubId = 1784
local ritualLimit = 12 * 60
local liches = {
	rewar = { name = "Rewar the Bloody", position = Position(33463, 31562, 13) },
	red = { name = "The Red Knight", position = Position(33423, 31562, 13) },
	magnor = { name = "Magnor Mournbringer", position = Position(33463, 31529, 13) },
	nargol = { name = "Nargol the Impaler", position = Position(33423, 31529, 13) },
}
local fetterPositions = { Position(33460, 31562, 13), Position(33466, 31562, 13) }
local shardPositions = { Position(33462, 31528, 13), Position(33464, 31528, 13), Position(33462, 31530, 13), Position(33464, 31530, 13) }
local soldierPositions = { Position(33440, 31544, 13), Position(33446, 31544, 13), Position(33443, 31549, 13) }
local redKnightAdds = {
	{ name = "Vampiric Blood", position = Position(33420, 31559, 13) },
	{ name = "Vampiric Blood", position = Position(33426, 31565, 13) },
	{ name = "Vampiric Blood", position = Position(33420, 31565, 13) },
	{ name = "Risen Soldier", position = Position(33421, 31563, 13) },
	{ name = "Risen Soldier", position = Position(33426, 31559, 13) },
	{ name = "Risen Soldier", position = Position(33425, 31564, 13) },
}

local function spawnLich(run, key)
	local lich = liches[key]
	local monster = run:spawn(lich.name, lich.position, true)
	if not monster then
		return false
	end
	run.liches[key] = monster:getId()
	monster:registerEvent("GraveDangerRitualDeath")
	return true
end

local function spawnAdd(run, monsterName, position, objective)
	local monster = run:spawn(monsterName, position, true)
	if not monster then
		return false
	end
	run.adds[monster:getId()] = { name = monsterName, position = position, objective = objective }
	monster:registerEvent("GraveDangerRitualAddDeath")
	return true
end

local function shieldRewar(run)
	local rewar = run:monster(run.liches.rewar)
	if not rewar then
		return true
	end
	rewar:teleportTo(liches.rewar.position)
	rewar:setType("Rewar the Bloody Inv")
	run:setDamageImmune(rewar, true)
	run.fetters = 0
	for _, position in ipairs(fetterPositions) do
		position:sendMagicEffect(CONST_ME_MAGIC_BLUE)
		if spawnAdd(run, "Fetter", position, "rewar") then
			run.fetters = run.fetters + 1
		end
	end
	return run.fetters == #fetterPositions
end

local function repeatRewarShield(run)
	if not shieldRewar(run) then
		run:abort()
	end
end

local function removeHex(player)
	player:removeCondition(CONDITION_GREATERHEX, CONDITIONID_COMBAT, hexSubId)
end

local function clearHexes(run)
	for _, player in ipairs(run.zone:getPlayers()) do
		removeHex(player)
	end
end

local function startRitual()
	local run = GraveDanger.startRoom(name, clearHexes)
	run.liches = {}
	run.cleared = {}
	run.adds = {}
	for key in pairs(liches) do
		if not spawnLich(run, key) then
			run:finish()
			return false
		end
	end
	if not shieldRewar(run) or not spawnAdd(run, "Risen Soldier", Position(33465, 31563, 13), "rewar") then
		run:finish()
		return false
	end
	for _, add in ipairs(redKnightAdds) do
		if not spawnAdd(run, add.name, add.position, "red") then
			run:finish()
			return false
		end
	end
	return true
end

local function clearObjective(run, key)
	if run.cleared[key] then
		return
	end
	run.cleared[key] = true
	for id, add in pairs(run.adds) do
		if add.objective == key then
			run.adds[id] = nil
			run:remove(id)
		end
	end
	for lich in pairs(liches) do
		if not run.cleared[lich] then
			return
		end
	end

	local king = run:spawn("King Zelos", kingPosition)
	if not king then
		run:abort()
		return
	end
	run.king = king:getId()
	run.damageMultiplier = 1 - math.min(1, math.max(0, (os.time() - run.started) / ritualLimit))
	run:setDamageImmune(king, run.damageMultiplier == 0)
	king:registerEvent("BossLeverOnDeath")
	for _, position in ipairs(soldierPositions) do
		spawnAdd(run, "Risen Soldier", position, "king")
	end
	run.zone:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The ritual has ended. The way to King Zelos is open.")
end

local function regrowNargol(run, massId)
	if run.mass ~= massId or run.cleared.nargol then
		return
	end
	run.mass = nil
	run:remove(massId)
	if not spawnLich(run, "nargol") then
		run:abort()
	end
end

local function spawnMass(run)
	local mass = run:spawn("Regenerating Mass", liches.nargol.position, true)
	if not mass then
		run:abort()
		return
	end
	run.mass = mass:getId()
	mass:registerEvent("GraveDangerRitualDeath")
	run:after(30000, regrowNargol, run.mass)
end

local function splitMagnor(run)
	run.shards = {}
	for _, position in ipairs(shardPositions) do
		local shard = run:spawn("Shard of Magnor", position, true)
		if not shard then
			run:abort()
			return
		end
		run.shards[shard:getId()] = true
		shard:registerEvent("GraveDangerRitualDeath")
		shard:registerEvent("GraveDangerMagnorDamage")
	end
end

local function hurtPlayers(run, position, range, damageType, damage, effect)
	position:sendMagicEffect(effect)
	for _, player in ipairs(run.zone:getPlayers()) do
		if player:getPosition():getDistance(position) <= range then
			doTargetCombatHealth(0, player, damageType, -damage, -damage, CONST_ME_NONE)
		end
	end
end

local ritualDeath = CreatureEvent("GraveDangerRitualDeath")
function ritualDeath.onDeath(creature)
	local run = GraveDanger.room(name, creature)
	if not run then
		return true
	end
	local id = creature:getId()
	run:forget(id)
	if run.liches.rewar == id then
		run.liches.rewar = nil
		clearObjective(run, "rewar")
	elseif run.liches.red == id then
		run.liches.red = nil
		clearObjective(run, "red")
	elseif run.liches.nargol == id then
		run.liches.nargol = nil
		run:after(1, spawnMass)
	elseif run.mass == id then
		run.mass = nil
		clearObjective(run, "nargol")
	elseif run.liches.magnor == id then
		run.liches.magnor = nil
		run:after(1, splitMagnor)
	elseif run.shards and run.shards[id] then
		run.shards[id] = nil
		hurtPlayers(run, creature:getPosition(), 2, COMBAT_LIFEDRAIN, 2000, CONST_ME_MAGIC_RED)
		if not next(run.shards) then
			clearObjective(run, "magnor")
		end
	end
	return true
end
ritualDeath:register()

local function finishOtherShards(run, struckId)
	for id in pairs(run.shards) do
		local shard = id ~= struckId and run:monster(id)
		if shard then
			shard:addHealth(-shard:getHealth(), COMBAT_LIFEDRAIN)
		end
	end
end

local shardDamage = CreatureEvent("GraveDangerMagnorDamage")
function shardDamage.onHealthChange(creature, attacker, primary, primaryType, secondary, secondaryType)
	local run = GraveDanger.room(name, creature)
	if run and run.shards[creature:getId()] then
		local damage = GraveDanger.hitDamage(primary, primaryType, secondary, secondaryType)
		local healing = primaryType == COMBAT_HEALING and primary or 0
		local health = math.min(creature:getMaxHealth(), creature:getHealth() - damage + healing)
		if health <= 0 then
			run:after(1, finishOtherShards, creature:getId())
		else
			for id in pairs(run.shards) do
				local shard = id ~= creature:getId() and run:monster(id)
				if shard then
					shard:setHealth(health)
				end
			end
		end
	end
	return primary, primaryType, secondary, secondaryType
end
shardDamage:register()

local function respawnAdd(run, monsterName, objective, x, y, z)
	if not run.cleared[objective] and not spawnAdd(run, monsterName, Position(x, y, z), objective) then
		run:after(3000, respawnAdd, monsterName, objective, x, y, z)
	end
end

local addDeath = CreatureEvent("GraveDangerRitualAddDeath")
function addDeath.onDeath(creature)
	local run = GraveDanger.room(name, creature)
	local id = creature:getId()
	local add = run and run.adds[id]
	if not add then
		return true
	end
	run.adds[id] = nil
	run:forget(id)
	if add.name == "Fetter" then
		run.fetters = run.fetters - 1
		local rewar = run:monster(run.liches.rewar)
		if rewar and run.fetters == 0 then
			rewar:teleportTo(liches.rewar.position)
			rewar:setType("Rewar the Bloody")
			run:setDamageImmune(rewar, false)
			run:after(18000, repeatRewarShield)
		end
		return true
	end

	if add.name == "Vampiric Blood" then
		local position = creature:getPosition()
		local red = run:monster(run.liches.red)
		if red and red:getPosition():getDistance(position) <= 1 then
			doTargetCombatHealth(0, red, COMBAT_DROWNDAMAGE, -22500, -22500, CONST_ME_BUBBLES)
		end
		hurtPlayers(run, position, 1, COMBAT_DROWNDAMAGE, 1000, CONST_ME_BUBBLES)
	end
	run:after(8000, respawnAdd, add.name, add.objective, add.position.x, add.position.y, add.position.z)
	return true
end
addDeath:register()

local rewarDamage = CreatureEvent("rewar_the_bloody")
function rewarDamage.onHealthChange(creature, attacker, primary, primaryType, secondary, secondaryType)
	local run = GraveDanger.room(name, creature)
	if run and run.fetters > 0 and primaryType ~= COMBAT_HEALING then
		return 0, primaryType, 0, secondaryType
	end
	return primary, primaryType, secondary, secondaryType
end
rewarDamage:register()

local zelosDamage = CreatureEvent("zelos_damage")
function zelosDamage.onHealthChange(creature, attacker, primary, primaryType, secondary, secondaryType)
	local run = GraveDanger.room(name, creature)
	if run and run.king == creature:getId() then
		if primaryType ~= COMBAT_HEALING then
			primary = primary * run.damageMultiplier
		end
		if secondaryType ~= COMBAT_HEALING then
			secondary = secondary * run.damageMultiplier
		end
	end
	return primary, primaryType, secondary, secondaryType
end
zelosDamage:register()

local zelosDeath = CreatureEvent("GraveDangerZelosDeath")
function zelosDeath.onDeath(creature)
	local run = GraveDanger.room(name, creature)
	if run and run.king == creature:getId() then
		GraveDanger.awardBoss(run, creature, "KingZelos")
		run:finish()
	end
	return true
end
zelosDeath:register()

local beam = Combat()
beam:setParameter(COMBAT_PARAM_TYPE, COMBAT_DEATHDAMAGE)
beam:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_MORTAREA)
beam:setArea(createCombatArea(AREA_BEAM7))
function onZelosHexHit(creature, target)
	local run = GraveDanger.room(name, creature)
	if not run or not target:isPlayer() or target:getCondition(CONDITION_GREATERHEX, CONDITIONID_COMBAT, hexSubId) then
		return
	end
	local hex = Condition(CONDITION_GREATERHEX)
	hex:setParameter(CONDITION_PARAM_SUBID, hexSubId)
	hex:setParameter(CONDITION_PARAM_TICKS, 24 * 60 * 1000)
	hex:setParameter(CONDITION_PARAM_STAT_MAXHITPOINTSPERCENT, 40)
	target:addCondition(hex)
end
beam:setCallback(CALLBACK_PARAM_TARGETCREATURE, "onZelosHexHit")

local spell = Spell("instant")
function spell.onCastSpell(creature, variant)
	return beam:execute(creature, variant)
end
spell:name("zelos greater hex")
spell:words("zelos greater hex")
spell:needDirection(true)
spell:needLearn(true)
spell:isAggressive(true)
spell:register()

local function expandDeathRing(run, x, y, z, radius)
	if not run:monster(run.king) then
		return
	end
	local position = Position(x, y, z)
	for _, player in ipairs(run.zone:getPlayers()) do
		local playerPosition = player:getPosition()
		if playerPosition:getDistance(position) == radius and playerPosition:isInRange(kingRoomFrom, kingRoomTo) then
			doTargetCombatHealth(0, player, COMBAT_DEATHDAMAGE, -1200, -2000, CONST_ME_MORTAREA)
		end
	end
	for dx = -radius, radius do
		for dy = -radius, radius do
			if math.max(math.abs(dx), math.abs(dy)) == radius then
				local edge = Position(x + dx, y + dy, z)
				local tile = Tile(edge)
				if tile and tile:isWalkable(false, false, false, true, true) then
					edge:sendMagicEffect(CONST_ME_MORTAREA)
				end
			end
		end
	end
	if radius == 6 then
		run.deathRing = false
	else
		run:after(1000, expandDeathRing, x, y, z, radius + 1)
	end
end

local deathRing = Spell("instant")
function deathRing.onCastSpell(creature)
	local run = GraveDanger.room(name, creature)
	if not run or run.king ~= creature:getId() or run.deathRing then
		return false
	end
	run.deathRing = true
	local position = creature:getPosition()
	position:sendMagicEffect(CONST_ME_MORTAREA)
	run:after(1000, expandDeathRing, position.x, position.y, position.z, 1)
	return true
end
deathRing:name("zelos death ring")
deathRing:words("zelos death ring")
deathRing:needLearn(true)
deathRing:isAggressive(true)
deathRing:register()

local cleanse = MoveEvent()
function cleanse.onStepIn(creature, item, position)
	local player = creature:getPlayer()
	local run = GraveDanger.room(name)
	if not run or not run:monster(run.king) or not player or not player:getCondition(CONDITION_GREATERHEX, CONDITIONID_COMBAT, hexSubId) then
		return true
	end
	local tile = Tile(position)
	if tile and tile:getItemById(32415) and run:spawn("Unleashed Hex", position, true) then
		removeHex(player)
		position:sendMagicEffect(CONST_ME_HOLYAREA)
	end
	return true
end
cleanse:position(cleansePosition)
cleanse:register()

GraveDanger.startZelos = startRitual
GraveDanger.removeZelosHex = removeHex
