local internalNpcName = "Lizzie"
local npcType = Game.createNpcType(internalNpcName)
local npcConfig = {}

npcConfig.name = internalNpcName
npcConfig.description = internalNpcName

npcConfig.health = 100
npcConfig.maxHealth = npcConfig.health
npcConfig.walkInterval = 2000
npcConfig.walkRadius = 2

npcConfig.outfit = {
	lookType = 965,
	lookHead = 40,
	lookBody = 23,
	lookLegs = 38,
	lookFeet = 39,
	lookAddons = 0,
}

npcConfig.flags = {
	floorchange = false,
	profession = "normal",
}
npcConfig.speechBubble = SPEECHBUBBLE_QUEST

npcConfig.voices = {
	interval = 15000,
	chance = 50,
	{ text = "Where did I leave my research papers?", yell = false },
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

addReply({ "name" }, "It's {Lizzie}, with double z.")
addReply({ "lizzie" }, "That's the name, I bet you are here for the {lizards}.")
addReply({ "job" }, "Well, short and simple - I research many types of {lizards}.")
addReply({ "temple" }, "There's an underground temple at the north part of Targuna - be careful out there.")
addReply({ "ship" }, "The boat on the south side of this island can bring you to Thais and back to Targuna. You should talk to the Captain whenever you're ready for the Tibian Mainland.")
addReply({ "pirate", "pirates" }, {
	"Nothing in this world will bring me close to any of these dangerous pirates on {Aragonia}.",
	"But if we're talking about {Sterling}, well then I have another opinion ...",
})
addReply({ "turtle" }, {
	"What turtle?",
	"I do research on {lizards}.",
})
addReply({ "postal" }, "If there's ever a need to send a letter or a parcel, {Leonora} has you covered. Her office is in the northern part of the island.")
addReply({ "mayor" }, "The mayor was elected unanimously, Camilla does such a great job of representing our island and us as citizens.")
addReply({ "bank" }, "{Adrian} has been doing all of our finances for quite some time now. The bank can be found right next to us, you can spot it easily with the sign next to it.")
addReply({ "shop" }, "The shop is right here, you can resupply and freshen up before heading into battle, {Aurelia} will take care of all these needs.")
addReply({ "travel" }, {
	"We have a few main travel options here, you can travel with {Captain Indigo} to Thais or use the turtle to travel to {Aragonia}.",
	"Though I keep forgetting the turtle's name ... What was it again, arrg!",
})
addReply({ "matilda" }, "Isn't that the turtle with which you can travel to {Aragonia}? Not sure, I should talk to my dear {Sterling} about that after my research.")
addReply({ "aragonia" }, "That {pirate} island?! I wouldn't want to mess with them, no thank you!")
addReply({ "newhaven" }, "Oh I loved that island, though it has been quite some time since my last visit. Though I heard about a tragedy that occurred inside their main mine. Some words are telling stories about corruption, others about ghosts ...")
addReply({ "targuna" }, {
	"What a beautiful place it has become over the years.",
	"Especially after we constructed more buildings and opened more stores and offices, in order to make sure that every visitor has their need fulfilled.",
})
addReply({ "adrian" }, "At the {bank} you can deposit your well earned money, withdraw from your already existing fortune and even make transactions for other things in the tibian world.")
addReply({ "aurelia" }, "Aurelia is taking care of all supplies that come in on a regular basis from Thais. She sells these in her {shop} south of the depot.")
addReply({ "camilla" }, "Our {mayor} Camilla can be found in the upper levels of the depot. Once you're done with my {mission} you can make a report on my research and your findings.")
addReply({ "indigo" }, {
	"She's done quite the traveling to get here, if I remember correctly she started her journey somewhere in Ankrahmun, had to deal with something in Svargrond and ended up here on Targuna",
	"What a journey!",
})
addReply({ "emiliana" }, {
	"Isn't she the imbuement expert?!",
	"I heard she made quite the fortune with that and then settled down here on {Targuna}. I bet she has a lot to tell.",
})
addReply({ "leonora" }, "Leonora runs the post office here in Targuna. Everything related to parcels and letters can be done in the {post} office.")
addReply({ "sterling" }, "He's great, I always enjoyed the after hours while fishing on the beach in the south. You can really talk about a lot with him, he's always open for adventures.")

local missionKey = "targuna.an-ancient-enemy"

local function greet(npc, creature)
	local greeting = "Hey there. I need your help urgently, we have to {save} Targuna!"
	local progress = Player(creature):getQuestProgress(missionKey)
	if progress == 2 then
		greeting = "There you are! How's our {mission} doing?"
	elseif progress >= 1 then
		greeting = "Hello there |PLAYERNAME|, how can I help you today?"
	end
	npcHandler:setMessage(MESSAGE_GREET, greeting)
	return true
end

local function onMessage(npc, creature, messageType, message)
	if not npcHandler:checkInteraction(npc, creature) then
		return false
	end

	local player = Player(creature)
	local progress = player:getQuestProgress(missionKey)
	if progress == 2 and MsgContains(message, "mission") then
		player:kv():set(missionKey, 3)
		player:updateStorage(missionKey, 3, 2, systemTime())
		npcHandler:say({
			"Thank you for finally putting an end to this ancient lizard clan hidden inside the temple here on Targuna.",
			"Make sure to visit Camilla at her office, if you haven't already. And if you're in for more trouble then I'd suggest talking to Sterling and Emiliana.",
		}, npc, player)
		return true
	elseif progress >= 1 then
		return false
	end

	local playerId = player:getId()
	if MsgContains(message, "lizards") or MsgContains(message, "save") or MsgContains(message, "mission") or MsgContains(message, "quest") then
		npcHandler:say({
			"Finally! I need your help here adventurer.",
			"My research suggests there is an ancient lizard group, which poses a real threat to us here on Targuna. We need to put a stop to that NOW! Are you ready?",
		}, npc, player)
		npcHandler:setTopic(playerId, 1)
	elseif npcHandler:getTopic(playerId) == 1 and MsgContains(message, "yes") then
		npcHandler:setTopic(playerId, 0)
		if player:getLevel() < 8 then
			npcHandler:say("Please come back when you reach level 8.", npc, player)
			return true
		end
		player:kv():set(missionKey, 1)
		player:updateStorage(missionKey, 1, -1, systemTime())
		player:addMapMark(Position(31936, 31862, 7), MAPMARK_GREENSOUTH, "Temple entrance")
		npcHandler:say({
			"I finally found someone to help me, seriously thank you!",
			"Though we must start now, the lizards won't wait for us! I've marked the temple entrance on your map.",
		}, npc, player)
	elseif npcHandler:getTopic(playerId) == 1 and MsgContains(message, "no") then
		npcHandler:setTopic(playerId, 0)
		npcHandler:say("Please come back when your interests might have changed for the better.", npc, player)
	else
		return false
	end
	return true
end

npcHandler:setCallback(CALLBACK_GREET, greet)
npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, onMessage)

npcHandler:setMessage(MESSAGE_FAREWELL, "Goodbye!")
npcHandler:setMessage(MESSAGE_WALKAWAY, "Goodbye!")
npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, true)

-- npcType registering the npcConfig table
npcType:register(npcConfig)
