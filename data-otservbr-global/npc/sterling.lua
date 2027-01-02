local internalNpcName = "Sterling"
local npcType = Game.createNpcType(internalNpcName)
local npcConfig = {}

npcConfig.name = internalNpcName
npcConfig.description = internalNpcName

npcConfig.health = 100
npcConfig.maxHealth = npcConfig.health
npcConfig.walkInterval = 2000
npcConfig.walkRadius = 2

npcConfig.outfit = {
	lookType = 1385,
	lookHead = 78,
	lookBody = 94,
	lookLegs = 67,
	lookFeet = 80,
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
	{ text = "How does my hat look?", yell = false },
	{ text = "No need to fear my turtle Matilda, she doesn't bite.", yell = false },
	{ text = "Arrrr, are you ready for some adventures overseas?", yell = false },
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

addReply({ "name" }, "The name's Sterling, at your service.")
addReply({ "sterling" }, "That's my name, what can I help you with?")
addReply({ "job" }, "Well, depends on who dares to ask me ... For some I'd say part-time hobby pirate and for others I'd say owner of the Turtle Travel Agency. So if there's ever a need for you to get from one place to another, we might have a deal.")
addReply({ "turtle" }, "Such majestic creatures. I have the pleasure of owning multiple them. With my turtles you can travel from Targuna to Aragonia and vice versa. You only need to walk on their back and enjoy the ride, no need to pay.")
addReply({ "lizards" }, "Ever since moving here these ruins on the north of Targuna seem to get more and more attraction from all kinds of evil forces. Maybe someone should do something about that, just to be sure we are safe around here. Maybe you should talk to Lizzie, if you haven't already.")
addReply(
	{ "ship", "travel" },
	"Technically we have 3 different ships or rather ways of travel On the south we have a smaller route where Anna from Newhaven often brings in new adventurers, on the east we have Captain Indigo connecting our small island to the Thais Peninsula and obviously we have my dear Matilda right next to us. With her you can travel to Aragonia and back, but be warned dangerous pirates are residing on that island."
)
addReply({ "pirates" }, "I think my outift looks pretty realistic, though I know where you can find some real pirates that aren't so friendly ...")
addReply({ "bank" }, "The bank is run by Adrian, I'm sure he can help you with anything related to financial matters.")
addReply({ "shop" }, "You can find the shop at the south east part of Targuna, you will find Aurelia there. I heard she got plenty of useful items for any matter in stock.")
addReply({ "mayor" }, "Someone has to make desicions. Fortunately for us Camilla was ready and has been doing a great job so far. You can find her upstairs of the depot in the middle of the town.")
addReply({ "postal" }, "Since where here in Targuna are quite far away from the main land, we often find ourself connecting to others via post. Visit Leonora just north of the depot for that matter.")
addReply({ "outfit" }, "Mhm? What outfit, I'm the real pirate Sterling ... Well, okay you got me, it's obviously still Sterling, but the pirate part might be a bit over the top. It's only a part-time hobby pirate.")
addReply({ "adrian" }, "A good guy, he's been running the bank here on Targuna for quite some time now. So if you need any financial advice, you can find him just south of us.")
addReply({ "aurelia" }, "Aurelia moved to Targuna not too long ago, but she's certainly made a name for herself by supplying us with everything we need. So if there's ever a need for some new supply, I'm sure she will have you covered.")
addReply({ "camilla" }, "Camilla is the mayor of this beautiful town, she was elected unanimously. She been taking great care of it and we as a town are expecting much more visitors soon.")
addReply({ "indigo" }, "Our Captain Indigo connects us to Thais and therefore it's whole peninsula, though it takes some time and financial resources to travel that far. But I hear she's having a discount when you hand her a special ticket. Sounds interesting, maybe I should do some more travelling ... You can find her on the east of the island, you can't overlook her ship.")
addReply({ "emiliana" }, "She's your friendly wizard in the neighborhood, if I remember correctly she made a name for herself with perfecting the art of imbuing items for years. Some say she made quite the fortune with that. Nowadays she often won't look outside for days ... Last time I saw her she said something about a portal, maybe you should talk to her some time soon.")
addReply({ "leonora" }, "Leonora takes care of our postal matters, so if there's ever a need to send a package or letter she can help you. She's residing her post shop in her house just north east of us, just north of Emiliana.")
addReply({ "lizzie" }, "She's known for her deep and respected research on lizards and their clan behaviour after bigger ancient group were forced to diverge into smaller groups, that each has their own rules and rituals.")
addReply({ "matilda" }, "Matilda is a precious girl, she's been with me for the better part of my life. She's deeply truly trustworthy companion and travel partner. If you ever need a ride, possibly to Aragonia we got you covered. Just hop on her back and let her do the working.")
addReply({ "aragonia" }, "It used to be a resort for fishermen and part-time pirates, but ever since these pirates crash landed there, they make nothing but trouble ... Because of them the island isn't safe for tourists and should be avoided. That is if you're not interested in an adventure.")
addReply({ "newhaven" }, "What do you know about it, I haven't been there for so long. I wonder if Anna still gives her boat lessons, and whether these dangerous goblins still inhabit part of the island.")
addReply({ "targuna" }, "Targuna is cute island in the middle of nowhere, it really does have something idyllic. Only a few adventurers and travellers here and there. Albeit those pesky pirates in the surrounding islands and those lizards at the north could become a danger in the future.")

local missionKey = "targuna.treasure"

local function greet(npc, creature)
	local player = Player(creature)
	local stage = player:getQuestProgress(missionKey)
	local greeting = "Ahoyyy there traveller, what brings you to me?"
	if stage == -1 and player:getLevel() >= 10 then
		greeting = "Ahoyyy there, you might be just who I'm looking for. I need some help on an {adventure} ..."
	elseif stage == 3 then
		greeting = "Ahoyyy there, back from your {quest} I see."
	end
	npcHandler:setTopic(player:getId(), 0)
	npcHandler:setMessage(MESSAGE_GREET, greeting)
	return true
end

local function onMessage(npc, creature, messageType, message)
	if not npcHandler:checkInteraction(npc, creature) then
		return false
	end

	local player = Player(creature)
	local id = player:getId()
	local stage = player:getQuestProgress(missionKey)
	local topic = npcHandler:getTopic(id)
	npcHandler:setTopic(id, 0)
	local mission = MsgContains(message, "mission") or MsgContains(message, "quest")
	if stage == -1 and MsgContains(message, "adventure") then
		if player:getLevel() < 10 then
			npcHandler:say("Come back when you reach level 10.", npc, player)
			return true
		end
		npcHandler:say({
			"I do have something that's been bothering me as of late. On the closest island, Aragonia, some pirates crash landed.",
			"Ever since they arrived, these pirates have been wreaking havoc on the surrounding islands and capturing wild turtles, including Targuna itself. Could you help me and this island by taking care of this threat with that?",
		}, npc, player)
		npcHandler:setTopic(id, 1)
	elseif topic == 1 and MsgContains(message, "yes") and stage == -1 and player:getLevel() >= 10 then
		player:kv():set(missionKey, 1)
		player:updateStorage(missionKey, 1, stage, systemTime())
		npcHandler:say("Thank you adventurer! In order to travel to Aragonia just sit down on the back of my turtle Matilda here and enjoy the ride - free of charge of course!", npc, player)
	elseif mission and stage == 3 then
		npcHandler:say({
			"Oh, would you look at that, you really helped us out here. I'm glad to see you alive and well!",
			"Did Morla hand you anything for your service?",
		}, npc, player)
		npcHandler:setTopic(id, 2)
	elseif topic == 2 and MsgContains(message, "yes") and stage == 3 then
		if not player:removeItem(53158, 1) then
			npcHandler:say("Please bring me the old treasure map.", npc, player)
			return true
		end
		player:kv():set(missionKey, 4)
		player:updateStorage(missionKey, 4, stage, systemTime())
		player:addExperience(3000, true)
		player:addMapMark(Position(31948, 31924, 7), MAPMARK_CROSS, "A long lost treasure")
		npcHandler:say({
			"Thank you for bringing me that map. If I see that correctly the X that marks the spot seems to be here on Targuna.",
			"Let me mark it for you, don't wait too long to grab it. I'd be a shame if you were too late ...",
		}, npc, player)
	elseif mission then
		npcHandler:say("Thank you for your service but I don't have another mission for you.", npc, player)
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
