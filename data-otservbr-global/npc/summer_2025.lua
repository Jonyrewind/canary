local quest = SummerQuests

local function register(name, outfit, greeting, respond)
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

	handler:setMessage(MESSAGE_GREET, greeting)
	handler:setCallback(CALLBACK_MESSAGE_DEFAULT, function(npc, creature, kind, message)
		local player = Player(creature)
		if not player or not handler:checkInteraction(npc, creature) then
			return false
		end
		local word = message:lower()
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
		walkInterval = 0,
		walkRadius = 0,
		outfit = outfit,
		flags = { floorchange = false },
	})
end

register("Quill", { lookType = 1860, lookHead = 57, lookBody = 94, lookLegs = 19, lookFeet = 38 }, "Ask me about your {familiar} or your {return}.", function(player, _, word)
	return quest.quill(player, word)
end)
register("An Ominous Bat", { lookType = 122 }, "I bring news from Vengoth. Ask about the {mission}.", function(player)
	return quest.bat(player)
end)
register("Anaztassja Moroia", { lookType = 288, lookHead = 79, lookBody = 94, lookLegs = 95, lookFeet = 114 }, "Tell me where you are in your {mission}.", function(player, pos, word)
	return quest.anaztassja(player, pos, word)
end)
register("An Orchish Ancestor Spirit", { lookType = 1268, lookHead = 82, lookBody = 82, lookLegs = 82, lookFeet = 82 }, "Do you seek the old {ritual}?", function(player)
	return quest.ancestor(player)
end)

register("Death", { lookType = 300 }, "Do you have a question for me?", function(player, _, word)
	return quest.death(player, word)
end)
register("Painted Familiar", { lookType = 991 }, "You found me. Ask about your {familiar}.", function(player)
	return quest.familiar(player)
end)
