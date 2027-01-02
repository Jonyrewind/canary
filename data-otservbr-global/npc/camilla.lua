local internalNpcName = "Camilla"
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

local replies = {
	enemy = "We don't have any real enemies here. There's a tribe of lizards in the north of this island but they leave us alone.",
	name = "I am Camilla.",
	job = "I am the mayor of this isle.",
	mayor = "Well, mayor is perhaps a bit of an exaggeration. Targuna is very small, after all. ... Nevertheless, I take care of important matters, represent the village in Thais if necessary, and try to ensure that everyone here is doing well and that there are no disputes.",
	news = "Nothing new from the north.",
	king = "Tibianus III is our king. He resides in the capital Thais.",
	isle = "We call our small island Targuna.",
	sell = "You should visit Aurelia's shop if you wish to sell or buy something.",
	aragonia = "A beautiful island, just like ours. Though it has a serious pirate problem. Maybe you should talk to Sterling about that.",
	targuna = "This is our small island here, our safe haven. Not many things of interest here for an adventurer, I assume.",
	thais = "Thais is our capital city, on the main continent. Captain Indigo offers a passage, if you want to go there. You can find her on her ship east of here.",
}

for keyword, text in pairs(replies) do
	keywordHandler:addKeyword({ keyword }, StdModule.say, { npcHandler = npcHandler, text = text })
end

local missionKey = "targuna.an-ancient-enemy"

local function onMessage(npc, creature, messageType, message)
	if not npcHandler:checkInteraction(npc, creature) then
		return false
	end

	local player = Player(creature)
	local playerId = player:getId()
	local progress = player:getQuestProgress(missionKey)
	if MsgContains(message, "mission") or MsgContains(message, "quest") then
		if progress == 3 then
			npcHandler:say({
				"What mission? The hidden temple?! Ohh my, they were hiding inside the temple ruins on Targuna? How many you say?! How could we be so blind ...",
				"Now tell me " .. player:getName() .. ", did you put an end to their commander?",
			}, npc, player)
			npcHandler:setTopic(playerId, 1)
		else
			npcHandler:say("What mission? I really didn't order anything this time again ... That doesn't mean that I'm not grateful for your saving actions here on Targuna, but we and I have to focus on other things now. Stay safe adventurer " .. player:getName() .. "!", npc, player)
		end
	elseif npcHandler:getTopic(playerId) == 1 and MsgContains(message, "yes") and progress == 3 then
		npcHandler:setTopic(playerId, 0)
		if not player:addItem(3035, 2, false) then
			player:sendCancelMessage(RETURNVALUE_NOTENOUGHROOM)
			return true
		end
		player:kv():set(missionKey, 4)
		player:updateStorage(missionKey, 4, 3, systemTime())
		player:addExperience(math.floor(1500 * player:getFinalBaseRateExperience()), true)
		npcHandler:say({
			"Ohh ... Wow, these lizards ... I'm glad you could put an end to it, I don't want to think about what could've happened if this problem had gone under our radar.",
			"Thank you! There's a gift as a sign of gratitude for all you've done. I'm sure you'll find some interesting things in Aurelia's shop.",
		}, npc, player)
	elseif npcHandler:getTopic(playerId) == 1 and MsgContains(message, "no") then
		npcHandler:setTopic(playerId, 0)
	else
		return false
	end
	return true
end

npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, onMessage)
npcHandler:setMessage(MESSAGE_GREET, "Greetings my friend!")
npcHandler:setMessage(MESSAGE_FAREWELL, "Farewell!")
npcHandler:setMessage(MESSAGE_WALKAWAY, "Farewell!")
npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, true)

-- npcType registering the npcConfig table
npcType:register(npcConfig)
