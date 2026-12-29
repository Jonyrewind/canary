local response
local cooldowns = 0
local client = { version = 1525 }
local player = {
	getClient = function()
		return client
	end,
	getId = function()
		return 1
	end,
	getVocation = function()
		return {
			getId = function()
				return 1
			end,
		}
	end,
	isUIExhausted = function()
		return false
	end,
	updateUIExhausted = function()
		cooldowns = cooldowns + 1
	end,
}

Player = function()
	return player
end
configKeys = { VIP_SYSTEM_ENABLED = 1 }
configManager = {
	getBoolean = function()
		return false
	end,
}
addPlayerEvent = function(callback, _, ...)
	callback(...)
end
package.path = "data/libs/?.lua;" .. package.path
package.loaded["gamestore.helpers"] = {}
package.loaded["gamestore.senders"] = {
	sendShowStoreOffers = function(_, category, offerId)
		response = { category.name, offerId }
	end,
	sendShowStoreOffersOnOldProtocol = function(_, category)
		response = { category.name }
	end,
	sendStoreError = function()
		response = { "no results" }
	end,
}

GameStore = dofile("data/libs/gamestore/constants.lua")
GameStore.getCategoryByName = function(name)
	return { name = name }
end
GameStore.fuzzySearchOffer = function()
	return {}
end
local parser = dofile("data/libs/gamestore/parsers.lua")
parseRequestStoreOffers = parser.parseRequestStoreOffers -- Exported by the Game Store module loader.

local function request(payload, expected, remaining, updates, expectedOfferId)
	local position = 1
	local function readInteger(size)
		assert(position + size - 1 <= #payload, "read past request payload")
		local value = 0
		for offset = 0, size - 1 do
			value = value + payload:byte(position + offset) * 256 ^ offset
		end
		position = position + size
		return value
	end
	local message = {
		getUnreadBytes = function()
			return #payload + 1 - position
		end,
		getByte = function()
			return readInteger(1)
		end,
		getU16 = function()
			return readInteger(2)
		end,
		getU32 = function()
			return readInteger(4)
		end,
		getString = function()
			local length = readInteger(2)
			assert(position + length - 1 <= #payload, "read past request string")
			local value = payload:sub(position, position + length - 1)
			position = position + length
			return value
		end,
		skipBytes = function(_, count)
			position = position + count
		end,
	}
	response, cooldowns = nil, 0
	parser.onRecvbyte(player, message, GameStore.RecivedPackets.C_RequestStoreOffers)
	assert((response and response[1]) == expected)
	assert((response and response[2]) == expectedOfferId)
	assert(message:getUnreadBytes() == remaining)
	assert(cooldowns == updates)
end

local action = GameStore.ActionType
local function payload(actionType, bytes)
	return string.char(actionType) .. bytes
end

request(payload(action.OPEN_PREMIUM_BOOST, "\0"), "Premium Time", 0, 1)
request(payload(action.OPEN_USEFUL_THINGS, "\1\1\1"), "Useful Things", 2, 1, 1)
request(payload(action.OPEN_PREMIUM_BOOST, ""), nil, 0, 0)
request(payload(action.OPEN_OFFER, "\1\0"), nil, 2, 0)
request(payload(action.OPEN_CATEGORY, "\3\0Foo\0\0"), "Foo", 0, 1)
request(payload(action.OPEN_CATEGORY, "\3\0Foo\4\0a"), nil, 1, 0)
request(payload(action.OPEN_SEARCH, "\1\0a"), "no results", 0, 0)
request("", nil, 0, 0)

client.version = 1098
request(payload(action.OPEN_CATEGORY, "\3\0Foo"), "Foo", 0, 1)

print("9 passed, 0 failed")
