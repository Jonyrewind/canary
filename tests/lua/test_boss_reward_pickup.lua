local events, warnings, delivered = {}, {}, {}
local types = {
	[3035] = { pickupable = true, stackable = true },
	[3103] = { pickupable = true },
	[3081] = { pickupable = true, charges = 5 },
	[51302] = { pickupable = false },
}

function ItemType(id)
	local def = types[id] or {}
	return {
		getId = function()
			return types[id] and id or 0
		end,
		isPickupable = function()
			return def.pickupable
		end,
		isStackable = function()
			return def.stackable
		end,
		getCharges = function()
			return def.charges or 0
		end,
	}
end

logger = {
	warn = function(_, id, source)
		warnings[id] = source
	end,
	debug = function() end,
}

local rewardId, bossId = 123, 456
ITEM_ATTRIBUTE_DATE = 1
INDEX_WHEREEVER = -1
FLAG_NOLIMIT = 1
MESSAGE_LOOT = 2

Container = {}
dofile("data/libs/functions/container.lua")
local reward = setmetatable({}, { __index = Container })
function reward:addItem(id, count, index, flags)
	assert(types[id].pickupable)
	assert(index == INDEX_WHEREEVER and flags == FLAG_NOLIMIT)
	delivered[id] = (delivered[id] or 0) + count
	return true
end
function reward:getContentDescription()
	return "loot"
end

local player = {}
function player:getReward(id, create)
	assert(id == rewardId and create)
	return reward
end
function player:getStamina()
	return 840
end
function player:getSlotBossId()
	return 0
end
function player:getClient()
	return { version = 1525 }
end
local received
function player:sendTextMessage(kind, text)
	assert(kind == MESSAGE_LOOT)
	received = text
end

function Player(id)
	assert(id == 1)
	return player
end
function CreatureEvent(name)
	local event = { register = function() end }
	events[name] = event
	return event
end
function ResetAndSetTargetList() end
function table.contains(list, value)
	for _, entry in ipairs(list) do
		if entry == value then
			return true
		end
	end
	return false
end

Game = {
	getBoostedBoss = function()
		return "Other Boss"
	end,
}
GlobalBosses = { [bossId] = { [1] = { playerId = 1, damageOut = 100 } } }
local creature = {
	isPlayer = function()
		return false
	end,
	getMaster = function()
		return nil
	end,
	getType = function()
		return {
			isRewardBoss = function()
				return true
			end,
			raceId = function()
				return 7
			end,
			getBossReward = function()
				return {
					[3035] = { count = 12 },
					[3103] = { count = 2 },
					[3081] = { count = 1 },
					[51302] = { count = 3 },
					[99999] = { count = 1 },
				}
			end,
		}
	end,
	getId = function()
		return bossId
	end,
	getName = function()
		return "Test Boss"
	end,
	getDamageMap = function()
		return {}
	end,
	generateGemAtelierLoot = function()
		return {}
	end,
}
local corpse = {
	isContainer = function()
		return true
	end,
	registerReward = function() end,
	getAttribute = function(_, attr)
		assert(attr == ITEM_ATTRIBUTE_DATE)
		return rewardId
	end,
}

dofile("data/scripts/systems/reward_chest.lua")
assert(events.BossDeath.onDeath(creature, corpse))
assert(warnings[51302] == "Test Boss" and warnings[99999] == "Test Boss")
assert(delivered[3035] == 12 and delivered[3103] == 2 and delivered[3081] == 5)
assert(not delivered[51302] and not delivered[99999])
assert(received and received:find("Test Boss", 1, true))
assert(GlobalBosses[bossId] == nil)

-- The stored-reward writer calls the same helper without a boss name.
reward:addRewardBossItems({ [51302] = { count = 1 }, [3035] = { count = 4 } })
assert(warnings[51302] == "a stored boss reward" and delivered[3035] == 16)
print("Boss reward pickup validation passed")
