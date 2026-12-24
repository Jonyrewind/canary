local bosses = {
	["deathstrike"] = { status = 2, access = Storage.Quest.U9_60.BigfootsBurden.Warzone1Access, storage = Storage.Quest.U9_60.BigfootsBurden.Warzone1Reward },
	["gnomevil"] = { status = 3, access = Storage.Quest.U9_60.BigfootsBurden.Warzone2Access, storage = Storage.Quest.U9_60.BigfootsBurden.Warzone2Reward },
	["abyssador"] = { status = 4, access = Storage.Quest.U9_60.BigfootsBurden.Warzone3Access, storage = Storage.Quest.U9_60.BigfootsBurden.Warzone3Reward },
}

-- This will set the status of warzone (killing 1, 2 and 3 wz bosses in order you can open the chest and get "some golden fruits") and the reward chest storages
local bossesWarzone = CreatureEvent("BossesWarzoneDeath")
function bossesWarzone.onDeath(creature)
	local name = creature:getName():lower()
	local bossConfig = bosses[name]
	if not bossConfig then
		return true
	end

	onDeathForDamagingPlayers(creature, function(creature, player)
		if player:getStorageValue(bossConfig.access) < 1 then
			player:setStorageValue(bossConfig.access, 1)
		end
		local status = player:getStorageValue(Storage.Quest.U9_60.BigfootsBurden.WarzoneStatus)
		-- Keep out-of-order kills separate from the ordered golden fruits reward.
		if status + 1 < bossConfig.status then
			player:kv():scoped("bigfoot-warzone-kills"):set(name, true)
		end
		if status + 1 == bossConfig.status then
			player:setStorageValue(Storage.Quest.U9_60.BigfootsBurden.WarzoneStatus, bossConfig.status)
			if bossConfig.status == 4 then
				player:setStorageValue(Storage.Quest.U9_60.BigfootsBurden.DoorGoldenFruits, 1)
			end
		end
		player:setStorageValue(bossConfig.storage, 1)
		player:setStorageValue(Storage.Quest.U9_60.BigfootsBurden.BossKills, player:getStorageValue(Storage.Quest.U9_60.BigfootsBurden.BossKills) + 1)
	end)
	return true
end

bossesWarzone:register()
