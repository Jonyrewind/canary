CORE_DIRECTORY = "data"
DATA_DIRECTORY = "data-otservbr-global"
package.path = "./?.lua;" .. package.path
configManager = {
	getNumber = function()
		return 1
	end,
}
configKeys = { MONK_QUEST_TOTAL_SHRINES = 1 }
VOCATION = nil
dofile(DATA_DIRECTORY .. "/lib/core/storages.lua")
local journal = dofile(DATA_DIRECTORY .. "/lib/core/quests/catalog/init.lua")
local owners = {}
for _, entry in ipairs(journal) do
	for _, mission in pairs(entry.missions or {}) do
		local id = mission.missionId
		if id then
			assert(not owners[id], string.format("Mission %d shared by %s and %s", id, tostring(owners[id]), entry.name))
			owners[id] = entry.name
		end
	end
end
assert(owners[11210] == "Bloody Tusks" and owners[11211] == "Bloody Tusks")
assert(owners[11225] == "Measuring Tibia" and owners[11226] == "Measuring Tibia")
local quest = assert(journal[59])
assert(quest.name == "Measuring Tibia")
assert(quest.startStorageId == Storage.Quest.U11_80.MeasuringTibia.Areas and quest.endStorageValue == 20)
local handler = { callbacks = {}, topics = {} }
function handler:setCallback(k, value)
	self.callbacks[k] = value
end
function handler:setMessage(_, text)
	self.greeting = text
end
function handler:say(text)
	self.last = text
end
function handler:checkInteraction()
	return true
end
function handler:getTopic(id)
	return self.topics[id]
end
function handler:setTopic(id, topic)
	self.topics[id] = topic
end
function handler:addModule() end
local function new()
	return handler
end
Game = {
	createNpcType = function()
		return { register = function() end }
	end,
}
KeywordHandler = {
	new = function()
		return { addKeyword = function() end }
	end,
}
NpcHandler = { new = new }
FocusModule = { new = new }
StdModule = {}
TOWNS_LIST = { THAIS = 1 }
CALLBACK_GREET, CALLBACK_MESSAGE_DEFAULT = 1, 2
CALLBACK_SET_INTERACTION, CALLBACK_REMOVE_INTERACTION = 3, 4
function MsgContains(message, word)
	return message == word
end
function Player(creature)
	return creature
end
dofile("data-otservbr-global/npc/charos.lua")
local travel = Storage.Quest.U9_80.AdventurersGuild
local function player(id, count)
	local p = { storage = { [travel.CharosTrav] = 7, [46100] = count, [46101] = 3 }, outfits = {}, achievements = {} }
	function p:getId()
		return id
	end
	function p:getStorageValue(key)
		return self.storage[key] or -1
	end
	function p:setStorageValue(key, value)
		self.storage[key] = value
	end
	function p:hasOutfit(look, addon, owned)
		assert(owned)
		return self.outfits[look * 10 + addon]
	end
	function p:addOutfit(look, addon)
		local key = look * 10 + (addon or 0)
		assert(not self.outfits[key])
		self.outfits[key] = true
	end
	p.addOutfitAddon = p.addOutfit
	function p:hasAchievement(key)
		return self.achievements[key]
	end
	function p:addAchievement(key)
		assert(not self.achievements[key])
		self.achievements[key] = true
		return true
	end
	return p
end
local function say(p, word)
	assert(handler.callbacks[CALLBACK_MESSAGE_DEFAULT]({}, p, 1, word))
end
local function request(p, word)
	assert(handler.callbacks[CALLBACK_GREET]({}, p))
	for _, message in ipairs({ "outfit", "yes", "yes", word }) do
		say(p, message)
	end
end
local p = player(1, 9)
for i, word in ipairs({ "ten", "fifteen", "twenty" }) do
	local threshold = 5 + i * 5
	p.storage[46100] = threshold - 1
	request(p, word)
	assert(not p.outfits[10940 + i - 1])
	p.storage[46100] = threshold
	request(p, word)
	assert(p.storage[46102] == threshold)
	assert(p.outfits[10940 + i - 1] and p.outfits[10950 + i - 1])
	assert(p.achievements[470] and (p.achievements[539] or false) == (i == 3))
	request(p, word)
	assert(handler.last:find("already"))
end
local refused = player(4, 9)
for _, word in ipairs({ "fifteen", "twenty" }) do
	request(refused, word)
	assert(not next(refused.outfits) and not next(refused.achievements))
end
local retry = player(5, 10)
local grant = retry.addAchievement
retry.addAchievement = function()
	return false
end
request(retry, "ten")
assert(retry:getStorageValue(46102) == -1)
retry.addAchievement = grant
request(retry, "ten")
assert(retry.achievements[470] and retry:getStorageValue(46102) == 10)
local late = player(2, 20)
request(late, "twenty")
assert(late.achievements[470] and late.achievements[539] and late.outfits[10942] and late.outfits[10952])
local traveler = player(3, 0)
traveler.storage[travel.CharosTrav] = 2
assert(handler.callbacks[CALLBACK_GREET]({}, traveler))
say(traveler, "yes")
say(traveler, "thais")
assert(traveler.storage[travel.CharosTrav] == 3 and traveler.storage[travel.Stone] == 1)
for _, count in ipairs({ 0, 3, 5 }) do
	p:setStorageValue(Storage.Quest.U11_80.MeasuringTibia.Points, count)
	local expected = "Every single spot of Tibia holds hidden places to discover.\n\nYou have discovered " .. count .. "/5 points of interest in the current subarea."
	assert(quest.missions[1].description(p) == expected)
end
for _, count in ipairs({ 0, 7, 20 }) do
	local expected = "The world of Tibia is vast and wild but step by step you are discovering every corner.\n\nYou have discovered " .. count .. "/20 areas"
	assert(quest.missions[2].description(player(1, count)) == expected)
end
print("Measuring Tibia rewards and quest log passed")
