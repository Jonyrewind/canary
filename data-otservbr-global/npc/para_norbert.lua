local internalNpcName = "Para Norbert"
local npcType = Game.createNpcType(internalNpcName)
local npcConfig = {}

npcConfig.name = internalNpcName
npcConfig.description = internalNpcName

npcConfig.health = 100
npcConfig.maxHealth = npcConfig.health
npcConfig.walkInterval = 2000
npcConfig.walkRadius = 0

npcConfig.outfit = {
	lookType = 130,
	lookHead = 6,
	lookBody = 79,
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
local storage = quest.storage
local function offer(player, id)
	return player:getItemCount(id) > 0 or player:addItem(id, 1, false)
end

local function report(player)
	local stage = quest.stage(player)
	if stage < 1 then
		if player:getLevel() < 250 or not player:isPremium() then
			return "Come back with premium status at level 250."
		end
		if offer(player, 32582) then
			quest.advance(player, 1)
			return "Ring this knell at Carlin cemetery, the Ghostlands shrine and Dark Cathedral. Grind a skull, distil a grave flower, mix the two and drink the potion."
		end
	elseif stage == 1 then
		offer(player, 32582)
		return "Ring the knell at all three sites and drink your potion. Use a skull on a wooden grinder and a grave flower on a distilling machine."
	elseif stage == 2 then
		return "Step into the sand beside me. Explore the third floor until you reach the barrier."
	elseif stage == 3 or stage == 4 then
		if player:getStorageValue(storage.Samples) < 20 then
			if offer(player, 32225) then
				quest.advance(player, 4)
				return "Walk on the yellow fungus. Use this scalpel on a fresh blister straight after it hurts you. Bring me twenty samples."
			end
		elseif offer(player, 32226) and player:removeItem(32197, 20) then
			quest.advance(player, 5)
			return "Use lost souls on your purifier. I need twenty successful purifications by your own hand."
		else
			return "Bring all twenty ulcer probes and make space for the purifier."
		end
	elseif stage == 5 then
		offer(player, 32226)
		if player:getStorageValue(storage.Purified) >= 20 and player:removeItem(32228, 20) then
			quest.advance(player, 6)
			return "The barrier has weakened. Defeat Brain Head and come back to me."
		end
		return "Purify twenty souls yourself and bring them here."
	elseif stage == 6 then
		return "Destroy Brain Head. The cerebellums keep it alive."
	elseif stage == 7 or stage == 8 then
		if not offer(player, 32582) then
			return "Make some space for a replacement knell."
		end
		quest.advance(player, 8)
		return "Ring the knell in Edron Vampire Crypt, Yalahar Cemetery Quarter and Shadow Tomb. Soak yarn from the south-east stump in ghostly water, weave a shroud downstairs and wear it east of Banuta."
	elseif stage == 9 then
		for _, key in ipairs({ storage.IrgixKilled, storage.UnazKilled, storage.VokKilled }) do
			if player:getStorageValue(key) < 1 then
				return "Defeat all three lost souls alone and save their skull coins."
			end
		end
		quest.advance(player, 10)
		return "Ask Spectulus in Edron about the Thaian. Keep three skull coins for the journey."
	elseif stage < 17 then
		offer(player, 32582)
		return "Spectulus and the Thaian hold the key to the next passage. Consult your quest log."
	elseif stage == 17 then
		return "Cross to Vengoth and defeat the three guardians of Zarganash. Beyond them lies the Pale Worm."
	elseif stage == 18 and player:getStorageValue(storage.PaleWormKilled) == 1 then
		player:addAchievement("Beyonder")
		quest.advance(player, 19)
		return "The dead are quiet again. You have earned the name Beyonder."
	elseif stage >= 19 then
		return "The passage to Zarganash remains open to you."
	end
	return "Make some space in your backpack and ask me again."
end

local function talk(npc, player, kind, message)
	if not npcHandler:checkInteraction(npc, player) then
		return false
	end
	if MsgContains(message, "yes") or MsgContains(message, "mission") or MsgContains(message, "report") or MsgContains(message, "help") then
		npcHandler:say(report(player), npc, player)
		return true
	end
	return false
end
npcHandler:setMessage(MESSAGE_GREET, "The sands are stirring, |PLAYERNAME|. Can you {help} me, or have you come to {report} on a {mission}?")

npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, talk)
npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, true)
npcType:register(npcConfig)
