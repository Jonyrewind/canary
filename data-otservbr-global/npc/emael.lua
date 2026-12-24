local internalNpcName = "Emael"
local npcType = Game.createNpcType(internalNpcName)
local npcConfig = {}

npcConfig.name = internalNpcName
npcConfig.description = internalNpcName

npcConfig.health = 100
npcConfig.maxHealth = npcConfig.health
npcConfig.walkInterval = 2000
npcConfig.walkRadius = 2

npcConfig.outfit = {
	lookType = 289,
	lookHead = 114,
	lookBody = 114,
	lookLegs = 75,
	lookFeet = 113,
	lookAddons = 1,
	lookMount = 0,
}

npcConfig.flags = {
	floorchange = false,
	profession = "trader",
}
npcConfig.speechBubble = SPEECHBUBBLE_TRADE

npcConfig.voices = {
	interval = 15000,
	chance = 50,
	{ text = "Not enough space for all my trophies..." },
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

local exchanges = {
	[2] = { id = 54266, count = 20 },
	[3] = { id = 51588, count = 4 },
}

local function creatureSayCallback(npc, creature, type, message)
	if not npcHandler:checkInteraction(npc, creature) then
		return false
	end
	local player = Player(creature)
	local playerId = player:getId()
	local exchange = exchanges[npcHandler:getTopic(playerId)]
	if message == "catalyst" or message == "catalysts" or message == "exchange" then
		npcHandler:setTopic(playerId, 0)
		npcHandler:say("For one greater proficiency catalyst I accept 20 {lesser} proficiency catalysts or 4 {regular} proficiency catalysts. Which would you like to trade?", npc, creature)
	elseif message == "lesser" or message == "regular" then
		local topic = message == "lesser" and 2 or 3
		local offer = exchanges[topic]
		npcHandler:setTopic(playerId, topic)
		npcHandler:say("Exchange " .. offer.count .. " " .. ItemType(offer.id):getName() .. "s for one greater proficiency catalyst?", npc, creature)
	elseif message == "yes" and exchange then
		npcHandler:setTopic(playerId, 0)
		if player:getItemCount(exchange.id) < exchange.count then
			npcHandler:say("You don't have enough catalysts.", npc, creature)
			return true
		end
		local reward = player:addItem(51589, 1, false)
		if not reward then
			npcHandler:say("Make room for the greater catalyst first.", npc, creature)
		elseif not player:removeItem(exchange.id, exchange.count) then
			reward:remove(1)
			npcHandler:say("I couldn't collect your catalysts.", npc, creature)
		else
			npcHandler:say("Here's your greater proficiency catalyst!", npc, creature)
		end
	elseif message == "podium" then
		npcHandler:say("Do you want to appropriately show off your boss trophies and buy an additional podium of vigour for 1000000 Gold?", npc, creature)
		npcHandler:setTopic(playerId, 1)
	elseif message == "yes" and npcHandler:getTopic(playerId) == 1 then
		if player:getStorageValue(30020) == 1 then
			if player:removeMoney(1000000) then
				npcHandler:say("Ah, I see you killed a lot of dangerous creatures. Here's your podium of vigour!", npc, creature)
				local inbox = player:getStoreInbox()
				local inboxItems = inbox:getItems()
				if inbox and #inboxItems < inbox:getMaxCapacity() then
					local decoKit = inbox:addItem(ITEM_DECORATION_KIT, 1)
					if decoKit then
						decoKit:setAttribute(ITEM_ATTRIBUTE_DESCRIPTION, "Unwrap it in your own house to create a <" .. ItemType(38707):getName() .. ">.")
						decoKit:setCustomAttribute("unWrapId", 38707)
					end
				else
					npcHandler:say("Please make sure you have free slots in your store inbox.", npc, creature)
				end
			else
				npcHandler:say("You don'\t have enough money.", npc, creature)
			end
		else
			npcHandler:say("You have not aquired enough knowledge in hunting big scary creatures.", npc, creature)
		end
		npcHandler:setTopic(playerId, 0)
	elseif message == "no" and npcHandler:getTopic(playerId) > 0 then
		npcHandler:say("Blessings on your hunts!", npc, creature)
		npcHandler:setTopic(playerId, 0)
	end
end

npcHandler:setMessage(MESSAGE_GREET, { "Hello! Ever asked yourself who killed all the monsters for the wall trophies? Yeah, that was me, Emael the Beasthunter! I am an expert in displaying trophies. ...", "So if you have at least some dangerous monster to show off I strongly advise you to aquire a {podium} of vigour. I also exchange proficiency {catalysts}." })
npcHandler:setMessage(MESSAGE_FAREWELL, "I wish you a good hunt. Goodbye!")
npcHandler:setMessage(MESSAGE_WALKAWAY, "Good hunting!")

npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)

-- Dialogue keywords the NPC answers on the official server
keywordHandler:addKeyword({ "name" }, StdModule.say, { npcHandler = npcHandler, text = "My name is Emael." })
keywordHandler:addKeyword({ "job" }, StdModule.say, { npcHandler = npcHandler, text = "My job is to showcase the trophies of slain monsters as aesthetical as possible. You can admire my work here in the Adventurers' Guild." })

npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, true)

npcType:register(npcConfig)
