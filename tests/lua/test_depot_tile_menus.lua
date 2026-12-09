local registered = { stepin = {}, stepout = {} }

function MoveEvent()
	local event = { ids = {} }
	function event:id(...)
		for _, id in ipairs({ ... }) do
			table.insert(self.ids, id)
		end
	end
	function event:type(name)
		self.eventType = name
	end
	function event:register()
		local callbacks = registered[self.eventType]
		for _, id in ipairs(self.ids) do
			assert(not callbacks[id], "duplicate " .. self.eventType .. " for item " .. id)
			callbacks[id] = self.onStepIn or self.onStepOut
		end
	end
	return event
end

DIRECTIONS_TABLE = { 1, 2, 3 }
ITEM_TYPE_DEPOT = 1
TILESTATE_PROTECTIONZONE = 1
MESSAGE_STATUS = 1
configKeys = { DEPOT_BOXES = 1 }
configManager = {
	getNumber = function()
		return 1
	end,
}

local position = { protectionZone = true, hasDepot = true }
local depotTile = {
	getItemByType = function(_, itemType)
		assert(itemType == ITEM_TYPE_DEPOT)
		return position.hasDepot and {} or nil
	end,
}

function Tile(pos)
	return {
		hasFlag = function(_, flag)
			assert(flag == TILESTATE_PROTECTIONZONE)
			return pos.protectionZone
		end,
	}
end

local player = { notices = 0, menusAvailable = false }
function player:getPlayer()
	return self
end
function player:getPosition()
	return {
		getNextPosition = function(pos, direction)
			pos.direction = direction
		end,
		getTile = function(pos)
			return pos.direction ~= 1 and depotTile or nil
		end,
	}
end
function player:getDepotChest()
	return {
		getItemHoldingCount = function()
			return 1
		end,
	}
end
function player:getStashCount()
	return 0
end
function player:sendTextMessage(kind)
	assert(kind == MESSAGE_STATUS)
	self.notices = self.notices + 1
end
function player:setSpecialContainersAvailable(stash, market, search)
	assert(stash == market and stash == search)
	self.menusAvailable = stash
end
function player:isInGhostMode()
	return self.ghostMode
end

local function step(eventType, id)
	local callback = assert(registered[eventType][id], "missing " .. eventType .. " for item " .. id)
	local item = { itemid = id, actionid = 0 }
	function item:transform(newId)
		assert(newId ~= self.itemid)
		self.itemid = newId
	end
	assert(callback(player, item, position))
	return item.itemid
end

dofile("data/scripts/movements/special_tiles.lua")

local tileForms = { [419] = 420, [431] = 430, [452] = 453, [563] = 564, [549] = 562, [10145] = 10146 }
for idleId, pressedId in pairs(tileForms) do
	for _, entryId in ipairs({ pressedId, idleId }) do
		player.notices = 0
		assert(step("stepin", entryId) == pressedId)
		assert(player.menusAvailable and player.notices == 1)
		assert(step("stepout", entryId) == idleId)
		assert(not player.menusAvailable)
	end
end

player.ghostMode = true
step("stepin", 420)
assert(player.menusAvailable)
assert(step("stepout", 420) == 420)
assert(not player.menusAvailable)

position.hasDepot = false
step("stepin", 420)
assert(not player.menusAvailable)

position.hasDepot = true
position.protectionZone = false
step("stepin", 420)
assert(not player.menusAvailable)

print("Depot tile menu tests passed")
