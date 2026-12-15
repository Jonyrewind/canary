local quest = FeasterOfSouls
local event = CreatureEvent("FeasterOfSoulsBossDeath")
function event.onDeath(creature)
	local run = quest.run(creature:getName(), creature)
	if not run or run.boss ~= creature:getId() or run.completed then
		return true
	end
	run.completed = true
	run:eachPlayer(function(player)
		if run.victory then
			run.victory(player)
		else
			player:setStorageValue(quest.bosses[run.name], 1)
		end
	end)
	local lever = BossLever[run.name:lower()]
	run:finish()
	lever:scheduleExit(lever.timeAfterKill)
	return true
end
event:register()
