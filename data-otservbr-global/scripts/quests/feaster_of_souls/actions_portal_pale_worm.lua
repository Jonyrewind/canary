local quest = FeasterOfSouls
local pass = quest.storage.PaleWormEntrance
local outside = Position(33570, 31445, 10)
local lobby = Position(33769, 31505, 13)
local maze = Zone("feaster.labyrinth")
maze:addArea(Position(33774, 31495, 13), Position(33822, 31514, 13))

local function eject(player)
	player:setStorageValue(pass, -1)
	player:teleportTo(lobby, true)
	player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
end

-- The map's forcefield also has a native destination. Always route explicitly.
quest.onStep({ Position(33570, 31444, 10) }, function(creature)
	if creature:isPlayer() then
		if quest.finalAccess(creature) then
			eject(creature)
			creature:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Each vortex takes two death tolls. Avoid webs, flickering barriers and the Empties.")
		else
			creature:teleportTo(outside, true)
		end
	end
	return true
end)

quest.onStep({ Position(33766, 31505, 13), Position(33783, 31504, 14) }, function(creature)
	if creature:isPlayer() then
		creature:setStorageValue(pass, -1)
		creature:teleportTo(outside, true)
	end
	return true
end)

quest.onStep({ Position(33772, 31502, 13), Position(33772, 31507, 13) }, function(player, item, position)
	if not player:isPlayer() then
		return true
	end
	local north = position.y == 31502
	if not quest.finalAccess(player) or not Tile(position):getItemById(north and 23726 or 23728) then
		eject(player)
	elseif not player:removeItem(32703, 2) then
		eject(player)
		player:sendCancelMessage("You need two death tolls.")
	else
		player:setStorageValue(pass, 2)
		if not player:teleportTo(Position(33775, north and 31500 or 31509, 13), true) then
			player:addItem(32703, 2)
			eject(player)
		end
	end
	return true
end)

quest.onStep({ Position(33822, 31506, 13) }, function(player)
	if player:isPlayer() then
		if player:getStorageValue(pass) == 2 and quest.finalAccess(player) then
			player:setStorageValue(pass, 1)
			player:teleportTo(Position(33781, 31504, 14), true)
		else
			eject(player)
		end
	end
	return true
end)

local webs = {
	Position(33784, 31502, 13),
	Position(33791, 31505, 13),
	Position(33803, 31509, 13),
	Position(33815, 31510, 13),
	Position(33811, 31498, 13),
	Position(33817, 31513, 13),
}
local barriers = {
	Position(33780, 31509, 13),
	Position(33788, 31498, 13),
	Position(33792, 31505, 13),
	Position(33803, 31508, 13),
	Position(33813, 31498, 13),
	Position(33816, 31510, 13),
}

local function obstacle(player, item, position)
	if player:isPlayer() and (Tile(position):getItemById(2699) or Tile(position):getItemById(9630)) then
		eject(player)
	end
	return true
end
quest.onStep(webs, obstacle)
quest.onStep(barriers, obstacle)

local function display(positions, id, visible)
	for _, pos in ipairs(positions) do
		local tile = Tile(pos)
		local current = tile and tile:getItemById(id)
		if visible and tile and not current then
			Game.createItem(id, 1, pos)
		elseif not visible and current then
			current:remove()
		end
	end
end

local guardians = {
	{ "Empty", Position(33785, 31502, 13) },
	{ "Empty", Position(33802, 31509, 13) },
	{ "Empty", Position(33815, 31508, 13) },
	{ "Innocent Soul", Position(33787, 31498, 13) },
	{ "Innocent Soul", Position(33817, 31512, 13) },
}
local active = false
local function removeGuardians()
	for _, monster in ipairs(maze:getMonsters()) do
		local kind = monster:getName()
		if not monster:getMaster() and (kind == "Empty" or kind == "Innocent Soul") then
			monster:remove()
		end
	end
end
local lastPulse = 0
local monitor = GlobalEvent("FeasterLabyrinth")
function monitor.onThink()
	if maze:countPlayers() == 0 then
		if active then
			removeGuardians()
			display(barriers, 9630, false)
			active = false
		end
		return true
	end
	if not active then
		active = true
		removeGuardians()
		display(webs, 2699, true)
		for _, entry in ipairs(guardians) do
			if not Game.createMonster(entry[1], entry[2], true, true) then
				logger.warn("[Feaster] Failed to place {} in the labyrinth.", entry[1])
			end
		end
	end
	local now = os.time()
	display(barriers, 9630, now % 8 < 4)
	if now - lastPulse >= 3 then
		lastPulse = now
		for _, monster in ipairs(maze:getMonsters()) do
			if monster:getName() == "Empty" then
				local pos = monster:getPosition()
				local distracted = false
				for _, near in ipairs(Game.getSpectators(pos, false, false, 3, 3, 3, 3)) do
					if near:isMonster() and (near:getName() == "Innocent Soul" or near:getMaster()) then
						distracted = true
						break
					end
				end
				if not distracted then
					pos:sendMagicEffect(CONST_ME_MORTAREA)
					for _, player in ipairs(Game.getSpectators(pos, false, true, 1, 1, 1, 1)) do
						eject(player)
					end
				end
			end
		end
	end
	return true
end
monitor:interval(1000)
monitor:register()
