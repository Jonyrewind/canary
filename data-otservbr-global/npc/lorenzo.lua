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
	voices = {
		interval = 15000,
		chance = 10,
		{ text = "Drome fighters! You can trade your hard earned drome points here! Fighters from the old arena still visit me to exchange their hard earned badges! Earned in blood that is... mostly." },
	},
}

local arenaBadge = 23487
local potionOffers = {
	health = {
		{ size = "regular", item = 266, badges = 1 },
		{ size = "strong", item = 236, badges = 2 },
		{ size = "great", item = 239, badges = 4 },
		{ size = "ultimate", item = 7643, badges = 7 },
		{ size = "supreme", item = 23375, badges = 10 },
	},
	mana = {
		{ size = "regular", item = 268, badges = 1 },
		{ size = "strong", item = 237, badges = 2 },
		{ size = "great", item = 238, badges = 3 },
		{ size = "ultimate", item = 23373, badges = 7 },
	},
	spirit = {
		{ size = "great", item = 7642, badges = 4 },
		{ size = "ultimate", item = 23374, badges = 8 },
	},
}

local function exchangeBadges(player, offer)
	if player:getItemCount(arenaBadge) < offer.badges then
		return string.format("You need %d arena badge%s for that exchange.", offer.badges, offer.badges == 1 and "" or "s")
	end
	-- Keep the new stack intact so a failed payment can undo this exact delivery.
	local potions = Game.createItem(offer.item, 100)
	if not potions or player:addItemEx(potions, false, INDEX_WHEREEVER, FLAG_IGNOREAUTOSTACK) ~= RETURNVALUE_NOERROR then
		return "Please make room for a stack of 100 potions and check your capacity."
	end
	if not player:removeItem(arenaBadge, offer.badges) then
		potions:remove()
		return "I couldn't collect your arena badges."
	end
	return "Here are your 100 potions. Take care out there!"
end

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
	elseif word == "yes" and type(topic) == "table" then
		answer = exchangeBadges(player, topic)
	elseif word == "no" then
		handler:say("No problem, take your time!", npc, creature)
		handler:resetNpc(npc, player)
		handler:removeInteraction(npc, player)
		return true
	elseif word == "information" then
		answer = "I offer rewards for Drome {points} and {exchange} old {arena badges} for potions. Ask for a {trade} to see my Drome rewards, or about the old arena's {surprise cube}."
	elseif word == "badge" or word == "badges" or word == "arena badge" or word == "arena badges" then
		answer = "Old arena fighters earned badges for surviving ten waves. The number depended on the difficulty {level}. You have " .. player:getItemCount(arenaBadge) .. " arena badges with you. Ask for an {exchange} to see my potions."
	elseif word == "level" then
		answer = "The old arena had five difficulty levels. Finishing ten waves earned one badge per difficulty level, from one to five. Here in the Drome, you can ask me to {lower} your starting level."
	elseif word == "exchange" then
		answer = "I exchange old arena badges for potions in batches of 100. Would you like {health}, {mana} or {spirit} potions?"
	elseif potionOffers[word] then
		local sizes = {}
		for _, offer in ipairs(potionOffers[word]) do
			sizes[#sizes + 1] = string.format("{%s} (%d)", offer.size, offer.badges)
		end
		handler:setTopic(id, word)
		answer = "Which size of " .. word .. " potion? Badge prices for 100 are " .. table.concat(sizes, ", ") .. "."
	elseif word == "talk" then
		answer = "Well, I guess you'd like to know what I'm {doing} here."
	elseif word == "doing" or word == "job" then
		answer = "I specialised in trading potions in exchange for {arena badges}. My brothers and sisters used to do the same at the other arenas."
	elseif word == "surprise cube" then
		answer = "I used to give those out for badge exchanges. If you still have one, open it for a surprise! These days I offer a {drome cube} for 2500 Drome Points. Each one holds a Drome potion."
	elseif word == "lower" or word == "reduce" then
		handler:setTopic(id, 100)
		answer = "Your starting level is " .. D.value(player, D.keys.start) .. ". Lower it by five for free? {yes}"
	elseif word == "points" or word == "balance" then
		answer = "You have " .. D.value(player, D.keys.points) .. " Drome Points. Ask for a {trade} to see my rewards."
	elseif word == "trade" or word == "offers" or word == "rewards" or word == "shop" then
		local lines = { "Say the reward name or its number, then confirm with yes.\n" }
		for i, offer in ipairs(offers) do
			lines[#lines + 1] = string.format("%d. %s - %d", i, offer[1], offer[2])
		end
		player:showTextDialog(36827, table.concat(lines, "\n"))
		answer = "Tell me the name or number of your choice."
	elseif potionOffers[topic] then
		for _, offer in ipairs(potionOffers[topic]) do
			if word == offer.size then
				handler:setTopic(id, offer)
				answer = string.format("Exchange %d arena badge%s for 100 %s %s potions? {yes} or {no}?", offer.badges, offer.badges == 1 and "" or "s", word, topic)
				break
			end
		end
		if not answer then
			handler:setTopic(id, topic)
			answer = "Which size of {" .. topic .. "} potion would you like?"
		end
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

handler:setMessage(MESSAGE_GREET, "Hello, brave fighter! What can I do for you? Do you want {information}, to {exchange} something or to simply {talk}? Ask for a {trade} to spend Drome Points.")
handler:setMessage(MESSAGE_FAREWELL, "Take care and come back soon!")
handler:setCallback(CALLBACK_MESSAGE_DEFAULT, talk)
handler:addModule(FocusModule:new(), npcConfig.name, true, true, false)
npcType:register(npcConfig)
