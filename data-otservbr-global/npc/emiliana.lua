local internalNpcName = "Emiliana"
local npcType = Game.createNpcType(internalNpcName)
local npcConfig = {}

npcConfig.name = internalNpcName
npcConfig.description = internalNpcName

npcConfig.health = 100
npcConfig.maxHealth = npcConfig.health
npcConfig.walkInterval = 2000
npcConfig.walkRadius = 2

npcConfig.outfit = {
	lookType = 1024,
	lookHead = 40,
	lookBody = 28,
	lookLegs = 0,
	lookFeet = 28,
	lookAddons = 1,
}

npcConfig.flags = {
	floorchange = false,
	profession = "normal",
}
npcConfig.speechBubble = SPEECHBUBBLE_NORMAL

npcConfig.voices = {
	interval = 15000,
	chance = 50,
	{ text = "Well, well how do I go about it?!" },
	{ text = "What makes these fire walls disappear?" },
	{ text = "What are these weird plates down there?" },
	{ text = "Take care and drink enough water. That heat can kill." },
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

local function addReply(keyword, text)
	keywordHandler:addKeyword({ keyword }, StdModule.say, { npcHandler = npcHandler, text = text })
end

addReply("name", "Nice to meet you |PLAYERNAME|, the name's Emiliana.")
addReply("job", "I used to teach imbuing all around the tibian world, maybe someday you will meet up with Alibinius at Thais. Imbuement is such a powerful thing if done correctly.")
addReply("lizards", "We once had a lizard problem at the north of the island, but I think it has been there for quite some time now ... Maybe you could ask Lizzie about it, he's been researching them for some time now.")
addReply("ship", "The bigger ship in the east belongs to our Captain Indigo")
addReply("pirates", "Who? Sterling?! Well I'd say that's not a real pirate, though if you're talking about these pesky pirates on Aragonia, then wow these are definitely pirates to be scared of. I wouldn't want to be around them.")
addReply("postal", "Leonora is responsible for all our parcel and letter service here on Targuna, you can find her at her office just north of us.")
addReply("mayor", "The mayor of Targuna has historically been residing in the upper floors and room of the depot in the middle of the Island, so if there's ever a need to visit Camilla at her office, you'll know exactly where to look.")
addReply("bank", "At the bank you can find Adrian, he will surely take care of all your financial needs like depositing, withdrawing and other costly topics.")
addReply("shop", "Selling and buying supplies is all taken care off by our dearest Aurelia. You can find her at the south east side of Targuna, basically right south of my house.")
addReply("travel", "I'd say you got two options, one reasonable and another one not as much. You could even travel with Matilda to Aragonia and see what the pirates are up to ... or. You could be sane and travel to Thais with Captain Indigo and get to see the beauty of the Tibian mainland, your choice I suppose ...")
addReply("captain", "Our beloved Captain Indigo is the only way to travel to mainland from here, therefore she is the only connection for other resources, supplies and things alike. You can find and sell supplies at Aurelia's shop just south of my home.")
addReply("imbuement", "Having the option to imbue astral power into your gear making it stronger, more potent and fitting for your style really can make a night and day difference. You should try it out for yourself someday as well.")
addReply("adrian", "Having Adrian as our financial advisor and helper here is surely nothing short of a blessing, so whenever you find yourself having little fortune in your pockets, pay him a visit and make sure you deposit it.")
addReply("aurelia", "Aurelia has a little shop just south of me, so whenever you might need new supplies or want to sell some stuff, I'd suggest paying her a visit.")
addReply("camilla", "Our precious mayor Camilla takes care of every official request and everything representative in and around Targuna. She's rather new here, though we couldn't be better off with anyone else.")
addReply("indigo", "She owns the boat on the east of Targuna, which can take you straight to Thais, whenever you so desire. I heard if you hand her a ticket you get your ride free of charge. I tell you, that's a deal!")
addReply("emiliana", "That's my name, what's up?")
addReply("leonora", "Everybody has to use the post office and so do we here on Targuna. Leonora takes care of all the work, by making it able to send and receive parcels, letters and many other things.")
addReply("lizzie", "She told me about her research on ancient lizard groups ... May sound interesting at first, but I wouldn't want to hear that again, I'll tell you that!")
addReply("matilda", "Isn't that his turtle? She once got me to Aragonia and back for free. I definitely wasn't the smoothest ride, but I won't complain for that price ...")
addReply("sterling", "He's not a real pirate honestly, I think part-time seems more fitting here, nevertheless he's a nice pirate to have around. If you ever feel the need to travel to Aragonia, you should talk to him about it.")
addReply("aragonia", "That pirate island, yeah. Not going to be there anytime soon and I'd advise you to do the same, if you still want to leave alive. Those pirates are more dangerous than they might seem.")
addReply("newhaven", "I've never been there, although I've heard many of our residents used to be frequent visitors.")
addReply("targuna", "Such a pleasant little island, it's the perfect place to enjoy my peace and finally go after my hobbies again after travelling around Tibia for quite some time.")

local missionKey = "targuna.burning-heat"

local function greet(npc, creature)
	local player = Player(creature)
	local stage = player:getQuestProgress(missionKey)
	npcHandler:setTopic(player:getId(), 0)
	local greeting = "Well well well, if that isn't the glorious |PLAYERNAME|!"
	if npc:getPosition().z == 12 then
		greeting = "Great that you're here, we need to move quickly!"
	elseif stage == -1 and player:getLevel() >= 12 then
		greeting = "Hey, I really need your {help} on an important {mission} urgently."
	elseif stage == 3 then
		npcHandler:say({
			"Hey adventurer " .. player:getName() .. "! Is it just me or has it gotten hotter in here, anyways ...",
			"Tell me about your {mission}.",
		}, npc, player)
		return false
	end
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
	local inCourt = npc:getPosition().z == 12
	local mission = MsgContains(message, "mission") or MsgContains(message, "quest") or MsgContains(message, "help")
	npcHandler:setTopic(id, 0)
	if mission and stage == -1 and not inCourt then
		if player:getLevel() < 12 then
			npcHandler:say("Please come back when you reach level 12.", npc, player)
			return true
		end
		npcHandler:say("Ah yes, finally someone's ready for a real challenge. Are you willing to help me defeat the yet unknown danger inside the portal upstairs?", npc, player)
		npcHandler:setTopic(id, 1)
	elseif topic == 1 and MsgContains(message, "yes") and stage == -1 and not inCourt and player:getLevel() >= 12 then
		player:kv():set(missionKey, 1)
		player:updateStorage(missionKey, 1, stage, systemTime())
		npcHandler:say("Great! Here's what I need you to do: Go upstairs, open the door and walk through the portal, I will hand you more information once we're inside.", npc, player)
	elseif mission and stage == 1 and inCourt then
		player:kv():set(missionKey, 2)
		player:updateStorage(missionKey, 2, stage, systemTime())
		npcHandler:say({
			"Right, so I gathered some information. We currently are at an upper level of the Crimson Court, down below are at least two more areas, though I haven't scouted anything related to the Herald yet.",
			"Your task is to do exactly that, find out where the Herald resides and defeat him to end his reign of terror once and for all.",
		}, npc, player)
	elseif mission and stage == 3 and not inCourt then
		npcHandler:say({
			"I can feel it already, the Herald has been defeated by your very own hands.",
			"I can't tell you how happy I am that my wicked portal won't be the beginning of a tragedy. Here this is for you, take it as a sign of gratitude for your hard work. Would you like to have it now?",
		}, npc, player)
		npcHandler:setTopic(id, 2)
	elseif topic == 2 and stage == 3 and not inCourt and MsgContains(message, "yes") then
		if not player:addItem(53073, 1, false) then
			player:sendCancelMessage(RETURNVALUE_NOTENOUGHROOM)
			return true
		end
		player:kv():set(missionKey, 4)
		player:updateStorage(missionKey, 4, stage, systemTime())
		player:addExperience(5000, true)
		npcHandler:say({
			"Well there you go, let me gift you this as form of my gratitude for your help. Maybe the lonely ram on Targuna wouldn't mind taking a bite or two ...",
			"Anyways, I'll see you around.",
		}, npc, player)
	elseif mission and stage >= 4 then
		npcHandler:say("That's everything for now, I don't need your help with any mission currently. Thank you so much for your service, I'm sure you'll find a good use for my gift.", npc, player)
	else
		return false
	end
	return true
end

npcHandler:setCallback(CALLBACK_GREET, greet)
npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, onMessage)
npcHandler:setMessage(MESSAGE_FAREWELL, "Good bye!")
npcHandler:setMessage(MESSAGE_WALKAWAY, "Good bye!")

npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, false)

-- npcType registering the npcConfig table
npcType:register(npcConfig)
