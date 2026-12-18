local raidSchedule = {
	Tuesday = {
		["16:00"] = { id = "tiquanda.midnight-panther" },
	},
	Wednesday = {
		["12:00"] = { id = "farmine.draptor" },
	},
	Thursday = {
		["19:00"] = { id = "liberty-bay.undead-cavebear" },
	},
	Friday = {
		["06:00"] = { id = "titanica" },
	},
	Saturday = {
		["20:00"] = { id = "farmine.draptor" },
	},
	Sunday = {
		["15:00"] = { id = "tiquanda.midnight-panther" },
		["13:00"] = { legacyName = "Orc Backpack" },
	},
	["23"] = {
		["06:00"] = { id = "book-world.sir-leopold" },
	},
	-- The October 31 Halloween Hare slot requires a raid definition with a spawn location.
}

local calendar = kv.scoped("raids"):scoped("calendar")
local retryMinutes = 15
local spawnRaidsEvent = GlobalEvent("SpawnRaidsEvent")

local function startScheduledRaid(entry)
	if entry.legacyName then
		return Game.startRaid(entry.legacyName) == RETURNVALUE_NOERROR
	end
	local raid = Raid.registry[entry.id]
	return raid and raid:tryStart(true)
end

local function checkSchedule(day, date, currentMinute)
	for time, entry in pairs(raidSchedule[day] or {}) do
		local hour, minute = time:match("^(%d%d):(%d%d)$")
		local elapsed = currentMinute - (tonumber(hour) * 60 + tonumber(minute))
		if elapsed >= 0 and elapsed < retryMinutes then
			local slot = day .. "." .. time
			if calendar:get(slot) ~= date and startScheduledRaid(entry) then
				if not calendar:setPersistent(slot, date) then
					calendar:set(slot, date)
					logger.warn("Could not persist raid calendar slot {} for {}", slot, date)
				end
			end
		end
	end
end

function spawnRaidsEvent.onThink()
	local now = os.time()
	local localTime = os.date("*t", now)
	local date = os.date("%Y%m%d", now)
	local currentMinute = localTime.hour * 60 + localTime.min
	checkSchedule(os.date("%A", now), date, currentMinute)
	checkSchedule(os.date("%d/%m", now), date, currentMinute)
	checkSchedule(os.date("%d", now), date, currentMinute)
	return true
end

spawnRaidsEvent:interval(60000)
spawnRaidsEvent:register()
