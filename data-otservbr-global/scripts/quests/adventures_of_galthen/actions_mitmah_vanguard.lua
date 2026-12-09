local bossPosition = Position(34067, 31409, 11)
local guards = {
	{ name = "Mitmah Scout", position = Position(34065, 31410, 11) },
	{ name = "Mitmah Scout", position = Position(34070, 31410, 11) },
	{ name = "Mitmah Seer", position = Position(34066, 31412, 11) },
	{ name = "Iks Yapunac", position = Position(34072, 31414, 11) },
}
local pulsePositions = { Position(34060, 31408, 11), bossPosition, Position(34074, 31412, 11) }
local lever
local run

local function reset()
	if run then
		local boss = Monster(run.bossId)
		if boss and boss:getName() == "Mitmah Vanguard" then
			boss:setReward(false)
		else
			GlobalBosses[run.bossId] = nil
		end
		lever:getZone():removeMonsters()
		run = nil
	end
end

local function createVanguard()
	reset()
	local boss = Game.createMonster("Mitmah Vanguard", bossPosition, false, true)
	if not boss then
		return false
	end
	for _, guard in ipairs(guards) do
		if not Game.createMonster(guard.name, guard.position, false, true) then
			boss:setReward(false)
			lever:getZone():removeMonsters()
			return false
		end
	end
	local participants = {}
	for _, player in ipairs(lever.lever:getPlayers()) do
		participants[player:getGuid()] = true
	end
	run = { bossId = boss:getId(), participants = participants, nextPulse = os.time() + 16 }
	boss:registerEvent("IksupanVanguardPulse")
	boss:registerEvent("IksupanVanguardDefeated")
	boss:registerEvent("BossLeverOnDeath")
	return true
end

local root = Condition(CONDITION_ROOTED)
root:setParameter(CONDITION_PARAM_TICKS, 2500)

local pulse = CreatureEvent("IksupanVanguardPulse")
function pulse.onThink(creature)
	local now = os.time()
	if not run or run.bossId ~= creature:getId() or now < run.nextPulse then
		return true
	end
	local zone = lever:getZone()
	local players = zone:getPlayers()
	if #players == 0 or not zone:isInZone(creature:getPosition()) then
		return true
	end
	if not run.pulsePosition then
		run.teleportPulse = not run.teleportPulse
		run.pulsePosition = creature:getPosition()
		if run.teleportPulse then
			run.pulsePosition = pulsePositions[math.random(#pulsePositions)]
			for _, player in ipairs(players) do
				player:addCondition(root)
			end
		end
		run.pulsePosition:sendMagicEffect(CONST_ME_ENERGYAREA)
		creature:say("Lightning gathers around the vanguard!", TALKTYPE_MONSTER_YELL)
		run.nextPulse = now + 2
		return true
	end
	if run.teleportPulse then
		creature:teleportTo(run.pulsePosition)
	end
	local center = run.pulsePosition
	center:sendMagicEffect(CONST_ME_ENERGYAREA)
	for _, player in ipairs(players) do
		if center:getDistance(player:getPosition()) <= 5 then
			doTargetCombatHealth(creature, player, COMBAT_ENERGYDAMAGE, -4300, -5970, CONST_ME_ENERGYHIT, ORIGIN_SPELL)
		end
	end
	run.pulsePosition = nil
	run.nextPulse = now + 16
	return true
end
pulse:register()

local defeated = CreatureEvent("IksupanVanguardDefeated")
function defeated.onDeath(creature)
	local zone = lever:getZone()
	if not run or run.bossId ~= creature:getId() or not zone:isInZone(creature:getPosition()) then
		return true
	end
	local participants = run.participants
	run = nil
	for _, player in ipairs(zone:getPlayers()) do
		if participants[player:getGuid()] then
			player:addAchievement("Museum Goer")
			player:addOutfitAddon(1597, 2)
			player:addOutfitAddon(1598, 2)
		end
	end
	for _, monster in ipairs(zone:getMonsters()) do
		if monster:getId() ~= creature:getId() then
			monster:remove()
		end
	end
	return true
end
defeated:register()

local config = {
	boss = {
		name = "Mitmah Vanguard",
		createFunction = createVanguard,
	},
	leverItemId = 33017,
	timeAfterKill = 60,
	onUseExtra = IksupanPartTwo.checkSanctuaryAccess,
	onTimeout = reset,
	playerPositions = {
		{ pos = Position(34048, 31431, 11), teleport = Position(34067, 31415, 11) },
		{ pos = Position(34049, 31431, 11), teleport = Position(34067, 31415, 11) },
		{ pos = Position(34050, 31431, 11), teleport = Position(34067, 31415, 11) },
		{ pos = Position(34051, 31431, 11), teleport = Position(34067, 31415, 11) },
		{ pos = Position(34052, 31431, 11), teleport = Position(34067, 31415, 11) },
	},
	specPos = {
		from = Position(34054, 31400, 11),
		to = Position(34081, 31419, 11),
	},
	exit = Position(34060, 31432, 11),
}

lever = BossLever(config)
lever:position(Position(34047, 31431, 11))
lever:register()
