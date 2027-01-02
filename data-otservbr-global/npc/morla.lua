local internalNpcName = "Morla"
local npcType = Game.createNpcType(internalNpcName)
local npcConfig = {}

npcConfig.name = internalNpcName
npcConfig.description = internalNpcName

npcConfig.health = 100
npcConfig.maxHealth = npcConfig.health
npcConfig.walkInterval = 2000
npcConfig.walkRadius = 2

npcConfig.outfit = {
	lookType = 197,
	lookHead = 0,
	lookBody = 0,
	lookLegs = 0,
	lookFeet = 0,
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
	{ text = "Oh a friendly visitor, how nice!", yell = false },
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

addReply({ "name" }, "My name is Morla.")
addReply({ "job" }, "Funny human ... I'm a turtle ... Well you could say my only job is to enjoy my time here and make sure my children stay alive.")
addReply({ "map", "treasure" }, "He could actually decipher the old map?! I knew he could - obviously ... Then at least stealing it from the sleeping pirate was worth the risk. Thank you again for helping me and all these eggs. I'm so grateful for everything you've done here for us!")
addReply({ "travel" }, "I'm sure Matilda took good care of your ride to Aragonia. Though sometimes when the current fights against you, the journey can take much longer. I hope you won't experience that sometime soon.")
addReply({ "matilda" }, "Matilda is one of Sterlings best friends, they've been friends for as long as I remember.")
addReply({ "sterling" }, "I owe him so much ... Life hasn't been easy for me, but he was always there for me. As a listener, as a helper - and as a friend.")
addReply({ "aragonia" }, "I'm here to stay, ever since seeing the light of days on this island, I knew that I will never want to leave. The current pirate situation unfortunately makes it even harder to stay, but it's not just me that's affected. All these turtle eggs need me and you too as their safeguard in difficult times.")
addReply({ "targuna" }, "Sometimes I miss having peace and more of a silent environment that I call home, right?. It used to be just like that here on Aragonia not too long ago, when the pirates weren't all over the place ...")

local missionKey = "targuna.treasure"

local function greet(npc, creature)
	local player = Player(creature)
	local stage = player:getQuestProgress(missionKey)
	local greeting = "Oh hello |PLAYERNAME|, what brings you here again?"
	if stage == 2 then
		greeting = "Oh hello, I wasn't expecting anyone so soon ... What has Sterling told you?"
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
	if MsgContains(message, "help") or MsgContains(message, "rope") then
		npcHandler:say("Ohh, have you lost the important rope? Let me help you out, I happen to have some laying around. Would you like to buy it one rope for 50 gold ?", npc, player)
		npcHandler:setTopic(id, 2)
	elseif topic == 2 and MsgContains(message, "yes") then
		if player:getMoney() + player:getBankBalance() < 50 then
			npcHandler:say("You need 50 gold.", npc, player)
			return true
		end
		local rope = player:addItem(3003, 1, false)
		if not rope then
			player:sendCancelMessage(RETURNVALUE_NOTENOUGHROOM)
		elseif player:removeMoneyBank(50) then
			npcHandler:say("There you have it, use it wisely adventurer.", npc, player)
		else
			rope:remove()
		end
	elseif mission or MsgContains(message, "pirates") or MsgContains(message, "eggs") then
		if stage == 2 then
			npcHandler:say({
				"Yes, I indeed have a mission for you though I bet Sterling might have already told you about it.",
				"Please take care of these pirates and collect and save my eggs around the island, did you already complete your objective?",
			}, npc, player)
			npcHandler:setTopic(id, 1)
		else
			npcHandler:say("Thank you again " .. player:getName() .. "!, I don't have more to ask from you for the moment. Stay safe!", npc, player)
		end
	elseif topic == 1 and MsgContains(message, "yes") and stage == 2 then
		if player:getQuestProgress("targuna.pirates") < 20 or player:getQuestProgress("targuna.eggs") < 10 then
			npcHandler:say("Please take care of these pirates and collect and save my eggs around the island, did you already complete your objective?", npc, player)
			npcHandler:setTopic(id, 1)
			return true
		end
		if not player:addItem(53158, 1, false) then
			player:sendCancelMessage(RETURNVALUE_NOTENOUGHROOM)
			return true
		end
		player:kv():set(missionKey, 3)
		player:updateStorage(missionKey, 3, stage, systemTime())
		npcHandler:say({
			"Thank you so much for taking care of these pirates and collecting these precious eggs. Here take this as a sign of gratitude, I found it laying around in the sand near a rock, it might be useful once you've decrypted it.",
			"I bet Sterling can help you with that, now go and see where this map leads you, take care adventurer " .. player:getName() .. "!",
		}, npc, player)
	else
		return false
	end
	return true
end

npcHandler:setCallback(CALLBACK_GREET, greet)
npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, onMessage)
npcHandler:setMessage(MESSAGE_FAREWELL, "Goodbye adventurer!")
npcHandler:setMessage(MESSAGE_WALKAWAY, "Goodbye adventurer!")
npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, true)

-- npcType registering the npcConfig table
npcType:register(npcConfig)
