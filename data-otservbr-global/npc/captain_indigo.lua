local internalNpcName = "Captain Indigo"
local npcType = Game.createNpcType(internalNpcName)
local npcConfig = {}

npcConfig.name = internalNpcName
npcConfig.description = internalNpcName

npcConfig.health = 100
npcConfig.maxHealth = npcConfig.health
npcConfig.walkInterval = 2000
npcConfig.walkRadius = 2

npcConfig.outfit = {
	lookType = 155,
	lookHead = 85,
	lookBody = 0,
	lookLegs = 76,
	lookFeet = 126,
	lookAddons = 3,
}

npcConfig.flags = {
	floorchange = false,
	profession = "sailor",
}
npcConfig.speechBubble = SPEECHBUBBLE_SAILOR

npcConfig.voices = {
	interval = 15000,
	chance = 50,
	{ text = "Passage to Thais here!" },
}

local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)

npcType.onThink = function(npc, interval)
	npcHandler:onThink(npc, interval)
end

npcType.onAppear = function(npc, creature)
	npcHandler:onAppear(npc, creature)
end

npcType.onDisappear = function(npc, creature)
	npcHandler:onDisappear(npc, creature)
end

npcType.onMove = function(npc, creature, fromPosition, toPosition)
	npcHandler:onMove(npc, creature, fromPosition, toPosition)
end

npcType.onSay = function(npc, creature, type, message)
	npcHandler:onSay(npc, creature, type, message)
end

npcType.onCloseChannel = function(npc, creature)
	npcHandler:onCloseChannel(npc, creature)
end

local function addReply(keywords, text)
	for _, keyword in ipairs(keywords) do
		keywordHandler:addKeyword({ keyword }, StdModule.say, { npcHandler = npcHandler, text = text })
	end
end

addReply({ "name" }, "My name is Captain Indigo from the Royal Tibia Line.")
addReply({ "job", "captain indigo" }, "I'm the captain of this ship.")
addReply({ "routes", "tibia" }, "The Royal Tibia Line connects all seaside towns of Tibia.")
addReply({ "goods" }, "We can transport everything you want.")
addReply({ "darashia" }, "I'm not sailing there as this route is afflicted by a ghost ship. However, I heard that Captain Fearless sails there from Venore.")
addReply({ "ghost" }, "Many people who sailed to Darashia never returned because they were attacked by a ghost ship. Thus I'm not sailing there.")
addReply({ "ice islands", "senja", "folda", "vega" }, "I'm sorry, we don't serve the routes to Senja, Folda or Vega but I could bring you to {Thais}.")
addReply({ "venore", "carlin", "ab'dendriel", "edron", "port hope", "liberty bay", "svargrond", "yalahar", "ankrahmun", "oramond", "krailos", "issavi", "roshamuul" }, "Sorry, but I'm not sailing there.")

local addTargunaPassage = dofile(DATA_DIRECTORY .. "/lib/functions/targuna_passage.lua")
addTargunaPassage(npcHandler, "Thais", Position(32310, 32210, 6), "I wish you a pleasant stay here then.")
keywordHandler:addKeyword({ "%f[%a]no%f[%A]" }, StdModule.say, { npcHandler = npcHandler, message = "I wish you a pleasant stay here then.", reset = true })
addReply({ "passage", "sail" }, "If you want I can sail you to {Thais}. It is our capital and the oldest city in Tibia.")

npcHandler:setMessage(MESSAGE_GREET, "Welcome on board. Where can I sail you today?")
npcHandler:setMessage(MESSAGE_FAREWELL, "Good bye.")
npcHandler:setMessage(MESSAGE_WALKAWAY, "Good bye.")
npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, false)

-- npcType registering the npcConfig table
npcType:register(npcConfig)
