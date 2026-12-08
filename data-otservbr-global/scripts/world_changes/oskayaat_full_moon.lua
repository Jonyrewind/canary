local bosses = {
	{ name = "Tamru the Black", position = Position(33046, 32929, 7) },
	{ name = "Ayana the Crimson Curse", position = Position(33095, 32953, 7) },
}
local merchantPosition = Position(33035, 32947, 4)

-- Keep spawn IDs and respawn times when the global events are reloaded.
OskayaatFullMoonState = OskayaatFullMoonState or { bosses = {} }
local state = OskayaatFullMoonState

local function isFullMoon(now)
	local date = os.date("*t", now)
	local hour, minute, second = configManager.getString(configKeys.GLOBAL_SERVER_SAVE_TIME):match("^(%d+):(%d+):?(%d*)$")
	local saveTime = (tonumber(hour) or 6) * 3600 + (tonumber(minute) or 0) * 60 + (tonumber(second) or 0)
	local timeOfDay = date.hour * 3600 + date.min * 60 + date.sec
	return (date.day == 12 and timeOfDay >= saveTime) or date.day == 13 or date.day == 14 or (date.day == 15 and timeOfDay < saveTime)
end

local function updateMerchant(fullMoon)
	local merchant = state.merchantId and Npc(state.merchantId)
	if merchant and (merchant:getName() ~= "Tamru" or merchant:getPosition() ~= merchantPosition) then
		merchant = nil
	end

	if fullMoon then
		if merchant then
			merchant:remove()
		end
		state.merchantId = nil
	elseif not merchant and Tile(merchantPosition) then
		merchant = Game.createNpc("Tamru", merchantPosition)
		if merchant then
			merchant:setMasterPos(merchantPosition)
			state.merchantId = merchant:getId()
		end
	end
end

local function updateBoss(entry, now, fullMoon)
	local spawn = state.bosses[entry.name]
	if not spawn then
		spawn = {}
		state.bosses[entry.name] = spawn
	end

	local boss = spawn.id and Monster(spawn.id)
	if boss and boss:getName() ~= entry.name then
		boss = nil
	end

	if not fullMoon then
		if boss then
			boss:remove()
		end
		spawn.id = nil
		spawn.respawnAt = nil
		return
	end

	if boss then
		return
	end
	if spawn.id then
		spawn.id = nil
		spawn.respawnAt = now + math.random(30, 60) * 60
	end
	if now < (spawn.respawnAt or 0) or not Tile(entry.position) then
		return
	end

	boss = Game.createMonster(entry.name, entry.position)
	if boss then
		spawn.id = boss:getId()
		spawn.respawnAt = nil
	end
end

local function updateFullMoon()
	local now = os.time()
	local fullMoon = isFullMoon(now)
	updateMerchant(fullMoon)
	for _, entry in ipairs(bosses) do
		updateBoss(entry, now, fullMoon)
	end
	return true
end

local startup = GlobalEvent("OskayaatFullMoonStartup")
startup.onStartup = updateFullMoon
startup:register()

local fullMoon = GlobalEvent("OskayaatFullMoon")
fullMoon.onThink = updateFullMoon
fullMoon:interval(60000)
fullMoon:register()
