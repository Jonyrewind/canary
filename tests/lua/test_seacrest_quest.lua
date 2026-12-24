-- Exercise the registered dialogue, item actions, movement events and Canary quest log together.
local function noop() end
local function posKey(p)
	return ("%d,%d,%d"):format(p.x, p.y, p.z)
end
local tiles, actions, items, steps, stepItems, npcs = {}, {}, {}, {}, {}, {}
local occupied = false
local world = {}
function world:scoped(name)
	assert(name == "seacrest-grounds")
	return self
end
function world:get(key)
	assert(key == "state")
	return { renegades = occupied, kills = 0 }
end
KV = {
	scoped = function(name)
		assert(name == "worldchanges")
		return world
	end,
}
Position = { sendMagicEffect = noop }
DIRECTION_NORTH, DIRECTION_EAST, DIRECTION_SOUTH, DIRECTION_WEST = 0, 1, 2, 3
DIRECTION_SOUTHWEST, DIRECTION_SOUTHEAST, DIRECTION_NORTHWEST, DIRECTION_NORTHEAST = 4, 5, 6, 7
local posMeta = {
	__index = Position,
	__eq = function(a, b)
		return posKey(a) == posKey(b)
	end,
}
setmetatable(Position, {
	__call = function(_, x, y, z)
		return setmetatable({ x = x, y = y, z = z }, posMeta)
	end,
})
dofile("data/libs/functions/position.lua")
function Tile(pos)
	local id = tiles[posKey(pos)]
	return id and {
		getItemById = function(_, search)
			return search == id and {}
		end,
	}
end
local function register(target, key, callback)
	assert(not target[key] and type(callback) == "function", "duplicate or missing callback " .. key)
	target[key] = callback
end
local function registration(isAction)
	local positions, ids = {}, {}
	return {
		type = noop,
		position = function(_, pos)
			table.insert(positions, posKey(pos))
		end,
		id = function(_, id)
			table.insert(ids, id)
		end,
		register = function(self)
			for _, pos in ipairs(positions) do
				register(isAction and actions or steps, pos, isAction and self.onUse or self.onStepIn)
			end
			for _, id in ipairs(ids) do
				register(isAction and items or stepItems, id, isAction and self.onUse or self.onStepIn)
			end
		end,
	}
end
function Action()
	return registration(true)
end
function MoveEvent()
	return registration(false)
end
local handler
Game = {
	createNpcType = function(name)
		return {
			register = function(_, config)
				assert(config.name == name and not npcs[name])
				npcs[name] = handler
			end,
		}
	end,
}
local packingFailure = false
RETURNVALUE_NOERROR = 0
function Game.createItem(id)
	assert(id == 2853)
	return {
		contents = {},
		addItem = function(self, item, count)
			assert(count == 1)
			if packingFailure and item == 16121 then
				return nil
			end
			self.contents[#self.contents + 1] = item
			return {}
		end,
		remove = function(self)
			assert(not self.delivered)
			self.removed = true
		end,
	}
end
CALLBACK_MESSAGE_DEFAULT = 7
local guideKeyword
KeywordHandler = {
	new = function()
		return {
			addKeyword = function(_, words, callback)
				assert(words[1] == "sea serpent")
				guideKeyword = callback
			end,
		}
	end,
}
FocusModule = { new = noop }
NpcHandler = {}
function NpcHandler:new()
	local topics = {}
	handler = {
		addModule = noop,
		setMessage = noop,
		setCallback = function(self, kind, callback)
			assert(kind == CALLBACK_MESSAGE_DEFAULT)
			self.callback = callback
		end,
		setTopic = function(_, id, topic)
			topics[id] = topic
		end,
		getTopic = function(_, id)
			return topics[id] or 0
		end,
		checkInteraction = function(_, _, player)
			return player.focused
		end,
		say = function(_, message, _, player)
			player.message = message
		end,
	}
	return handler
end
Player = setmetatable({}, {
	__call = function(_, creature)
		return creature
	end,
})
Player.__index = Player
function Player:getPlayer()
	return self
end
function Player:getId()
	return self.id
end
function Player:getPosition()
	return self.pos
end
function Player:getStorageValue(key)
	return self.storages[key] or -1
end
function Player:setStorageValue(key, value)
	self.storages[key] = value
end
function Player:isPremium()
	return self.premium
end
function Player:addMapMark(pos)
	self.marks[posKey(pos)] = true
end
function Player:getItemCount(id)
	return self.inventory[id] or 0
end
function Player:addItem(id, count, canDrop)
	assert(count == 1 and canDrop == false)
	if self.full then
		return nil
	end
	self.inventory[id] = self:getItemCount(id) + count
	return {}
end
function Player:removeItem(id, count)
	if self:getItemCount(id) < count then
		return false
	end
	self.inventory[id] = self:getItemCount(id) - count
	return true
end
function Player:addItemEx(bag, canDrop)
	assert(not bag.removed and not bag.delivered and canDrop == false)
	if self.full then
		return 1
	end
	assert(table.concat(bag.contents, ",") == "16119,16120,16121,3098" and not self.reward)
	bag.delivered = true
	self.reward = bag
	return RETURNVALUE_NOERROR
end
function Player:addAchievement(name)
	assert(not self.awards[name], "repeat award")
	self.awards[name] = true
end
function Player:teleportTo(pos, push)
	assert(push)
	if self.blocked then
		return false
	end
	self.pos = pos
	return true
end
function Player:sendTextMessage(_, text)
	self.message = text
end
function Player:sendCancelMessage(text)
	self.message = text
end
local function diver(id)
	return setmetatable({ id = id, storages = {}, inventory = {}, awards = {}, marks = {}, focused = true, premium = true }, Player)
end
CORE_DIRECTORY, DATA_DIRECTORY = "data", "data-otservbr-global"
local freeQuests = false
configKeys = { MONK_QUEST_TOTAL_SHRINES = 1, TOGGLE_FREE_QUEST = 2 }
configManager = {
	getBoolean = function(key)
		assert(key == configKeys.TOGGLE_FREE_QUEST)
		return freeQuests
	end,
	getNumber = function(key)
		assert(key == configKeys.MONK_QUEST_TOTAL_SHRINES)
		return 1
	end,
}
dofile(DATA_DIRECTORY .. "/lib/core/storages.lua")
dofile(DATA_DIRECTORY .. "/lib/quests/seacrest_grounds.lua")
dofile("data/libs/functions/quests.lua")
dofile(DATA_DIRECTORY .. "/scripts/quests/twenty_miles_beneath_the_sea/survey.lua")
dofile(DATA_DIRECTORY .. "/scripts/movements/oramond/seacrest.lua")
dofile(DATA_DIRECTORY .. "/npc/mr_brandon.lua")
dofile(DATA_DIRECTORY .. "/npc/guardian_of_the_deep_seas.lua")
dofile(DATA_DIRECTORY .. "/npc/guide_kroak.lua")

local q = SeacrestGrounds
local s = q.stage
local questId = assert(Game.getQuestIdByName("Twenty Miles Beneath the Sea"))
local diverA, diverB = diver(1), diver(2)
local brandon, guardian = npcs["Mr Brandon"], npcs["Guardian of the Deep Seas"]
local function say(npc, player, text)
	player.message = nil
	return npc.callback({}, player, 1, text)
end
local function use(player, site, actualId)
	tiles[posKey(site.pos)] = actualId or site.id
	-- The clicked thing is a decoration. The interaction must resolve the fixture from the real tile.
	return actions[posKey(site.pos)](player, {}, site.pos, nil, site.pos)
end
local dive, west, east, north = Position(33545, 31859, 7), Position(33552, 31628, 13), Position(33558, 31628, 13), Position(33555, 31624, 13)
local exit = Position(33479, 31699, 15)
local function enter(player, pos)
	tiles[posKey(pos)] = pos == dive and 21739 or 1949
	player.pos = pos
	assert(steps[posKey(pos)](player, nil, pos, pos))
	return player.pos ~= pos
end
local function check(player, expected)
	assert(q.progress(player) == expected, "expected stage " .. expected)
	for id = 1, 4 do
		if player:missionIsStarted(questId, id) then
			local description = player:getMissionDescription(questId, id)
			assert(type(description) == "string" and #description > 15 and not description:find("error"))
		end
	end
	assert(player:questIsCompleted(questId) == (expected == s.complete))
end
assert(not diverA:questIsStarted(questId) and enter(diverA, dive) and diverA.pos == q.hubLanding)
assert(not enter(diverA, west) and not enter(diverA, q.vaultEntrance))
say(guardian, diverA, "ring")
assert(q.progress(diverA) == -1)
assert(enter(diverA, Position(33548, 31869, 7)) and diverA.pos == Position(33543, 31868, 7))
assert(enter(diverA, Position(33543, 31869, 7)) and diverA.pos == Position(33549, 31869, 7))
diverA.premium = false
assert(not enter(diverA, dive))
freeQuests = true
local freeDiver = diver(3)
freeDiver.premium = false
q.advance(freeDiver, s.north)
for id = 1, 3 do
	assert(freeDiver:missionIsCompleted(questId, id))
end
assert(not freeDiver:missionIsCompleted(questId, 4))
for _, route in ipairs({ dive, q.vaultEntrance, west, east, north }) do
	assert(enter(freeDiver, route))
end
assert(not enter(freeDiver, q.crossing))
freeQuests = false
assert(not enter(freeDiver, north))
say(brandon, diverA, "assist")
say(brandon, diverA, "yes")
assert(q.progress(diverA) == -1)
diverA.premium, diverA.focused = true, false
assert(not say(brandon, diverA, "mission"))
diverA.focused = true
say(brandon, diverA, "assist")
say(brandon, diverB, "yes")
assert(q.progress(diverB) == -1)
say(brandon, diverA, "yes")
check(diverA, s.commissioned)
assert(enter(diverA, dive) and not enter(diverA, west))
say(guardian, diverA, "ring")
check(diverA, s.salvage)
assert(not use(diverA, q.hoard, 100))
assert(enter(diverA, q.vaultEntrance) and diverA.pos == Position(33424, 31899, 15))
diverA.full = true
assert(use(diverA, q.hoard))
check(diverA, s.salvage)
diverA.full = false
assert(use(diverA, q.hoard) and use(diverA, q.hoard) and diverA:getItemCount(q.ringId) == 1)
check(diverA, s.ringFound)
say(brandon, diverA, "wedding ring")
assert(diverA:getItemCount(q.ringId) == 0)
check(diverA, s.west)
assert(enter(diverA, west) and not enter(diverA, east))
assert(use(diverA, q.stations[2]))
check(diverA, s.west)
assert(use(diverA, q.stations[1]))
check(diverA, s.westSurveyed)
say(guardian, diverA, "report")
check(diverA, s.east)
assert(enter(diverA, east) and not enter(diverA, north))
assert(use(diverA, q.stations[2]))
check(diverA, s.eastSurveyed)
say(guardian, diverA, "report")
say(guardian, diverA, "mission")
check(diverA, s.north)
assert(enter(diverA, north))
occupied = true
diverA.full = true
say(guardian, diverA, "mission")
check(diverA, s.north)
diverA.full = false
say(guardian, diverA, "mission")
say(guardian, diverA, "mission")
assert(diverA:getItemCount(q.seaEarId) == 1)
check(diverA, s.listening)
-- Each diver can use the same salvage cache independently, including while the occupation is active.
say(brandon, diverB, "assist")
say(brandon, diverB, "yes")
say(guardian, diverB, "mission")
assert(use(diverB, q.hoard))
assert(diverB:removeItem(q.ringId, 1))
say(brandon, diverB, "ring")
check(diverB, s.ringFound)
assert(use(diverB, q.shelf) and diverB:getItemCount(q.ringId) == 0)
say(brandon, diverB, "ring")
check(diverB, s.west)
assert(use(diverA, q.heart) and not diverA.awards["Snake Charmer"])
assert(use(diverA, q.stations[3]) and use(diverA, q.stations[3]))
assert(diverA:getStorageValue(q.storage.Soundings) == 4)
occupied = false
assert(use(diverA, q.stations[1]) and not enter(diverA, q.crossing))
assert(diverA:getStorageValue(q.storage.Soundings) == 4)
-- Reconnect with the persisted character data and query current directions without the issued instrument.
local restored = diver(diverA.id)
restored.storages, restored.inventory, restored.awards = diverA.storages, diverA.inventory, diverA.awards
diverA = restored
say(guardian, diverA, "map")
assert(diverA.marks[posKey(q.stations[1].pos)] and not diverA.marks[posKey(q.stations[3].pos)])
occupied = true
assert(use(diverA, q.stations[2]) and use(diverA, q.stations[1]))
check(diverA, s.crossing)
diverA.blocked = true
assert(not enter(diverA, q.crossing) and not diverA.awards["Mind the Step!"])
diverA.blocked = false
assert(enter(diverA, q.crossing) and diverA.pos == q.currents[1].landing and not diverA.awards["Mind the Step!"])
local function takeCurrent(player, pos, present)
	tiles[posKey(pos)] = present ~= false and 21739 or 100
	player.pos = pos
	assert(steps[posKey(pos)](player, nil, pos))
	return player.pos
end
assert(not steps[posKey(Position(33393, 31794, 15))])
assert(takeCurrent(diverA, q.currents[1].passage, false) == q.currents[1].passage)
assert(takeCurrent(diverA, q.currents[1].undertow) == q.hubLanding)
assert(takeCurrent(diverB, q.currents[3].passage) == q.hubLanding and not diverB.awards["Mind the Step!"])
assert(enter(diverA, Position(33398, 31805, 15)))
assert(takeCurrent(diverA, q.currents[1].passage) == q.currents[2].landing)
assert(takeCurrent(diverA, q.currents[3].passage) == q.hubLanding and not diverA.awards["Mind the Step!"])
assert(enter(diverA, Position(33426, 31741, 13)) and diverA.pos == q.currents[2].landing)
assert(takeCurrent(diverA, q.currents[2].passage) == q.currents[3].landing)
occupied = false
assert(takeCurrent(diverA, q.currents[3].passage) == q.hubLanding)
occupied = true
assert(enter(diverA, q.crossing) and diverA.pos == q.currents[3].landing)
diverA.blocked = true
assert(takeCurrent(diverA, q.currents[3].passage) == q.currents[3].passage and not diverA.awards["Mind the Step!"])
diverA.blocked = false
assert(takeCurrent(diverA, q.currents[3].passage) == q.chamberLanding and diverA.awards["Mind the Step!"])
check(diverA, s.chamber)
assert(use(diverA, q.stations[1].anchor))
occupied = false
assert(use(diverA, q.stations[2].anchor) and enter(diverA, exit) and not enter(diverA, q.crossing))
assert(diverA:getStorageValue(q.storage.Anchors) == 1)
occupied = true
assert(enter(diverA, q.crossing) and use(diverA, q.stations[3].anchor) and use(diverA, q.stations[2].anchor))
check(diverA, s.balanced)
assert(use(diverA, q.heart) and use(diverA, q.heart))
check(diverA, s.settled)
assert(occupied and not diverA.awards["Snake Charmer"])
occupied = false
packingFailure = true
say(guardian, diverA, "report")
packingFailure = false
diverA.full = true
say(guardian, diverA, "report")
assert(not diverA.reward and not diverA.awards["Snake Charmer"])
check(diverA, s.settled)
diverA.full = false
say(guardian, diverA, "report")
say(guardian, diverA, "report")
check(diverA, s.complete)
assert(diverA.reward and diverA.awards["Snake Charmer"] and not diverB.awards["Snake Charmer"] and not enter(diverB, q.crossing))
diverB.premium = false
assert(enter(diverB, exit))
assert(not items[q.seaEarId](diverA, {
	getTopParent = function()
		return diverB
	end,
}))
assert(items[q.seaEarId](diverA, {
	getTopParent = function()
		return diverA
	end,
}))
assert(diverA.message:find("quiet"))
StdModule = {
	say = function(npc, player, _, _, params)
		assert(params.npcHandler == npcs["Guide Kroak"])
		params.npcHandler:say(params.text, npc, player)
		return true
	end,
}
assert(guideKeyword({}, diverA, "sea serpent", {}) and diverA.message:find("quiet"))
occupied = true
assert(guideKeyword({}, diverA, "sea serpent", {}) and diverA.message:find("Renegade"))
print("Seacrest quest, NPCs, quest log, portal gates, multiplayer, phase changes and rewards passed")
