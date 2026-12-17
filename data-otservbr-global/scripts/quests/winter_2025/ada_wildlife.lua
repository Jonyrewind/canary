-- Night raids span multiple Tibian nights. Only creatures owned by this event expire.
local harpies = {
	Position(33865, 32156, 6),
	Position(33849, 32158, 6),
	Position(33869, 32128, 6),
	Position(33879, 32132, 6),
	Position(33874, 32109, 6),
	Position(33870, 32158, 5),
	Position(33884, 32181, 5),
	Position(33861, 32131, 5),
	Position(33884, 32137, 5),
	Position(33873, 32110, 5),
	Position(33869, 32127, 4),
	Position(33880, 32111, 4),
	Position(33854, 32166, 3),
	Position(33862, 32129, 3),
	Position(33874, 32108, 3),
	Position(33854, 32166, 2),
	Position(33861, 32128, 2),
	Position(33873, 32110, 2),
}
local clearings = { Position(33811, 32195, 6), Position(33831, 32216, 6), Position(33810, 32232, 6), Position(33837, 32231, 6) }

if WinterWildlifeReset then
	WinterWildlifeReset()
end

local population = {}
local function expire(slot)
	local entry = population[slot]
	if not entry then
		return
	end
	population[slot] = nil
	local values = monsterStorage[entry.id]
	if values and values["ada-wildlife"] == entry then
		values["ada-wildlife"] = nil
		if not next(values) then
			monsterStorage[entry.id] = nil
		end
		local monster = Monster(entry.id)
		if monster and monster:getName() == entry.name and monster:getHealth() > 0 and table.contains(monster:getEvents(CREATURE_EVENT_DEATH), "AdaWildlifeDeath") then
			monster:remove()
		end
	end
end

function WinterWildlifeReset()
	for slot in pairs(population) do
		expire(slot)
	end
end

local death = CreatureEvent("AdaWildlifeDeath")
function death.onDeath(monster)
	local entry = monster:getStorageValue("ada-wildlife")
	if type(entry) == "table" and population[entry.slot] == entry and entry.id == monster:getId() then
		expire(entry.slot)
	end
	return true
end
death:register()

local function place(slot, name, pos, deadline)
	local tile = Tile(pos)
	if not tile or tile:hasFlag(TILESTATE_PROTECTIONZONE) or tile:getTopCreature() then
		return false
	end
	local monster = Game.createMonster(name, pos, false, false)
	if not monster then
		return false
	end
	if not monster:registerEvent("AdaWildlifeDeath") then
		monster:remove()
		return false
	end
	local entry = { id = monster:getId(), name = name, deadline = deadline, slot = slot }
	monster:setStorageValue("ada-wildlife", entry)
	population[slot] = entry
	return true
end

local generation = WinterWildlifeReset
local nextStag, nextRaid, raidEnd, nextWave = 0, 0, 0, 0
local event = GlobalEvent("AdaWildlife")
function event.onThink()
	if generation ~= WinterWildlifeReset then
		return true
	end
	local now = os.time()
	local night = getTibiaTimerDayOrNight() == "night"
	for slot, entry in pairs(population) do
		if now >= entry.deadline or (slot ~= 0 and not night) or not Monster(entry.id) then
			expire(slot)
		end
	end
	if not population[0] and now >= nextStag then
		if math.random(4) ~= 1 or place(0, "Imperial", clearings[math.random(#clearings)], now + 600) then
			nextStag = now + 1800
		end
	end
	if night and now >= nextRaid then
		if math.random(4) == 1 then
			raidEnd = now + 3 * 3600
			nextRaid = raidEnd + 3600
		else
			nextRaid = now + 3600
		end
	end
	if night and now < raidEnd and now >= nextWave then
		local spawned = false
		for slot, pos in ipairs(harpies) do
			if not population[slot] and place(slot, "Night Harpy", pos, raidEnd) then
				spawned = true
			end
		end
		if spawned then
			nextWave = now + 300
		end
	end
	return true
end
event:interval(60000)
event:register()

-- The kitchen is the yellow tiled room, not every Skirmisher spawn.
local kitchen = EventCallback("AdaKitchenLoot")
function kitchen.monsterOnDropLoot(monster, corpse)
	if not monster or not corpse or monster:getName() ~= "Raubritter Skirmisher" then
		return
	end
	local pos = monster:getPosition()
	if pos.z ~= 3 or pos.x < 33858 or pos.x > 33867 or pos.y < 32107 or pos.y > 32114 or not WinterQuests.at(pos, 423) then
		return
	end
	local player = Player(corpse:getCorpseOwner())
	if player and player:canReceiveLoot() and configManager.getNumber(configKeys.RATE_LOOT) > 0 and getLootRandom() < 270 then
		corpse:addItem(52638, 1)
	end
end
kitchen:register()
