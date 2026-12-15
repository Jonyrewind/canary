local internalNpcName = "The Thaian"
local npcType = Game.createNpcType(internalNpcName)
local npcConfig = {}

npcConfig.name = internalNpcName
npcConfig.description = internalNpcName

npcConfig.health = 100
npcConfig.maxHealth = npcConfig.health
npcConfig.walkInterval = 2000
npcConfig.walkRadius = 0

npcConfig.outfit = {
	lookType = 128,
	lookHead = 6,
	lookBody = 95,
	lookLegs = 93,
	lookFeet = 13,
	lookAddons = 0,
}

npcConfig.flags = {
	floorchange = false,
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

local quest = FeasterOfSouls
local function greet(npc, player)
	if quest.stage(player) >= 15 and quest.access(player, 15) then
		if not player:canFightBoss("Thaian") then
			npcHandler:setMessage(MESSAGE_GREET, "The mine is closed to you until your cooldown ends.")
			return true
		end
		if quest.stage(player) == 15 and player:getItemCount(32632) == 0 then
			npcHandler:setMessage(MESSAGE_GREET, "Bring me the raw eye. Ask what I {need} if you lost it.")
			return true
		end
		player:teleportTo(Position(33893, 31872, 8))
		return false
	end
	npcHandler:setMessage(MESSAGE_GREET, "Every visitor wants something. What do you {need}?")
	return true
end

local function talk(npc, player, kind, message)
	if not npcHandler:checkInteraction(npc, player) then
		return false
	end
	local id = player:getId()
	local stage = quest.stage(player)
	local function say(text, topic)
		npcHandler:setTopic(id, topic or 0)
		npcHandler:say(text, npc, player)
	end
	if stage < 11 then
		say("Go speak to Spectulus first.")
	elseif MsgContains(message, "need") then
		say("A favour for a favour. Do you accept?", 1)
	elseif MsgContains(message, "yes") and npcHandler:getTopic(id) == 1 then
		say("Will you pay the price?", 2)
	elseif MsgContains(message, "yes") and npcHandler:getTopic(id) == 2 then
		if stage == 11 then
			quest.advance(player, 12)
			say("Sound the knell in Kilmaresh Catacombs, under Ramoa and in the Lion's Rock sanctum. Bring three skull coins.")
		elseif stage == 12 then
			if quest.knellComplete(player, 12) and player:removeItem(32583, 3) then
				quest.advance(player, 13)
				say("Touch the sapphire west of here. Mine a hundred crystals and bring them straight back. Stray south and they vanish.")
			else
				say("All three bells must sound and I need three skull coins.")
			end
		elseif stage == 13 then
			if player:removeItem(32567, 100) then
				quest.advance(player, 14)
				say("Mine again until the crystals pull you through. Touch the deposit and show me what you find.")
			else
				say("I need a hundred luminescent crystals.")
			end
		elseif stage == 14 then
			if player:removeItem(32567, 50) then
				quest.resetMining(player)
			end
			say("Return to the mine and keep digging.")
		else
			say("Mine again to recover a missing eye.")
		end
	else
		return false
	end
	return true
end
npcHandler:setCallback(CALLBACK_GREET, greet)

npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, talk)
npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, true)
npcType:register(npcConfig)
