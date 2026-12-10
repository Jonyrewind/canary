local quest = IksupanPartTwo
local bossName = "Atab"
local publicSpawn = Position(34008, 31591, 10)
local vaultCenter = Position(34038, 31562, 10)
local vaultEntrance = Position(34042, 31564, 10)
local vaultExit = Position(34043, 31568, 10)
local vaultCache = Position(34039, 31562, 10)
local trialSpawn = Position(34037, 31561, 10)
local trial = quest.vaultTrial
local publicFight
local publicRange, trialRange = 12, 5
local chargeLimit, pulseRadius = 1200, 4

local function vaultPlayers()
	return Game.getSpectators(vaultCenter, false, true, 5, 5, 3, 3)
end

local function within(position, center, range)
	return position.z == center.z and center:getDistance(position) <= range
end

local function responsiblePlayer(creature)
	if not creature then
		return nil
	end
	local master = creature:getMaster()
	return creature:getPlayer() or (master and master:getPlayer())
end

local function canChallenge(player)
	local progress = quest.progress(player)
	return progress:get("part-two-started") and not quest.hasKey(player, "east") and quest.hasAucarAddon(player)
end

local function removeAtab(creature)
	if creature and creature:getName() == bossName then
		creature:setReward(false)
		creature:remove()
	end
end

local function releaseTrial()
	local keeper = Monster(trial.keeperId)
	trial = nil
	quest.vaultTrial = nil
	removeAtab(keeper)
end

local function startTrial(player)
	local keeper = Game.createMonster(bossName, trialSpawn)
	if not keeper then
		return false
	end
	trial = { keeperId = keeper:getId(), playerGuid = player:getGuid(), deadline = os.time() + 300 }
	quest.vaultTrial = trial
	if not quest.travel(player, vaultEntrance) then
		releaseTrial()
		return false
	end
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have five minutes to defeat Atab in the sealed vault.")
	return true
end

quest.registerAction(Position(34043, 31567, 10), 40458, function(player)
	if trial then
		player:sendCancelMessage("A trial is in progress inside the vault.")
	elseif quest.hasKey(player, "east") then
		return quest.travel(player, vaultEntrance)
	else
		player:sendCancelMessage("Obtain the Mitmah East Key from Atab to open this passage.")
	end
	return true
end)

quest.registerAction(Position(34035, 31567, 10), 40458, function(player)
	if not quest.requireStarted(player) then
		return true
	end
	if not canChallenge(player) then
		player:sendCancelMessage("The solo trial is for an Ancient Aucar with the first addon who still needs the Mitmah East Key.")
		return true
	end
	if trial or #vaultPlayers() > 0 then
		player:sendCancelMessage("The vault is occupied. Try again when it is empty.")
		return true
	end
	return startTrial(player)
end)

quest.registerAction(Position(34043, 31565, 10), 33017, function(player)
	if not quest.travel(player, vaultExit) then
		return false
	end
	if trial and trial.playerGuid == player:getGuid() then
		releaseTrial()
	end
	return true
end)

local timeout = GlobalEvent("IksupanVaultTrialTimeout")
function timeout.onThink()
	if trial then
		local owner
		for _, player in ipairs(vaultPlayers()) do
			if player:getGuid() == trial.playerGuid then
				owner = player
				break
			end
		end
		if not owner or os.time() >= trial.deadline then
			releaseTrial()
			if owner then
				quest.travel(owner, vaultExit)
				owner:sendCancelMessage("The trial against Atab has expired.")
			end
		end
	end
	return true
end
timeout:interval(1000)
timeout:register()

local function fightFor(keeper)
	if keeper:isRemoved() or keeper:getName() ~= bossName then
		return nil
	end
	local id = keeper:getId()
	if trial and trial.keeperId == id then
		return trial, vaultCenter, trialRange
	end
	if keeper:getSpawnPosition() ~= publicSpawn then
		return nil
	end
	if not publicFight or publicFight.keeperId ~= id then
		publicFight = { keeperId = id }
	end
	return publicFight, publicSpawn, publicRange
end

local charge = CreatureEvent("IksupanAtabCharge")
function charge.onHealthChange(keeper, attacker, primary, primaryType, secondary, secondaryType)
	local fight, center, range = fightFor(keeper)
	local position = keeper:getPosition()
	local player = responsiblePlayer(attacker)
	if fight and player and within(position, center, range) and within(player:getPosition(), center, range) and primaryType ~= COMBAT_HEALING then
		local primaryEnergy = primaryType == COMBAT_ENERGYDAMAGE and math.abs(primary) or 0
		local secondaryEnergy = secondaryType == COMBAT_ENERGYDAMAGE and math.abs(secondary) or 0
		if not fight.burstAt then
			fight.charge = math.min(chargeLimit, (fight.charge or 0) + primaryEnergy + secondaryEnergy)
		end
		if fight == publicFight and (primary ~= 0 or secondary ~= 0) then
			fight.challengerGuid = canChallenge(player) and player:getGuid() or nil
		end
	end
	return primary, primaryType, secondary, secondaryType
end
charge:register()

local function transferChallenger(keeper, fight)
	if not fight.challengerGuid or keeper:getHealth() > keeper:getMaxHealth() / 2 then
		return false
	end
	local guid = fight.challengerGuid
	fight.challengerGuid = nil
	if trial or #vaultPlayers() > 0 then
		return false
	end
	local players = Game.getSpectators(publicSpawn, false, true, publicRange, publicRange, publicRange, publicRange)
	local player = #players == 1 and players[1]
	if not player or player:getGuid() ~= guid or not canChallenge(player) or not within(player:getPosition(), keeper:getPosition(), 6) then
		return false
	end
	if not startTrial(player) then
		return false
	end
	publicFight = nil
	removeAtab(keeper)
	return true
end

local combat = CreatureEvent("IksupanAtabCombat")
function combat.onThink(keeper)
	local fight, center, range = fightFor(keeper)
	if not fight or keeper:getHealth() <= 0 then
		return true
	end
	local position = keeper:getPosition()
	if fight == publicFight then
		if not within(position, center, range) then
			publicFight = nil
			removeAtab(keeper)
			return true
		end
		if transferChallenger(keeper, fight) then
			return true
		end
	elseif not within(position, center, range) or os.time() >= fight.deadline then
		return true
	end

	local now = os.time()
	if not fight.burstAt and (fight.charge or 0) >= chargeLimit then
		fight.burstAt = now + 3
		fight.burstPosition = position
		position:sendMagicEffect(CONST_ME_ENERGYAREA)
		keeper:say("FEEL THE WRATH OF PURE ENERGY!!!", TALKTYPE_MONSTER_YELL)
	elseif fight.burstAt and now >= fight.burstAt then
		local origin = fight.burstPosition
		fight.burstAt, fight.burstPosition, fight.charge = nil, nil, 0
		origin:sendMagicEffect(CONST_ME_ENERGYAREA)
		for _, player in ipairs(Game.getSpectators(origin, false, true, pulseRadius, pulseRadius, pulseRadius, pulseRadius)) do
			if keeper:isRemoved() or keeper:getHealth() <= 0 then
				break
			end
			local target = player:getPosition()
			if within(target, origin, pulseRadius) and within(target, center, range) and origin:isSightClear(target, true) and (fight == publicFight or player:getGuid() == fight.playerGuid) then
				doTargetCombatHealth(keeper, player, COMBAT_ENERGYDAMAGE, -2000, -3800, CONST_ME_ENERGYAREA, ORIGIN_SPELL)
			end
		end
	end
	return true
end
combat:register()

local defeated = CreatureEvent("IksupanAtabDefeated")
function defeated.onDeath(creature, _, _, mostDamage)
	if creature:getName() ~= bossName then
		return true
	end
	if publicFight and publicFight.keeperId == creature:getId() then
		publicFight = nil
	end
	local privateTrial = trial and creature:getId() == trial.keeperId and trial
	local position = creature:getPosition()
	if privateTrial then
		trial = nil
		quest.vaultTrial = nil
		if os.time() >= privateTrial.deadline or not within(position, vaultCenter, trialRange) then
			return true
		end
	elseif creature:getSpawnPosition() ~= publicSpawn or not within(position, publicSpawn, publicRange) then
		return true
	end
	local player = responsiblePlayer(mostDamage)
	if player and within(player:getPosition(), position, publicRange) and (not privateTrial or privateTrial.playerGuid == player:getGuid()) then
		local progress = quest.progress(player)
		if progress:get("part-two-started") and not quest.hasKey(player, "east") then
			if quest.giveKey(player, "east") then
				player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You obtained the Mitmah East Key. The sealed vault is open to you.")
			else
				player:sendCancelMessage("Make room in your inventory to receive the Mitmah East Key.")
			end
		end
	end
	return true
end
defeated:register()

local fixtures = GlobalEvent("IksupanVaultFixtures")
function fixtures.onStartup()
	local activeCache = Game.getStorageValue(GlobalStorage.IksupanSouthKeyChest)
	if type(activeCache) ~= "number" or activeCache < 1 or activeCache > 3 then
		Game.setStorageValue(GlobalStorage.IksupanSouthKeyChest, math.random(1, 3))
	end
	local tile = Tile(vaultCache)
	local ground = tile and tile:getGround()
	if ground and ground:getId() == 44578 and not tile:getItemById(12764) then
		Game.createItem(12764, 1, vaultCache)
	end
	return true
end
fixtures:register()

local caches = {
	{ position = Position(34068, 31612, 10), itemId = 5675 },
	{ position = Position(34047, 31579, 10), itemId = 12764 },
	{ position = vaultCache, itemId = 12764 },
}

for index, cache in ipairs(caches) do
	quest.registerAction(cache.position, cache.itemId, function(player)
		if not quest.requireStarted(player) then
			return true
		end
		local progress = quest.progress(player)
		if quest.hasKey(player, "south") then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You already have the Mitmah South Key.")
		elseif Game.getStorageValue(GlobalStorage.IksupanSouthKeyChest) == index then
			if quest.giveKey(player, "south") then
				progress:set("seal-south", true)
				player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You find the Mitmah South Key inside the cache.")
			else
				player:sendCancelMessage("Make room in your inventory to receive the Mitmah South Key.")
			end
		else
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "This cache is empty. The transferred content is in another cache.")
		end
		return true
	end)
end
