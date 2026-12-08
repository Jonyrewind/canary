local function hasFogPortal(player, item, position)
	local tile = Tile(position)
	return tile and tile:getItemById(43960) ~= nil
end

SimpleTeleport(Position(33028, 32953, 8), Position(33042, 32950, 9), hasFogPortal)
SimpleTeleport(Position(33043, 32950, 9), Position(33028, 32952, 8), hasFogPortal)

local templeWall = Position(33038, 32915, 9)
local wallTeleport = Action()
function wallTeleport.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	local tile = Tile(templeWall)
	if not tile or not tile:getItemById(43777) then
		return false
	end
	local destination = player:getPosition().y < templeWall.y and Position(33038, 32916, 9) or Position(33038, 32914, 9)
	return player:teleportTo(destination)
end

wallTeleport:position(templeWall)
wallTeleport:register()

local boatExit = Action()
function boatExit.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	player:teleportTo(Position(33176, 32882, 7))
	return true
end

boatExit:position(Position(33069, 32915, 7))
boatExit:register()

local boatEntry = Action()
function boatEntry.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	player:teleportTo(Position(33069, 32916, 7))
	return true
end

boatEntry:position(Position(33176, 32883, 7))
boatEntry:register()
