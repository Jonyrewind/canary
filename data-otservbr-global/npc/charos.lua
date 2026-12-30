local internalNpcName = "Charos"
local npcType = Game.createNpcType(internalNpcName)
local npcConfig = {}

npcConfig.name = internalNpcName
npcConfig.description = internalNpcName

npcConfig.health = 100
npcConfig.maxHealth = npcConfig.health
npcConfig.walkInterval = 0
npcConfig.walkRadius = 2

npcConfig.outfit = {
	lookType = 133,
	lookHead = 60,
	lookBody = 94,
	lookLegs = 114,
	lookFeet = 115,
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

local config = {
	towns = {
		["venore"] = TOWNS_LIST.VENORE,
		["thais"] = TOWNS_LIST.THAIS,
		["kazordoon"] = TOWNS_LIST.KAZORDOON,
		["carlin"] = TOWNS_LIST.CARLIN,
		["ab'dendriel"] = TOWNS_LIST.AB_DENDRIEL,
		["liberty bay"] = TOWNS_LIST.LIBERTY_BAY,
		["port hope"] = TOWNS_LIST.PORT_HOPE,
		["ankrahmun"] = TOWNS_LIST.ANKRAHMUN,
		["darashia"] = TOWNS_LIST.DARASHIA,
		["edron"] = TOWNS_LIST.EDRON,
	},
}

local discovery = Storage.Quest.U11_80.MeasuringTibia
local claimed = Storage.Quest.U11_80.DiscovererOutfits.Claimed
local rewards = {
	{ areas = 10, word = "ten", addon = 0, name = "Discoverer outfit", achievement = 470 },
	{ areas = 15, word = "fifteen", addon = 1, name = "first addon" },
	{ areas = 20, word = "twenty", addon = 2, name = "second addon", achievement = 539 },
}

local function claimReward(player, reward)
	local count = math.max(0, player:getStorageValue(discovery.Areas))
	if count < reward.areas then
		return string.format("You have fully discovered %d areas. You need %d for the %s.", count, reward.areas, reward.name)
	end
	local previous = player:getStorageValue(claimed)
	if previous >= reward.areas then
		return "You have already received that reward."
	end

	-- A discoverer who comes here late can collect all earned tiers in one visit.
	for _, tier in ipairs(rewards) do
		if tier.areas > reward.areas then
			break
		end
		for _, lookType in ipairs({ 1094, 1095 }) do
			if not player:hasOutfit(lookType, tier.addon, true) then
				if tier.addon == 0 then
					player:addOutfit(lookType)
				else
					player:addOutfitAddon(lookType, tier.addon)
				end
				if not player:hasOutfit(lookType, tier.addon, true) then
					return "I couldn't give you the " .. tier.name .. ". Please try again."
				end
			end
		end
		if tier.achievement and not player:hasAchievement(tier.achievement) and not player:addAchievement(tier.achievement) then
			return "I couldn't record your achievement. Please try again."
		end
		if previous < tier.areas then
			player:setStorageValue(claimed, tier.areas)
		end
	end
	return "Very good! You gained the " .. reward.name .. "."
end

local function greetCallback(npc, creature)
	local player = Player(creature)

	if player:getStorageValue(Storage.Quest.U9_80.AdventurersGuild.CharosTrav) > 6 then
		npcHandler:setMessage(MESSAGE_GREET, "Hello friend! Your travelling attunements are used up, but I can still tell you about {discovering} the world and the Discoverer {outfit}.")
	else
		npcHandler:setMessage(
			MESSAGE_GREET,
			"Hello young friend! I can attune you to a city of your choice. \z
		If you step to the teleporter here you will not appear in the city you came from as usual, \z
		but the city of your choice. Is it what you wish?"
		)
	end
	return true
end

local function creatureSayCallback(npc, creature, type, message)
	local player = Player(creature)
	local playerId = player:getId()

	if not npcHandler:checkInteraction(npc, creature) then
		return false
	end

	local topic = npcHandler:getTopic(playerId) or 0
	if MsgContains(message, "outfit") then
		npcHandler:say("Are you interested in wearing our Discoverer outfit?", npc, creature)
		npcHandler:setTopic(playerId, 2)
	elseif topic == 2 and MsgContains(message, "yes") then
		npcHandler:say("Fully discover ten areas for the outfit, fifteen for the first addon and twenty for the second. Would you like to claim a reward?", npc, creature)
		npcHandler:setTopic(playerId, 3)
	elseif topic == 3 and MsgContains(message, "yes") then
		npcHandler:say("How many areas have you fully discovered so far: {ten}, {fifteen} or {twenty}?", npc, creature)
		npcHandler:setTopic(playerId, 4)
	elseif topic == 4 then
		for _, reward in ipairs(rewards) do
			if MsgContains(message, reward.word) or message == tostring(reward.areas) then
				npcHandler:say(claimReward(player, reward), npc, creature)
				npcHandler:setTopic(playerId, 0)
				return true
			end
		end
		npcHandler:say("Please choose {ten}, {fifteen} or {twenty}.", npc, creature)
	elseif topic >= 2 then
		npcHandler:setTopic(playerId, 0)
		npcHandler:say("Come back whenever you are ready.", npc, creature)
	elseif player:getStorageValue(Storage.Quest.U9_80.AdventurersGuild.CharosTrav) > 6 then
		npcHandler:say("Ask me about the Discoverer {outfit}.", npc, creature)
	elseif topic == 0 then
		if MsgContains(message, "yes") then
			npcHandler:say("Fine. You have " .. -player:getStorageValue(Storage.Quest.U9_80.AdventurersGuild.CharosTrav) + 7 .. " \z
			attunements left. What is the new city of your choice? Thais, Carlin, Ab'Dendriel, Kazordoon, Venore, \z
			Ankrahmun, Edron, Darashia, Liberty Bay or Port Hope?", npc, creature)
			npcHandler:setTopic(playerId, 1)
		end
	elseif topic == 1 then
		local cityTable = config.towns[message:lower()]
		if cityTable then
			player:setStorageValue(Storage.Quest.U9_80.AdventurersGuild.CharosTrav, player:getStorageValue(Storage.Quest.U9_80.AdventurersGuild.CharosTrav) + 1)
			player:setStorageValue(Storage.Quest.U9_80.AdventurersGuild.Stone, cityTable)
			npcHandler:say("Goodbye traveler!", npc, creature)
		else
			npcHandler:say("Sorry, I don't know about this place.", npc, creature)
		end
	end
	return true
end

npcHandler:setCallback(CALLBACK_SET_INTERACTION, onAddFocus)
npcHandler:setCallback(CALLBACK_REMOVE_INTERACTION, onReleaseFocus)
npcHandler:setCallback(CALLBACK_GREET, greetCallback)
npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
-- Dialogue keywords the NPC answers on the official server
keywordHandler:addKeyword({ "anything else" }, StdModule.say, { npcHandler = npcHandler, text = "Sorry, I don't know about this place." })
keywordHandler:addKeyword({ "first dragon" }, StdModule.say, { npcHandler = npcHandler, text = "I heard he now lives at the dragon cemetery." })
keywordHandler:addKeyword({ "discovering" }, StdModule.say, {
	npcHandler = npcHandler,
	text = "We are currently working on a huge and very ambitious project: We try to chart the world of Tibia! I know what you might think: Are there so many undiscovered places on this world? And the answer is: Yes! ... There are many secret, hidden or hardly accessible places and sites. We want to create a detailed and accurate map of our world - and we are searching for assistance concerning this project. ... So, if you want to discover Tibia's secrets, go out and discover our world, step by step and area by area. If you contribute to this project to a certain extent, you can gain the right to wear our Discoverer outfit.",
})
keywordHandler:addKeyword({ "service" }, StdModule.say, { npcHandler = npcHandler, text = "I can attune you to a city of your choice. If you step to the teleporter here you will not appear in the city you came from as usual, but the city of your choice. Is it what you wish?" })
keywordHandler:addKeyword({ "area" }, StdModule.say, { npcHandler = npcHandler, text = "As an area we regard larger regions surrounding - for example - the big cities of Tibia. The Kazordoon mountains would be such an area as well as the Venorean swamps or the island of Oramond." })
keywordHandler:addKeyword({ "map" }, StdModule.say, {
	npcHandler = npcHandler,
	text = "We are currently working on a huge and very ambitious project: We try to chart the world of Tibia! I know what you might think: Are there so many undiscovered places on this world? And the answer is: Yes! ... There are many secret, hidden or hardly accessible places and sites. We want to create a detailed and accurate map of our world - and we are searching for assistance concerning this project. ... So, if you want to discover Tibia's secrets, go out and discover our world, step by step and area by area. If you contribute to this project to a certain extent, you can gain the right to wear our Discoverer outfit.",
})

npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, true)

-- npcType registering the npcConfig table
npcType:register(npcConfig)
