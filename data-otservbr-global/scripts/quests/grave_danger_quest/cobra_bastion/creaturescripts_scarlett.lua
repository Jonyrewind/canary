local name = "scarlett etzel"
local centersX = { [33392] = true, [33396] = true, [33400] = true }
local centersY = { [32644] = true, [32648] = true, [32652] = true }
local mirrors = {
	{ x = -2, y = -2, id = 31474 },
	{ x = 2, y = -2, id = 31475 },
	{ x = -2, y = 2, id = 31477 },
	{ x = 2, y = 2, id = 31476 },
}

local function matchingMirrors(position)
	if not centersX[position.x] or not centersY[position.y] then
		return false
	end
	for _, mirror in ipairs(mirrors) do
		local tile = Tile(Position(position.x + mirror.x, position.y + mirror.y, position.z))
		if not tile or not tile:getItemById(mirror.id) then
			return false
		end
	end
	return true
end

local function shatterMirrors(position)
	for _, mirror in ipairs(mirrors) do
		local tile = Tile(Position(position.x + mirror.x, position.y + mirror.y, position.z))
		local item = tile and tile:getItemById(mirror.id)
		if item then
			item:transform(mirror.id == 31477 and 31474 or mirror.id + 1)
			item:getPosition():sendMagicEffect(CONST_ME_POFF)
		end
	end
end

local health = CreatureEvent("scarlettHealth")
function health.onHealthChange(creature, attacker, primary, primaryType, secondary, secondaryType)
	local run = GraveDanger.room(name, creature)
	if not run or GraveDanger.hitDamage(primary, primaryType, secondary, secondaryType) == 0 then
		return primary, primaryType, secondary, secondaryType
	end
	if not run.vulnerable then
		creature:addHealth(5000)
		return 0, primaryType, 0, secondaryType
	end

	local position = creature:getPosition()
	if not matchingMirrors(position) then
		return primary, primaryType, secondary, secondaryType
	end

	run.vulnerable = false
	run:setDamageImmune(creature, true)
	creature:setMoveLocked(false)
	shatterMirrors(position)
	position:sendMagicEffect(CONST_ME_GROUNDSHAKER)
	for _, player in ipairs(run.zone:getPlayers()) do
		local playerPosition = player:getPosition()
		local dx = math.abs(playerPosition.x - position.x)
		local dy = math.abs(playerPosition.y - position.y)
		if dx <= 2 and dy <= 2 and dx + dy < 4 then
			doTargetCombatHealth(0, player, COMBAT_AGONYDAMAGE, -7500, -7500, CONST_ME_GROUNDSHAKER)
		end
	end
	return -7500, COMBAT_AGONYDAMAGE, 0, secondaryType
end
health:register()

local death = CreatureEvent("GraveDangerScarlettDeath")
function death.onDeath(creature)
	local run = GraveDanger.room(name, creature)
	if run and run.boss == creature:getId() then
		GraveDanger.awardBoss(run, creature, "Scarlett")
		run:finish()
	end
	return true
end
death:register()
