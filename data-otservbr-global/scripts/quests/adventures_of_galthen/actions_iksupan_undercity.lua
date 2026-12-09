local quest = IksupanPartTwo
local keeperName = "Undercity Vaultkeeper"
local publicSpawn = Position(34049, 31581, 10)
local vaultCenter = Position(34038, 31562, 10)
local vaultEntrance = Position(34042, 31564, 10)
local vaultExit = Position(34043, 31568, 10)
local vaultCache = Position(34039, 31562, 10)
local trialSpawn = Position(34037, 31561, 10)
local trial = quest.vaultTrial

local function vaultPlayers()
	return Game.getSpectators(vaultCenter, false, true, 5, 5, 3, 3)
end

local function releaseTrial()
	local keeper = Monster(trial.keeperId)
	trial = nil
	quest.vaultTrial = nil
	if keeper and keeper:getName() == keeperName and keeper:getPosition().z == vaultCenter.z and vaultCenter:getDistance(keeper:getPosition()) <= 5 then
		keeper:remove()
	end
end

quest.registerAction(Position(34043, 31567, 10), 40458, function(player)
	if trial then
		player:sendCancelMessage("A trial is in progress inside the vault.")
	elseif quest.progress(player):get("seal-east") then
		return quest.travel(player, vaultEntrance)
	else
		player:sendCancelMessage("Claim the east seal from the Vaultkeeper to open this passage.")
	end
	return true
end)

quest.registerAction(Position(34035, 31567, 10), 40458, function(player)
	if not quest.requireStarted(player) then
		return true
	end
	if not quest.hasAucarAddon(player) or quest.progress(player):get("seal-east") then
		player:sendCancelMessage("The solo trial is for an Ancient Aucar with the first addon who still needs the east seal.")
		return true
	end
	if trial or #vaultPlayers() > 0 then
		player:sendCancelMessage("The vault is occupied. Try again when it is empty.")
		return true
	end
	local keeper = Game.createMonster(keeperName, trialSpawn)
	if not keeper then
		return false
	end
	trial = { keeperId = keeper:getId(), playerGuid = player:getGuid(), deadline = os.time() + 300 }
	quest.vaultTrial = trial
	if not quest.travel(player, vaultEntrance) then
		releaseTrial()
		return false
	end
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have five minutes to defeat the Vaultkeeper in the sealed vault.")
	return true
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
				owner:sendCancelMessage("The Vaultkeeper trial has expired.")
			end
		end
	end
	return true
end
timeout:interval(1000)
timeout:register()

local defeated = CreatureEvent("IksupanVaultkeeperDefeated")
function defeated.onDeath(creature, _, _, mostDamage)
	local privateTrial = trial and creature:getId() == trial.keeperId and trial
	local position = creature:getPosition()
	if privateTrial then
		trial = nil
		quest.vaultTrial = nil
		if os.time() >= privateTrial.deadline or position.z ~= vaultCenter.z or vaultCenter:getDistance(position) > 5 then
			return true
		end
	elseif creature:getSpawnPosition() ~= publicSpawn or position.z ~= publicSpawn.z or publicSpawn:getDistance(position) > 12 then
		return true
	end
	local player = mostDamage and mostDamage:getPlayer()
	if not player and mostDamage then
		local master = mostDamage:getMaster()
		player = master and master:getPlayer()
	end
	if player and player:getPosition().z == position.z and player:getPosition():getDistance(position) <= 12 and (not privateTrial or privateTrial.playerGuid == player:getGuid()) then
		local progress = quest.progress(player)
		if progress:get("part-two-started") and not progress:get("seal-east") then
			progress:set("seal-east", true)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You claimed the east seal. The sealed vault is open to you.")
		end
	end
	return true
end
defeated:register()

local fixtures = GlobalEvent("IksupanVaultFixtures")
function fixtures.onStartup()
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
		local active = (math.floor(os.time() / 600) + player:getGuid()) % #caches + 1
		if progress:get("seal-south") then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have already claimed the south seal.")
		elseif active == index then
			progress:set("seal-south", true)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You find the south seal inside the shifting cache.")
		else
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The shifting cache is empty. Check the other caches or try again later.")
		end
		return true
	end)
end
