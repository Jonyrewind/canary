local name = "earl osam"
local center = Position(33488, 31438, 13)
local sphereSpots = {
	Position(33480, 31438, 13),
	Position(33488, 31430, 13),
	Position(33496, 31438, 13),
	Position(33488, 31446, 13),
}
local nextChannel
local function endChannel(run)
	local boss = run:monster(run.boss)
	if not boss or not run.channeling then
		return
	end
	for id in pairs(run.spheres) do
		run:remove(id)
	end
	run.spheres = {}
	run.channeling = false
	run:setDamageImmune(boss, false)
	boss:setType("Earl Osam")
	boss:setMoveLocked(false)

	for _, player in ipairs(run.zone:getPlayers()) do
		local position = player:getPosition()
		if math.abs(position.x - center.x) + math.abs(position.y - center.y) == 1 then
			local farther = Position(center.x + 3 * (position.x - center.x), center.y + 3 * (position.y - center.y), center.z)
			local tile = Tile(farther)
			if tile and tile:isWalkable() and run.zone:isInZone(farther) then
				player:teleportTo(farther)
				farther:sendMagicEffect(CONST_ME_TELEPORT)
			end
		end
	end
	run:after(35000, nextChannel)
end

local function moveSpheres(run, channel)
	local boss = run:monster(run.boss)
	if not boss or not run.channeling or run.channel ~= channel then
		return
	end
	for id, lane in pairs(run.spheres) do
		local sphere = run:monster(id)
		if sphere then
			local position = sphere:getPosition()
			local nextPosition = Position(position.x + lane.x, position.y + lane.y, center.z)
			if nextPosition == center then
				run.spheres[id] = nil
				run:remove(id)
				boss:addHealth(80000)
			else
				sphere:teleportTo(nextPosition, true)
			end
		else
			run.spheres[id] = nil
		end
	end
	if next(run.spheres) then
		run:after(2000, moveSpheres, channel)
	else
		endChannel(run)
	end
end

nextChannel = function(run)
	local boss = run:monster(run.boss)
	if not boss then
		return
	end

	boss:teleportTo(center)
	boss:setType("Channeling Earl Osam")
	boss:setMoveLocked(true)
	run.channeling = true
	run:setDamageImmune(boss, true)
	run.channel = run.channel + 1
	for _, position in ipairs(sphereSpots) do
		local sphere = run:spawn("Magical Sphere", position, false, true)
		if not sphere then
			run:abort()
			return
		end
		run.spheres[sphere:getId()] = {
			x = position.x == center.x and 0 or (center.x > position.x and 1 or -1),
			y = position.y == center.y and 0 or (center.y > position.y and 1 or -1),
		}
		sphere:setMoveLocked(true)
	end
	run:after(2000, moveSpheres, run.channel)
	run:after(22000, function(active, channel)
		if active.channel == channel then
			endChannel(active)
		end
	end, run.channel)
end

function GraveDanger.startOsam()
	local run = GraveDanger.startRoom(name)
	local boss = run:spawn("Earl Osam", Position(33488, 31441, 13))
	if not boss then
		run:finish()
		return false
	end
	run.boss = boss:getId()
	run.spheres = {}
	run.channel = 0
	boss:registerEvent("BossLeverOnDeath")
	run:after(30000, nextChannel)
	return true
end

local shield = CreatureEvent("earl_osam_transform")
function shield.onHealthChange(creature, attacker, primary, primaryType, secondary, secondaryType)
	local run = GraveDanger.room(name, creature)
	if run and run.channeling and primaryType ~= COMBAT_HEALING then
		creature:getPosition():sendMagicEffect(CONST_ME_BLOCKHIT)
		return 0, primaryType, 0, secondaryType
	end
	return primary, primaryType, secondary, secondaryType
end
shield:register()

local sphereDeath = CreatureEvent("sphere_death")
function sphereDeath.onDeath(creature)
	local run = GraveDanger.room(name, creature)
	if run and run.spheres[creature:getId()] then
		run.spheres[creature:getId()] = nil
		run:forget(creature:getId())
	end
	return true
end
sphereDeath:register()

local death = CreatureEvent("GraveDangerOsamDeath")
function death.onDeath(creature)
	local run = GraveDanger.room(name, creature)
	if run and run.boss == creature:getId() then
		GraveDanger.awardBoss(run, creature, "EarlOsam", "Cormaya")
		run:finish()
	end
	return true
end
death:register()
