local internalNpcName = "Mr Brandon"
local npcType = Game.createNpcType(internalNpcName)
local npcConfig = {}

npcConfig.name = internalNpcName
npcConfig.description = internalNpcName

npcConfig.health = 100
npcConfig.maxHealth = npcConfig.health
npcConfig.walkInterval = 2000
npcConfig.walkRadius = 2

npcConfig.outfit = {
	lookType = 311,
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
npcConfig.speechBubble = SPEECHBUBBLE_NORMAL

npcConfig.voices = {
	interval = 15000,
	chance = 50,
	{ text = "<grumble> Maybe I should rearrange some warm currents to get rid of this horrible fog." },
	{ text = "All these treasures I cannot reach... what a pity." },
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

local quest = SeacrestGrounds
local stage = quest.stage

local function mission(player, message)
	local progress = quest.progress(player)
	local id = player:getId()
	if message == "yes" then
		if npcHandler:getTopic(id) ~= 1 then
			return
		end
		npcHandler:setTopic(id, 0)
		if progress < stage.commissioned and player:isPremium() then
			quest.advance(player, stage.commissioned)
			quest.markRoute(player)
			return "Take the vortex in the water behind me. Ask the Guardian about the {ring}. Bring a diving helmet if you have one."
		end
	elseif message == "no" then
		npcHandler:setTopic(id, 0)
		return "Another time, then."
	elseif message == "trade" or message == "helmet" then
		return "Captain Max in Liberty Bay sells diving helmets. Alaistar in Rathleton buys pearls and serpent scales."
	elseif message == "status" or message == "sea serpent" then
		return quest.worldStatus()
	elseif message == "map" then
		quest.markRoute(player)
		return "Check your map for your next stop. The entrance is the vortex north of me."
	elseif message ~= "assist" and message ~= "mission" and message ~= "ring" and message ~= "wedding ring" and message ~= "help" then
		return
	end
	if progress < stage.commissioned then
		if not player:isPremium() then
			return "This dive requires a premium account."
		end
		npcHandler:setTopic(id, 1)
		return "I lost my wedding band on the dive below this pier. Will you take the salvage line down and ask after it? {Yes}?"
	elseif progress == stage.ringFound then
		if not player:removeItem(quest.ringId, 1) and player:getStorageValue(quest.storage.RingTracing) ~= 1 then
			player:addMapMark(quest.shelf.pos, MAPMARK_FLAG, quest.shelf.label)
			return "If you've lost the band, look up its inscription in the salvage records on the stone shelf north of the Guardian. I know every nick on that ring."
		end
		quest.advance(player, stage.west)
		quest.markRoute(player)
		return "That's my band all right. You can take the western portal now. Test the marked cabin wall at the wreck and tell the Guardian what you hear."
	elseif progress < stage.ringFound then
		return "The Guardian knows where the divers laid their finds. Ask about the {ring} down there."
	end
	return "You've earned the western route. The Guardian coordinates the rest of the survey. Ask me for a {map} or the current {status}."
end

npcHandler:setMessage(MESSAGE_GREET, "Have you come about the dive, |PLAYERNAME|? I could use some {help} with a {ring}.")
npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, function(npc, creature, talkType, message)
	if not npcHandler:checkInteraction(npc, creature) then
		return false
	end
	local reply = mission(Player(creature), message:lower())
	if reply then
		npcHandler:say(reply, npc, creature)
	end
	return true
end)
npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, false)

-- npcType registering the npcConfig table
npcType:register(npcConfig)
