local actions, movements, tiles = {}, {}, {}

local function newEvent(registry, callbackName)
	local event, source = {}, nil
	function event:position(position, itemId)
		assert(itemId == nil, "Registering a teleport must use existing map items")
		source = position
	end
	function event:register()
		assert(source and self[callbackName] and not registry[source])
		registry[source] = self[callbackName]
	end
	return event
end

function Action()
	return newEvent(actions, "onUse")
end

function MoveEvent()
	return newEvent(movements, "onStepIn")
end

function Tile(position)
	return tiles[position]
end

Teleport = {}
CONST_ME_TELEPORT = 1
dofile("data/libs/functions/teleport.lua")

local start = { x = 100, y = 100, z = 7 }
local stepPosition = { x = 101, y = 100, z = 7 }
local usePosition = { x = 102, y = 100, z = 7 }
local destination = { x = 105, y = 100, z = 7 }
local effects = 0
function destination:sendMagicEffect(effect)
	assert(effect == CONST_ME_TELEPORT)
	effects = effects + 1
end

local player = { position = start }
function player:getPlayer()
	return self
end
function player:getPosition()
	return self.position
end
function player:teleportTo(position)
	if self.blocked then
		return false
	end
	self.position = position
	return true
end

local movement = SimpleTeleport(stepPosition, destination, function(candidate, item, position, fromPosition)
	assert(candidate == player and item == nil and position == stepPosition and fromPosition == start)
	return true
end, true)
local stepIn = movements[stepPosition]
assert(stepIn == movement.onStepIn and not actions[stepPosition])
assert(stepIn({ getPlayer = function() end }, nil, stepPosition, start) == false)
assert(stepIn(player, nil, stepPosition, start) and player.position == destination and effects == 0)
player.position = start

local useItemId = 33017
local decoration = {}
local portalItem
local portalTile = {}
function portalTile:getItemById(id)
	assert(id == useItemId)
	return portalItem
end

local allowed, conditionCalls = false, 0
local action = SimpleTeleport(usePosition, destination, function(candidate, item, fromPosition, target, toPosition, isHotkey)
	assert(candidate == player and item == decoration and fromPosition == usePosition)
	assert(target == nil and toPosition == usePosition and isHotkey == false)
	conditionCalls = conditionCalls + 1
	return allowed
end, false, useItemId)
local use = actions[usePosition]
assert(use == action.onUse and not movements[usePosition])

assert(use(player, decoration, usePosition, nil, usePosition, false) == false)
tiles[usePosition] = portalTile
assert(use(player, decoration, usePosition, nil, usePosition, false) == false)
assert(conditionCalls == 0 and player.position == start and effects == 0)

portalItem = {}
assert(use(player, decoration, usePosition, nil, usePosition, false) == false)
assert(conditionCalls == 1 and player.position == start and effects == 0)

allowed = true
player.blocked = true
assert(use(player, decoration, usePosition, nil, usePosition, false) == false)
assert(player.position == start and effects == 0)

player.blocked = false
assert(use(player, decoration, usePosition, nil, usePosition, false))
assert(player.position == destination and effects == 1)

print("SimpleTeleport step-in and use tests passed")
