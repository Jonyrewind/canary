local raidCheck = GlobalEvent("raids.check.onThink")
local cutoffSeconds = ParseDuration("1h") / ParseDuration("1s")

function raidCheck.onThink(interval, lastExecution)
	local now = os.time()
	local nextServerSave = GetNextOccurrence(configManager.getString(configKeys.GLOBAL_SERVER_SAVE_TIME), now)
	if nextServerSave - now <= cutoffSeconds then
		return true
	end

	for _, raid in pairs(Raid.registry) do
		raid:tryStart()
	end
	return true
end

raidCheck:interval(ParseDuration(Raid.checkInterval))
raidCheck:register()

local registerAdminJob = dofile(CORE_DIRECTORY .. "/libs/systems/server_manager_job.lua")
registerAdminJob("ServerManagerStartRaid", "manual_raid_start", function(name)
	local raid = Raid.registry[name]
	if raid then
		if raid.currentStage ~= Encounter.unstarted then
			return "raid-active"
		end
		if not raid:getStage(1) then
			return "raid-missing"
		end
		return raid:tryStart(true) and "done" or "failed"
	end

	local result = Game.startRaid(name)
	if result == RETURNVALUE_NOERROR then
		return "done"
	end
	if result == RETURNVALUE_ANOTHERRAIDISALREADYEXECUTING then
		return "raid-busy"
	end
	if result == RETURNVALUE_NOSUCHRAIDEXISTS then
		return "raid-missing"
	end
	return "failed"
end)
