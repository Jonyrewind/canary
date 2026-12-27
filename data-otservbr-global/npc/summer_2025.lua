local quest = SummerQuests

local function register(name, outfit, greeting, respond, encounters, onGreeting, wanders)
	local function encounterAt(npc)
		if encounters then
			local pos = npc:getPosition()
			for _, encounter in ipairs(encounters) do
				if encounter.floor == pos.z or pos == encounter.position then
					return encounter
				end
			end
		end
	end

	local npcType = Game.createNpcType(name)
	local handler = NpcHandler:new(KeywordHandler:new())
	npcType.onThink = function(npc, interval)
		handler:onThink(npc, interval)
	end
	npcType.onAppear = function(npc, creature)
		handler:onAppear(npc, creature)
	end
	npcType.onDisappear = function(npc, creature)
		handler:onDisappear(npc, creature)
	end
	npcType.onMove = function(npc, creature, fromPosition, toPosition)
		handler:onMove(npc, creature, fromPosition, toPosition)
	end
	npcType.onSay = function(npc, creature, kind, message)
		handler:onSay(npc, creature, kind, message)
	end
	npcType.onCloseChannel = function(npc, creature)
		handler:onCloseChannel(npc, creature)
	end

	if greeting then
		handler:setMessage(MESSAGE_GREET, greeting)
	end
	if onGreeting then
		handler:setCallback(CALLBACK_GREET, function(npc, player)
			onGreeting(player, npc, handler)
			return true
		end)
	elseif encounters then
		handler:setCallback(CALLBACK_GREET, function(npc, player)
			local encounter = encounterAt(npc)
			if encounter and encounter.canTalk and not encounter.canTalk(player) then
				return false
			end
			local message = encounter and encounter.greeting or greeting or respond(player, npc:getPosition(), "hi")
			if encounter and encounter.report and player:getStorageValue(quest.tusks) >= 10 then
				message = encounter.report(player)
				if type(message) == "table" then
					handler:say(message, npc, player)
					return false
				end
			elseif encounter and encounter.afterHeart and player:getStorageValue(quest.tusks) == 9 then
				message = encounter.afterHeart
			end
			if encounter and encounter.returnGreeting and player:getStorageValue(quest.tusks) == 3 then
				message = encounter.returnGreeting
			end
			handler:setMessage(MESSAGE_GREET, message)
			return true
		end)
	end
	handler:setCallback(CALLBACK_MESSAGE_DEFAULT, function(npc, creature, kind, message)
		local player = Player(creature)
		if not player or not handler:checkInteraction(npc, creature) then
			return false
		end
		local word = message:lower()
		local encounter = encounterAt(npc)
		if encounter then
			return encounter.respond(handler, npc, player, word)
		end
		if name == "Quill" or name == "Death" then
			local reply = respond(player, npc:getPosition(), word)
			if not reply then
				return false
			end
			handler:say(reply, npc, creature)
			return true
		end
		if not table.contains({ "mission", "book", "familiar", "return", "ritual", "talismans", "passage", "heart", "vladrukh", "fortress", "dungeon", "loss", "acceptance", "yes" }, word) then
			return false
		end
		handler:say(respond(player, npc:getPosition(), word), npc, creature)
		return true
	end)
	handler:addModule(FocusModule:new(), name, true, true, true)
	npcType:register({
		name = name,
		description = name,
		health = 100,
		maxHealth = 100,
		walkInterval = wanders and 2000 or 0,
		walkRadius = wanders and 2 or 0,
		outfit = outfit,
		flags = { floorchange = false },
	})
end

register(
	"Quill",
	{ lookType = 1848, lookHead = 77, lookBody = 97, lookLegs = 107, lookFeet = 0 },
	"Welcome to the world of the written word! I am delighted that you have found your way here. The stories of Tibia need avid readers more than ever. Or do you {search} for something specific here?",
	function(player, _, word)
		return quest.quill(player, word)
	end,
	nil,
	function(player, npc, handler)
		local greeting = "Welcome to the world of the written word! I am delighted that you have found your way here. The stories of Tibia need avid readers more than ever."
		if not quest.data(player):get("met-quill") then
			greeting = greeting .. " Or do you {search} for something specific here?"
		end
		handler:setMessage(MESSAGE_GREET, greeting)
	end
)
Game.createNpcType("Ghouliver"):register({
	name = "Ghouliver",
	description = "Ghouliver",
	health = 100,
	maxHealth = 100,
	walkInterval = 0,
	walkRadius = 0,
	outfit = { lookType = 18 },
	flags = { floorchange = false },
})

register("An Ominous Bat", { lookType = 122 }, "The grave is calling you!", function(player)
	return quest.bat(player)
end, nil, quest.bat)
local function graveDialogue(handler, npc, player, word)
	local id = player:getId()
	if word == "call" then
		handler:setTopic(id, 1)
		handler:say("The world is facing a new threat of .. rather peculiar origin. The vile orc Vladrukh and his brethren managed to obtain some preserved blood of an ancient {entity}.", npc, player)
		return true
	end
	if word ~= "entity" or handler:getTopic(id) ~= 1 then
		return false
	end

	handler:setTopic(id, 0)
	quest.advance(player, quest.tusks, 1)
	quest.tusksConversation(player, "into-the-grave")
	handler:say({
		"They used the blood to turn themselves into vampires. From the initial five, only two survived the process. ...",
		"The tribe's shaman, Gloutorok, was turned into an abominable creature, cursed with eternal hunger. ...",
		"The chieftain, Vladrukh, however, did indeed usurp vampiric powers. ...",
		"Yet, due to the method of his turning, or his orcish biology, he retained his ... virility. ...",
		"He has fathered a new generation of orcs, not fully orcs, not fully vampires either. ...",
		"They are strong, resilient, full of orcish rage, yet free from the usual vampiric weaknesses. Especially, they can withstand that accursed sunlight. ...",
		"Over time, he raised an entire army of these half-breeds, turning his whole clan into such abominations. ...",
		"Now, he even invites other despicable orcs to join him, to become vampires themselves and sire more warriors for the empire he dreams to build. ...",
		"My ... master is not pleased by this prospect and cannot allow it to happen. Of course, it's beneath him to deal with orcish rabble personally. ...",
		"But as luck would have it, there are always aspiring heroes and world-savers like you to do the dirty work. ...",
		"So be good little puppies and get rid of that despicable orc. ...",
		"He hides in his lair on Vengoth ... ah, that insolence alone should earn him a painful death. He believes himself safe behind primitive wards, powered by orcish magic. ...",
		"The fool is mistaken! Orcish magic is no match for someone who has studied the arcane arts for centuries ... like me. ...",
		"And lucky for you, as your temporary ally, I will grant you my magic to pierce his protection and enter his vile lair. ...",
		"There, I shall meet you again with further instructions. Now be gone and do as your better commands you, puppy. ...",
		"Do what you're best at ... some slaughtering, some looting, and all that brutish nonsense you mortals are so fond of. ...",
		"And hurry, for you mortals, the clock is always ticking. I'd hate for my puppy to die of old age before the job is done.",
	}, npc, player)
	return true
end

register("Anaztassja Moroia", { lookType = 312 }, nil, function(player, pos, word)
	return quest.anaztassja(player, pos, word)
end, {
	{
		floor = 8,
		greeting = "Ah, so at last you decided to answer my {call}.",
		respond = graveDialogue,
	},
	{
		floor = 12,
		afterHeart = "The shaman is dead, the wards shattered, now you can proceed to kill {Vladrukh}!",
		report = function(player)
			return quest.reportVladrukh(player)
		end,
		greeting = "You will first have to kill the Norcferatu {shaman}, only then you can proceed to kill Vladrukh!",
		respond = function(handler, npc, player, word)
			if word ~= "shaman" and word ~= "vladrukh" and word ~= "fortress" and word ~= "dungeon" then
				return false
			end
			handler:say(quest.anaztassja(player, npc:getPosition(), word), npc, player)
			return true
		end,
	},
	{
		floor = 10,
		greeting = "Here we are. Our progress is astonishing. Yet the next {step} will be crucial!",
		respond = function(handler, npc, player, word)
			if word ~= "step" and word ~= "mission" and word ~= "passage" then
				return false
			end
			handler:say(quest.anaztassja(player, npc:getPosition(), word), npc, player)
			return true
		end,
	},
	{
		floor = 6,
		returnGreeting = "There you are. Your obvious choice how to infiltrate the fortress is telling! However, there is {business} at hand.",
		canTalk = function(player)
			return player:getStorageValue(quest.tusks) == 3 or quest.intoTheGraveCompleted(player)
		end,
		greeting = "There you are. Your obvious choice how to infiltrate the fortress is telling! However, there is {business} at hand.",
		respond = function(handler, npc, player, word)
			if word ~= "business" or (player:getStorageValue(quest.tusks) ~= 3 and not quest.intoTheGraveCompleted(player)) then
				return false
			end
			handler:say(quest.anaztassja(player, npc:getPosition(), word), npc, player)
			return true
		end,
	},
}, nil, true)
register("An Orchish Ancestor Spirit", { lookType = 1268, lookHead = 82, lookBody = 82, lookLegs = 82, lookFeet = 82 }, "You will have to {appease} us, to gain our support!", function(player)
	return quest.ancestor(player)
end, {
	{
		position = Position(32956, 31420, 6),
		greeting = "You will have to {appease} us, to gain our support!",
		canTalk = function(player)
			return quest.hasSpiritAccess(player)
		end,
		respond = function(handler, npc, player, word)
			if word ~= "appease" or not quest.hasSpiritAccess(player) then
				return false
			end
			handler:say(quest.ancestor(player), npc, player)
			return true
		end,
	},
})

register("Death", { lookType = 300 }, "Greetings, mortal! I am {Death} and I have waited here for you.", function(player, _, word)
	return quest.death(player, word)
end)
for _, room in ipairs(quest.familiarRooms) do
	-- Emberwing already has an NPC type and a spawn outside the book.
	if room.name ~= "Emberwing" then
		local greeting = "Your tenacity is admirable, my friend. This is what Banor sees in you: strength, courage, and determination. I was sure you would be able to save me. But this was really a terrible {experience}!"
		if room.name ~= "Skullfrost" then
			greeting = "Thank you for finding me! I was sure you would be able to save me. But this was really a terrible {experience}!"
		end
		register(room.name, { lookType = room.look }, greeting, nil, {
			{
				position = Position(room.x, 32622, 11),
				greeting = greeting,
				canTalk = function(player)
					return player:getStorageValue(quest.book) >= 8 and quest.familiarRoom(player) == room and quest.data(player):get("familiar-seal")
				end,
				respond = function(...)
					return quest.rescueDialogue(...)
				end,
			},
		})
	end
end
