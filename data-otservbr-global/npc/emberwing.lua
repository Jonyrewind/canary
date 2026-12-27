local internalNpcName = "Emberwing"
local npcType = Game.createNpcType(internalNpcName)
local npcConfig = {}

npcConfig.name = internalNpcName
npcConfig.description = internalNpcName

npcConfig.health = 100
npcConfig.maxHealth = npcConfig.health
npcConfig.walkInterval = 0
npcConfig.walkRadius = 2

npcConfig.outfit = {
	lookType = 992,
}

npcConfig.flags = {
	floorchange = false,
	profession = "normal",
}
npcConfig.speechBubble = SPEECHBUBBLE_NORMAL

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

local function inBook(npc)
	return npc:getPosition() == Position(32633, 32622, 11)
end

local greeting = npcHandler:getMessage(MESSAGE_GREET)
npcHandler:setCallback(CALLBACK_GREET, function(npc, player)
	npcHandler:setMessage(MESSAGE_GREET, inBook(npc) and "You found me. Ask about your {familiar}." or greeting)
	return true
end)

npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, function(npc, creature, kind, message)
	local player = Player(creature)
	if not player or not inBook(npc) or not npcHandler:checkInteraction(npc, creature) or message:lower() ~= "familiar" then
		return false
	end
	npcHandler:say(SummerQuests.familiar(player, internalNpcName), npc, creature)
	return true
end)

npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, true)

-- npcType registering the npcConfig table
npcType:register(npcConfig)
