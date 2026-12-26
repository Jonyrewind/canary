local internalNpcName = "Guardian of the Deep Seas"
local npcType = Game.createNpcType(internalNpcName)
local npcConfig = {}

npcConfig.name = internalNpcName
npcConfig.description = internalNpcName

npcConfig.health = 100
npcConfig.maxHealth = npcConfig.health
npcConfig.walkInterval = 2000
npcConfig.walkRadius = 2

npcConfig.outfit = {
	lookType = 383,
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

local function claimReward(player)
	-- Assemble the payout off-map. A failed transfer leaves the whole reward available.
	local bag = Game.createItem(2853)
	if not bag then
		return "I couldn't pack your reward. Speak to me again."
	end
	for _, id in ipairs({ 16119, 16120, 16121, 3098 }) do
		if not bag:addItem(id, 1) then
			bag:remove()
			return "I couldn't pack your reward. Speak to me again."
		end
	end
	if player:addItemEx(bag, false) ~= RETURNVALUE_NOERROR then
		bag:remove()
		return "Make room in your pack for a small bag of salvage, then report back."
	end
	player:addAchievement("Snake Charmer")
	quest.advance(player, stage.complete)
	return "The current has settled. Take these three crystal shards and a ring of healing for your work."
end

local function report(player)
	local progress = quest.progress(player)
	if progress < stage.commissioned then
		return "The salvage line belongs to Mr Brandon. Ask him about a mission on the pier."
	elseif progress == stage.commissioned then
		quest.advance(player, stage.salvage)
		quest.markRoute(player)
		return "Loose metal ends up in the southern vault. Follow the marked passage southwest through the grounds and search the coins in the vault. Bring the ring back to Brandon."
	elseif progress == stage.salvage or progress == stage.ringFound then
		return "Brandon is waiting for his ring. Ask me for a {map} if you've lost your bearings."
	elseif progress == stage.west then
		return "Take the west portal. Listen at the cabin wall on the east edge of the wreck, then report back."
	elseif progress == stage.westSurveyed then
		quest.advance(player, stage.east)
		quest.markRoute(player)
		return "Two knocks. The hull is still on its mooring. Take the eastern portal and listen to the statue beside the landing."
	elseif progress == stage.east then
		return "Test the statue just southwest of the eastern landing. I need to know whether the water draws back there."
	elseif progress == stage.eastSurveyed then
		quest.advance(player, stage.north)
		quest.markRoute(player)
		return "That whistle tells me the return channel is clear. The northern portal is yours. Come back for a {mission} when the renegades arrive."
	elseif progress == stage.north then
		if not quest.renegadesActive() then
			return "All three hunting passages are open to you. The deep survey needs the strong currents that come with the renegade quaras."
		end
		if not player:addItem(quest.seaEarId, 1, false) then
			return "Make room in your pack for a sea ear, then speak to me again."
		end
		quest.advance(player, stage.listening)
		quest.markRoute(player)
		return "Listen again at the western wreck and eastern statue. For the third reading, descend through the vortex at the northern landing and find the marked coral. Your sea ear can mark the sites."
	elseif progress == stage.listening then
		return "Use the marked fixtures in any order while the renegades are here. Ask me for a {map} to see which readings you still need."
	elseif progress == stage.crossing then
		return "Descend one floor from this landing. The marked current southwest of us leads to three ledges. Choose east, north, then south to reach the anchor chamber."
	elseif progress == stage.chamber or progress == stage.balanced then
		return "Tune the three inner anchors, then touch the earth anchor on the west side. Your sea ear or my {map} will show what's left."
	elseif progress == stage.settled then
		return claimReward(player)
	end
	return "I can hear all three passages from here again. Thank you, diver."
end

npcHandler:setMessage(MESSAGE_GREET, "Welcome back to airless waters, |PLAYERNAME|. Have you a {mission} to report, or do you need a {map}?")
npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, function(npc, creature, talkType, message)
	if not npcHandler:checkInteraction(npc, creature) then
		return false
	end
	local player = Player(creature)
	local word = message:lower()
	local reply
	if word == "mission" or word == "ring" or word == "report" or word == "help" or word == "serpent" then
		reply = report(player)
	elseif word == "map" then
		quest.markRoute(player)
		reply = "Follow your map marks. Use the return portal at any landing to get back to the hub."
	elseif word == "status" or word == "sea serpent" or word == "change" then
		reply = quest.worldStatus()
	elseif word == "trade" then
		reply = "For salvage sales, speak to Alaistar in Rathleton."
	end
	if reply then
		npcHandler:say(reply, npc, creature)
	end
	return true
end)

npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, false)

-- npcType registering the npcConfig table
npcType:register(npcConfig)
