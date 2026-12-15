local npcType = Game.createNpcType("Lorenzo")
local npcConfig = {
	name = "Lorenzo",
	description = "Lorenzo",
	health = 100,
	maxHealth = 100,
	walkInterval = 0,
	walkRadius = 0,
	outfit = { lookType = 130, lookHead = 57, lookBody = 95, lookLegs = 87, lookFeet = 76 },
	flags = { floorchange = false, profession = "trader" },
	speechBubble = SPEECHBUBBLE_TRADE,
}

local offers = {
	{ "arena badge replica", 250, 36833 },
	{ "brown pit demon", 400, 23489 },
	{ "green pit demon", 750, 23490 },
	{ "blue pit demon", 1500, 23491 },
	{ "black pit demon", 3000, 23492 },
	{ "red pit demon", 6000, 23493 },
	{ "drome cube", 2500, 36827 },
	{ "ogre rowdy doll", 2500, 32944 },
	{ "retching horror doll", 2500, 32945 },
	{ "murmillion plushie", 2500, 36865 },
	{ "scissorion plushie", 2500, 36866 },
	{ "hoodinion plushie", 2500, 36867 },
	{ "mearidion plushie", 2500, 36868 },
	{ "domestikion plushie", 2500, 36869 },
	{ "tournament accolade", 5000, 31470 },
	{ "sublime tournament accolade", 5000, 31472 },
	{ "phant", 8000, mount = 182 },
	{ "lion of war", 12500, outfit = true },
}

local function purchase(player, offer)
	local D = Tibiadrome
	local points = D.value(player, D.keys.points)
	if points < offer[2] then
		return "You have only " .. points .. " Drome Points."
	end
	if offer.mount then
		if not player:isPremium() then
			return "You need premium status for the Phant."
		end
		if player:hasMount(offer.mount) or not player:addMount(offer.mount) then
			return "I cannot grant that mount again."
		end
		player:addAchievement("Phantastic!")
	elseif offer.outfit then
		if player:hasOutfit(1206, 3) or player:hasOutfit(1207, 3) then
			return "You already own the complete Lion of War outfit."
		end
		player:addOutfit(1206, 3)
		player:addOutfit(1207, 3)
	elseif not player:addItem(offer[3], 1, false) then
		return "Please make room in your backpack and check your capacity."
	end
	player:setStorageValue(D.keys.points, points - offer[2])
	return string.format("Enjoy your %s! You have %d Drome Points left.", offer[1], points - offer[2])
end

local handler = NpcHandler:new(KeywordHandler:new())
npcType.onThink = function(npc, interval)
	handler:onThink(npc, interval)
end
npcType.onAppear = function(npc, creature)
	handler:onAppear(npc, creature)
end
npcType.onDisappear = function(npc, creature)
	handler:onDisappear(npc, creature)
end
npcType.onMove = function(npc, creature, fromPosition, toPosition)
	handler:onMove(npc, creature, fromPosition, toPosition)
end
npcType.onSay = function(npc, creature, kind, message)
	handler:onSay(npc, creature, kind, message)
end
npcType.onCloseChannel = function(npc, creature)
	handler:onCloseChannel(npc, creature)
end

local function talk(npc, creature, kind, message)
	local player = Player(creature)
	if not player or not handler:checkInteraction(npc, creature) then
		return false
	end
	local D = Tibiadrome
	local id = player:getId()
	local topic = handler:getTopic(id)
	handler:setTopic(id, 0)
	local word = message:lower():gsub("^buy ", "")
	local answer
	if word == "yes" and topic == 100 then
		local start = math.max(0, D.value(player, D.keys.start) - 5)
		player:setStorageValue(D.keys.start, start)
		answer = "Your starting level is now " .. start .. ". Ask me to {lower} it again if you wish."
	elseif word == "yes" and offers[topic] then
		answer = purchase(player, offers[topic])
	elseif word == "lower" or word == "reduce" or word == "level" then
		handler:setTopic(id, 100)
		answer = "Your starting level is " .. D.value(player, D.keys.start) .. ". Lower it by five for free? {yes}"
	elseif word == "points" or word == "balance" then
		answer = "You have " .. D.value(player, D.keys.points) .. " Drome Points. Ask for a {trade} to see my rewards."
	elseif word == "trade" or word == "rewards" or word == "shop" then
		local lines = { "Say the reward name or its number, then confirm with yes.\n" }
		for i, offer in ipairs(offers) do
			lines[#lines + 1] = string.format("%d. %s - %d", i, offer[1], offer[2])
		end
		player:showTextDialog(36827, table.concat(lines, "\n"))
		answer = "Tell me the name or number of your choice."
	else
		for i, offer in ipairs(offers) do
			if word == offer[1] or word == tostring(i) then
				handler:setTopic(id, i)
				answer = string.format("Buy %s for %d Drome Points? {yes}", offer[1], offer[2])
				break
			end
		end
	end
	if answer then
		handler:say(answer, npc, creature)
	end
	return true
end

handler:setMessage(MESSAGE_GREET, "Welcome to the Tibiadrome, |PLAYERNAME|. Ask for a {trade}, check your {points}, or {lower} your starting level.")
handler:setCallback(CALLBACK_MESSAGE_DEFAULT, talk)
handler:addModule(FocusModule:new(), npcConfig.name, true, true, true)
npcType:register(npcConfig)
