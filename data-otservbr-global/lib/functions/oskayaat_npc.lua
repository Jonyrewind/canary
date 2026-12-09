return function(config, onMessage)
	local name = config.name
	local npcType = Game.createNpcType(name)
	local keywordHandler = KeywordHandler:new()
	local npcHandler = NpcHandler:new(keywordHandler)

	config.description = name
	config.health = 100
	config.maxHealth = config.health
	config.walkInterval = 0
	config.walkRadius = 0
	config.flags.floorchange = false
	config.flags.pushable = false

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

	if config.shop then
		npcType.onBuyItem = function(npc, player, itemId, subType, amount, ignore, inBackpacks)
			npc:sellItem(player, itemId, amount, subType, 0, ignore, inBackpacks)
		end

		npcType.onSellItem = function(npc, player, itemId, subType, amount, ignore, itemName, totalCost)
			player:sendTextMessage(MESSAGE_TRADE, string.format("Sold %ix %s for %i gold.", amount, itemName, totalCost))
		end
	end

	if config.flags.profession == "banker" then
		npcHandler:setCallback(CALLBACK_GREET, NpcBankGreetCallback)
	end
	if onMessage then
		npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, function(npc, creature, type, message)
			local player = Player(creature)
			if not player or not npcHandler:checkInteraction(npc, creature) then
				return false
			end
			return onMessage(npc, creature, player, message, npcHandler)
		end)
	end

	npcHandler:setMessage(MESSAGE_GREET, config.greeting)
	npcHandler:addModule(FocusModule:new(), name, true, true, true)
	npcType:register(config)
end
