local config = {
	bossName = "Brain Head",
	requiredLevel = 250,
	timeToFightAgain = 20, -- In hour
	destination = Position(31963, 32324, 10),
	exitPosition = Position(31971, 32325, 10),
}

local entrancesTiles = {
	{ x = 31937, y = 32324, z = 10 },
	{ x = 31937, y = 32325, z = 10 },
	{ x = 31937, y = 32326, z = 10 },
	{ x = 31951, y = 32310, z = 10 },
	{ x = 31952, y = 32309, z = 10 },
	{ x = 31952, y = 32310, z = 10 },
	{ x = 31953, y = 32309, z = 10 },
	{ x = 31953, y = 32310, z = 10 },
	{ x = 31954, y = 32310, z = 10 },
	{ x = 31954, y = 32311, z = 10 },
	{ x = 31955, y = 32311, z = 10 },
	{ x = 31956, y = 32309, z = 10 },
	{ x = 31956, y = 32310, z = 10 },
	{ x = 31956, y = 32311, z = 10 },
	{ x = 31957, y = 32308, z = 10 },
	{ x = 31957, y = 32309, z = 10 },
	{ x = 31957, y = 32310, z = 10 },
	{ x = 31951, y = 32339, z = 10 },
	{ x = 31952, y = 32339, z = 10 },
	{ x = 31953, y = 32339, z = 10 },
	{ x = 31953, y = 32340, z = 10 },
	{ x = 31954, y = 32340, z = 10 },
	{ x = 31955, y = 32340, z = 10 },
	{ x = 31955, y = 32341, z = 10 },
	{ x = 31969, y = 32323, z = 10 },
	{ x = 31969, y = 32324, z = 10 },
	{ x = 31969, y = 32325, z = 10 },
	{ x = 31969, y = 32326, z = 10 },
	{ x = 31969, y = 32327, z = 10 },
	{ x = 31970, y = 32323, z = 10 },
	{ x = 31970, y = 32324, z = 10 },
	{ x = 31970, y = 32326, z = 10 },
}

local zone = Zone("boss." .. toKey(config.bossName))
local encounter = Encounter("Brain Head", {
	zone = zone,
	timeToSpawnMonsters = "50ms",
})

zone:blockFamiliars()
zone:setRemoveDestination(config.exitPosition)

local locked = false
local activeBrain

function encounter:onMonsterSpawn(monster)
	if monster:getName() == config.bossName then
		activeBrain = monster:getId()
	end
end

function encounter:onReset()
	locked = false
	activeBrain = nil
	encounter:removeMonsters()
end

encounter:addRemoveMonsters():autoAdvance()
encounter:addBroadcast("You've entered the Brain Head's lair."):autoAdvance()
encounter
	:addSpawnMonsters({
		{
			name = "Brain Head",
			positions = {
				Position(31954, 32325, 10),
			},
		},
		{
			name = "Bad Thought",
			positions = { Position(31950, 32325, 10), Position(31958, 32325, 10) },
		},
		{
			name = "Cerebellum",
			positions = {
				Position(31953, 32324, 10),
				Position(31955, 32324, 10),
				Position(31953, 32326, 10),
				Position(31955, 32326, 10),
				Position(31960, 32320, 10),
				Position(31960, 32330, 10),
				Position(31947, 32320, 10),
				Position(31947, 32330, 10),
			},
		},
	})
	:autoAdvance("30s")

encounter
	:addStage({
		start = function()
			locked = true
		end,
	})
	:autoAdvance("270s")

encounter:addRemovePlayers():autoAdvance()

encounter:startOnEnter()
encounter:register()

local teleportBoss = MoveEvent()
function teleportBoss.onStepIn(creature, item, position, fromPosition)
	if not creature or not creature:isPlayer() then
		return false
	end
	local player = creature
	if FeasterOfSouls.stage(player) == 2 then
		FeasterOfSouls.advance(player, 3)
	end
	if not FeasterOfSouls.access(player, 6) then
		player:teleportTo(fromPosition, true)
		player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "A pulsing barrier blocks the way. Report to Para Norbert.")
		return true
	end
	if locked then
		player:teleportTo(config.exitPosition, true)
		player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "There's already someone fighting with " .. config.bossName .. ".")
		return false
	end
	if zone:countPlayers(IgnoredByMonsters) >= 5 then
		player:teleportTo(config.exitPosition, true)
		player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The boss room is full.")
		return false
	end
	local timeLeft = player:getBossCooldown(config.bossName) - os.time()
	local isAccountNormal = creature:getAccountType() < ACCOUNT_TYPE_GAMEMASTER
	if timeLeft > 0 and isAccountNormal then
		player:teleportTo(config.exitPosition, true)
		player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have to wait " .. Game.getTimeInWords(timeLeft) .. " to face " .. config.bossName .. " again!")
		player:getPosition():sendMagicEffect(CONST_ME_POFF)
		return false
	end
	if not player:teleportTo(config.destination) then
		return true
	end
	player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
	player:setBossCooldown(config.bossName, os.time() + config.timeToFightAgain * 3600)
	player:sendBosstiaryCooldownTimer()
	return true
end

for _, registerPosition in ipairs(entrancesTiles) do
	teleportBoss:position(registerPosition)
end

teleportBoss:type("stepin")
teleportBoss:register()

SimpleTeleport(Position(31946, 32334, 10), config.exitPosition)

local death = CreatureEvent("FeasterBrainDeath")
function death.onDeath(creature)
	if activeBrain == creature:getId() and zone:isInZone(creature:getPosition()) then
		activeBrain = nil
		for _, player in ipairs(zone:getPlayers()) do
			if FeasterOfSouls.stage(player) == 6 then
				FeasterOfSouls.advance(player, 7)
			end
		end
	end
	return true
end
death:register()

local energy = CreatureEvent("FeasterBrainEnergy")
function energy.onHealthChange(creature, attacker, primary, primaryType, secondary, secondaryType)
	local heal = 0
	if primaryType == COMBAT_ENERGYDAMAGE then
		heal = math.max(0, -primary)
		primary = 0
	end
	if secondaryType == COMBAT_ENERGYDAMAGE then
		heal = heal + math.max(0, -secondary)
		secondary = 0
	end
	if heal > 0 then
		creature:addHealth(heal)
	end
	return primary, primaryType, secondary, secondaryType
end
energy:register()
