local config = {
	["gaffir"] = {
		stor = Storage.Quest.U12_20.GraveDanger.GaffirKilled,
	},
	["custodian"] = {
		stor = Storage.Quest.U12_20.GraveDanger.CustodianKilled,
	},
	["guard captain quaid"] = {
		stor = Storage.Quest.U12_20.GraveDanger.QuaidKilled,
	},
}

local graveDangerDeath = CreatureEvent("grave_danger_death")

function graveDangerDeath.onDeath(creature)
	local boss = config[creature:getName():lower()]
	if boss then
		onDeathForDamagingPlayers(creature, function(_, player)
			if player:getStorageValue(boss.stor) < 1 then
				player:setStorageValue(boss.stor, 1)
			end
		end)
	end
	return true
end
graveDangerDeath:register()
