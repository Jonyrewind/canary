local root = "data-otservbr-global/"
local function noop() end
local positions = {}
function Position(x, y, z)
	local pos = type(x) == "table" and x or { x = x, y = y, z = z }
	local key = table.concat({ pos.x, pos.y, pos.z }, ":")
	positions[key] = positions[key] or { x = pos.x, y = pos.y, z = pos.z, sendMagicEffect = noop }
	return positions[key]
end
configManager = {
	getNumber = function()
		return 1
	end,
}
configKeys = {}
dofile(root .. "lib/core/storages.lua")
dofile(root .. "lib/quests/bigfoot_burden.lua")
local burden = Storage.Quest.U9_60.BigfootsBurden
local depths = Storage.Quest.U11_50.DangerousDepths
local player = {
	storage = {},
	items = {},
	kills = {},
	getId = function()
		return 1
	end,
	sendTextMessage = noop,
}
function player:getPlayer()
	return self
end
function player:getStorageValue(key)
	return self.storage[key] or -1
end
function player:setStorageValue(key, value)
	self.storage[key] = value
end
function player:removeItem(id, count)
	if (self.items[id] or 0) < count then
		return false
	end
	self.items[id] = self.items[id] - count
	return true
end
function player:getPosition()
	return self.pos
end
function player:teleportTo(pos)
	self.pos = pos
end
function player:kv()
	return self
end
function player:scoped(scope)
	assert(scope == "bigfoot-warzone-kills")
	return self
end
function player:set(key, value)
	self.kills[key] = value
end
function player:get(key)
	return self.kills[key]
end
local moves, death = {}, nil
function MoveEvent()
	return {
		position = function(self, pos)
			assert(not moves[Position(pos)])
			moves[Position(pos)] = self
		end,
		register = noop,
	}
end
function CreatureEvent(name)
	assert(name == "BossesWarzoneDeath")
	return {
		register = function(self)
			death = self.onDeath
		end,
	}
end
function onDeathForDamagingPlayers(boss, callback)
	callback(boss, player)
end
local function kill(name)
	assert(death({
		getName = function()
			return name
		end,
	}))
end
local function enter(pos)
	local from = Position(1, 1, 1)
	player.pos = pos
	assert(moves[pos].onStepIn(player, nil, pos, from))
	return player.pos.z ~= from.z
end
dofile(root .. "scripts/quests/bigfoot_burden/creaturescripts_bosses_warzone.lua")
dofile(root .. "scripts/quests/bigfoot_burden/movements_warzone_teleport.lua")
dofile(root .. "scripts/quests/dangerous_depth/movements_energy_entrance.lua")

local say, topic
Game = {
	createNpcType = function()
		return { register = noop }
	end,
}
Player = function(p)
	return p
end
KeywordHandler = { new = noop }
FocusModule = { new = noop }
CALLBACK_MESSAGE_DEFAULT = 1
NpcHandler = {
	new = function()
		return {
			checkInteraction = function()
				return true
			end,
			say = noop,
			addModule = noop,
			setMessage = noop,
			setTopic = function(_, _, value)
				topic = value
			end,
			getTopic = function()
				return topic
			end,
			setCallback = function(_, key, callback)
				if key == CALLBACK_MESSAGE_DEFAULT then
					say = function(message)
						callback({}, player, 1, message)
					end
				end
			end,
		}
	end,
}
MsgContains = function(message, keyword)
	return message == keyword
end
dofile(root .. "npc/gnomission.lua")
local function trade(word)
	say("job")
	say("heroes")
	say(word)
end
local function checkPoints(required)
	assert(warzoneConfig.requiredPoints(player) == required)
	for _, route in ipairs({
		{ Position(33829, 32187, 14), depths.Gnomes.Points },
		{ Position(33784, 32205, 14), depths.Dwarves.Points },
		{ Position(33831, 32138, 14), depths.Scouts.Points },
	}) do
		player.storage[route[2]] = required - 1
		assert(not enter(route[1]))
		player.storage[route[2]] = required
		assert(enter(route[1]))
		player.storage[route[2]] = 0
	end
end
player.storage[burden.Rank] = 1440
player.storage[burden.WarzoneStatus] = 1
local zones = {
	{ "Deathstrike", "snippet", 16136, burden.Warzone1Access, Position(33013, 31880, 9) },
	{ "Gnomevil", "hat", 16205, burden.Warzone2Access, Position(33019, 31886, 9) },
	{ "Abyssador", "lash", 16206, burden.Warzone3Access, Position(33022, 31902, 9) },
}
for _, zone in ipairs(zones) do
	player.storage[zone[4]] = 2
end
checkPoints(15)
for i, zone in ipairs(zones) do
	player.storage[zone[4]] = nil
	kill(zone[1])
	kill(zone[1])
	checkPoints(i == 3 and 10 or 15)
	trade(zone[2])
	assert(player.storage[zone[4]] == 1)
	player.items[16242] = 0
	assert(not enter(zone[5]))
	player.items[16242] = 1
	assert(enter(zone[5]) and player.items[16242] == 0)
	player.items[zone[3]] = 2
	trade(zone[2])
	trade(zone[2])
	kill(zone[1])
	assert(player.items[zone[3]] == 1 and player.storage[zone[4]] == 2)
	assert(enter(zone[5]))
end
player.storage[burden.WarzoneStatus] = 5
checkPoints(10)
player.storage[burden.WarzoneStatus] = 1
kill("Abyssador")
kill("Gnomevil")
checkPoints(15)
kill("Deathstrike")
checkPoints(10)
assert(player.storage[burden.WarzoneStatus] == 2)
print("Warzone access, boss kills and Gnomission trades passed")
