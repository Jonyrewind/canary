local function key(position)
	return string.format("%d,%d,%d", position.x, position.y, position.z)
end

local function noop() end

configKeys = { TOGGLE_FREE_QUEST = 1 }
configManager = {
	getBoolean = function(configKey)
		assert(configKey == configKeys.TOGGLE_FREE_QUEST)
		return false
	end,
}

setmetatable(_G, {
	__index = function(_, name)
		if name:match("^[A-Z][A-Z_0-9]+$") then
			return name
		end
	end,
})

Position = { sendMagicEffect = noop }
local positionMeta = {
	__index = Position,
	__eq = function(left, right)
		return key(left) == key(right)
	end,
}
setmetatable(Position, {
	__call = function(_, x, y, z)
		return setmetatable({ x = x, y = y, z = z }, positionMeta)
	end,
})
dofile("data/libs/functions/position.lua")

local stepInPositions, stepInItems, stepOutItems = {}, {}, {}
function MoveEvent()
	local event, positions, itemIds = {}, {}, {}
	local eventType
	function event:type(name)
		eventType = name
	end
	function event:position(position)
		positions[#positions + 1] = key(position)
	end
	function event:id(...)
		for _, id in ipairs({ ... }) do
			itemIds[#itemIds + 1] = id
		end
	end
	function event:register()
		for _, position in ipairs(positions) do
			assert(eventType == "stepin" and not stepInPositions[position])
			stepInPositions[position] = self.onStepIn
		end
		local registry, callback = stepInItems, self.onStepIn
		if eventType == "stepout" then
			registry, callback = stepOutItems, self.onStepOut
		end
		for _, id in ipairs(itemIds) do
			assert(callback and not registry[id])
			registry[id] = callback
		end
	end
	return event
end

function Condition(kind, id, subId)
	local condition = { kind = kind, id = id, subId = subId, setTicks = noop, setParameter = noop, setFormula = noop }
	function condition:setOutfit(outfit)
		self.outfit = outfit
	end
	return condition
end

function table.contains(items, value)
	for _, candidate in ipairs(items) do
		if candidate == value then
			return true
		end
	end
	return false
end

local scheduled = 0
function addEvent()
	scheduled = scheduled + 1
end

swimmingTiles = { 630 }
local think
function CreatureEvent(name)
	assert(name == "UnderwaterEquipment")
	return {
		register = function(self)
			think = self.onThink
		end,
	}
end
KV = {
	scoped = function()
		return {
			scoped = function()
				return {}
			end,
		}
	end,
}
dofile("data-otservbr-global/lib/core/storages.lua")
dofile("data-otservbr-global/lib/quests/seacrest_grounds.lua")
dofile("data/scripts/movements/swimming.lua")
dofile("data/scripts/movements/drowning.lua")
dofile("data-otservbr-global/scripts/movements/oramond/seacrest.lua")

local dryTile = Position(33544, 31858, 7)
local vortex = Position(33545, 31859, 7)
local diveArrival = Position(33542, 31632, 14)
local returnPortal = Position(33399, 31808, 13)
local hubArrival = Position(33551, 31623, 13)
local geyser = Position(33443, 31788, 15)
local aboveGeyser = Position(33443, 31788, 14)
local lowerVortex = Position(33443, 31786, 14)
local belowVortex = Position(33443, 31786, 15)
local outside = Position(100, 100, 14)
local tiles = {
	[key(vortex)] = { 630, 21739 },
	[key(returnPortal)] = { 5409, 21929, 1949 },
	[key(hubArrival)] = { 5408 },
	[key(geyser)] = { 5407, 21741 },
	[key(lowerVortex)] = { 5407, 21740 },
	[key(outside)] = { 21740 },
}

local function item(id)
	return {
		itemid = id,
		getId = function()
			return id
		end,
	}
end

function Tile(position)
	local ids = tiles[key(position)]
	if ids then
		return {
			getGround = function()
				return item(ids[1])
			end,
			getItemById = function(_, id)
				return table.contains(ids, id) and item(id) or nil
			end,
		}
	end
end

local defaultOutfit = { lookType = 128 }
local player = { position = dryTile, outfit = defaultOutfit, conditions = {}, additions = {}, attempts = 0 }
function player:getPlayer()
	return self
end
function player:registerEvent(name)
	assert(name == "UnderwaterEquipment")
	self.diving = true
end
function player:unregisterEvent(name)
	assert(name == "UnderwaterEquipment")
	self.diving = false
end
function player:isPremium()
	return true
end
function player:getStorageValue()
	return SeacrestGrounds.stage.commissioned
end
function player:getPosition()
	return self.position
end
function player:getOutfit()
	return self.outfit
end
function player:getId()
	return 1
end
function player:getSlotItem()
	return self.helmet
end
function player:hasExhaustion()
	return self.foodActive
end
local function conditionKey(kind, id, subId)
	return kind .. ":" .. (id or CONDITIONID_COMBAT) .. ":" .. (subId or 0)
end
function player:getCondition(kind, id, subId)
	return self.conditions[conditionKey(kind, id, subId)]
end
function player:addCondition(condition)
	self.additions[condition.kind] = (self.additions[condition.kind] or 0) + 1
	self.conditions[conditionKey(condition.kind, condition.id, condition.subId)] = condition
	if condition.outfit then
		self.outfit = condition.outfit
	end
end
function player:removeCondition(kind, id, subId)
	local condition = self:getCondition(kind, id, subId)
	if condition then
		self.conditions[conditionKey(kind, id, subId)] = nil
		if condition.outfit then
			self.outfit = defaultOutfit
		end
		return true
	end
end

local function fireItemEvents(registry, position, fromPosition)
	for _, id in ipairs(tiles[key(position)] or {}) do
		if registry[id] then
			assert(registry[id](player, item(id), position, fromPosition))
		end
	end
end

local function move(destination)
	local previous = player.position
	player.position = destination
	fireItemEvents(stepOutItems, previous, destination)
	local onStepIn = stepInPositions[key(destination)]
	if onStepIn then
		assert(onStepIn(player, nil, destination, previous))
	end
	-- Canary continues processing items on the original tile after the position event.
	fireItemEvents(stepInItems, destination, previous)
end

function player:teleportTo(destination, pushMovement)
	assert(pushMovement)
	self.attempts = self.attempts + 1
	if self.blockTeleport then
		return false
	end
	move(destination)
	return true
end

local disguise = Condition(CONDITION_OUTFIT)
disguise:setOutfit({ lookType = 100 })
player:addCondition(disguise)
move(vortex)
assert(player.position == diveArrival)
assert(player:getCondition(CONDITION_OUTFIT) == disguise and player:getOutfit() == disguise.outfit, "the vortex cleared an unrelated outfit")
assert(player.additions[CONDITION_OUTFIT] == 1, "the departed tile applied the swimming outfit")

move(dryTile)
player.blockTeleport = true
move(vortex)
assert(player.position == vortex and player:getCondition(CONDITION_OUTFIT, CONDITIONID_DEFAULT), "a failed teleport must leave swimming active on the source tile")
move(dryTile)
assert(not player:getCondition(CONDITION_OUTFIT, CONDITIONID_DEFAULT) and scheduled == 0)
player.blockTeleport = false

tiles[key(vortex)] = { 630, 19267 }
local attempts = player.attempts
move(vortex)
assert(player.position == vortex and player.attempts == attempts, "the removed vortex must disable the route")
move(dryTile)

move(returnPortal)
assert(player.position == hubArrival)
assert(player.additions[CONDITION_DROWN] == 1, "only the arrival tile should apply drowning")
local function environment(kind)
	return player:getCondition(kind, CONDITIONID_DEFAULT, 5460)
end
assert(environment(CONDITION_DROWN) and player.diving)
move(dryTile)
assert(not environment(CONDITION_DROWN) and not player.diving)

player.helmet = item(5460)
player.foodActive = true
move(hubArrival)
assert(environment(CONDITION_HASTE) and not environment(CONDITION_DROWN))
move(dryTile)
assert(not environment(CONDITION_HASTE))

move(geyser)
assert(player.position == aboveGeyser and not environment(CONDITION_DROWN))
move(lowerVortex)
assert(player.position == belowVortex)
assert(stepInItems[21741](player, item(21741), geyser, belowVortex) and player.position == belowVortex)
move(outside)
assert(player.position == outside)

local legacySwim = Condition(CONDITION_OUTFIT)
legacySwim:setOutfit({ lookType = 267 })
player.position = vortex
player:addCondition(legacySwim)
move(dryTile)
assert(not player:getCondition(CONDITION_OUTFIT) and player:getOutfit() == defaultOutfit)

-- New ocean grounds, gear swaps and food expiry while stationary, and other sources of haste/drowning.
local ocean = Position(33547, 31632, 14)
local nextOcean = Position(33548, 31632, 14)
tiles[key(ocean)] = { 21578 }
tiles[key(nextOcean)] = { 21576 }
tiles[key(outside)] = { 21578 }
player.helmet = nil
move(ocean)
local additions = player.additions[CONDITION_DROWN]
move(nextOcean)
assert(environment(CONDITION_DROWN) and player.additions[CONDITION_DROWN] == additions, "walking restarted the damage timer")
player.helmet = item(13995)
assert(think(player) and not environment(CONDITION_DROWN) and environment(CONDITION_HASTE))
player.foodActive = false
assert(think(player) and not environment(CONDITION_HASTE))
player.helmet, player.foodActive = item(11585), true
assert(think(player) and not environment(CONDITION_HASTE) and not environment(CONDITION_DROWN))
player:addCondition(Condition(CONDITION_HASTE))
player:addCondition(Condition(CONDITION_DROWN))
move(outside)
assert(not player.diving and not environment(CONDITION_DROWN) and not environment(CONDITION_HASTE))
assert(player:getCondition(CONDITION_HASTE) and player:getCondition(CONDITION_DROWN), "leaving water removed a combat condition")

print("Seacrest movement and underwater arrival tests passed")
