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
addReply("quest", "That's everything for now, I don't need your help with any mission currently. Thank you so much for your service, I'm sure you'll find a good use for my gift.")
keywordHandler:addAliasKeyword({ "mission" })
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

npcHandler:setMessage(MESSAGE_GREET, "Well well well, if that isn't the glorious |PLAYERNAME|!")
npcHandler:setMessage(MESSAGE_FAREWELL, "Good bye!")
npcHandler:setMessage(MESSAGE_WALKAWAY, "Good bye!")

npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, false)

-- npcType registering the npcConfig table
npcType:register(npcConfig)
