local beaconCrack = Position(33014, 32983, 7)
local foxmouseLair = Position(33014, 32977, 8)
local lairExit = Position(33014, 32978, 8)
local beaconLanding = Position(33013, 32983, 7)
local crackId = 43902

local function enterLair(player)
	local tile = Tile(beaconCrack)
	return tile and tile:getItemById(crackId) ~= nil and player:teleportTo(foxmouseLair) or false
end

local crackUse = Action()

function crackUse.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	return enterLair(player)
end

crackUse:position(beaconCrack)
crackUse:register()

local crackStep = MoveEvent()

function crackStep.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	return not player or enterLair(player)
end

crackStep:position(beaconCrack)
crackStep:register()

local leaveLair = MoveEvent()

function leaveLair.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	return not player or player:teleportTo(beaconLanding)
end

leaveLair:position(lairExit)
leaveLair:register()
