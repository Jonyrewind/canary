local npcName = "Onfroi"
local npcType = Game.createNpcType(npcName)
local counter = Position(32428, 32488, 5)
local upstairs = Position(32429, 32489, 2)
local closed = "Come to me during daytime, traveller. Unless you are in need of healing, these things can surely wait."

local function daytime()
	local minutes = getWorldTime()
	return minutes >= 360 and minutes < 1050
end

local npcConfig = {}
npcConfig.name = npcName
npcConfig.description = npcName
npcConfig.health = 100
npcConfig.maxHealth = 100
npcConfig.walkRadius = 0
npcConfig.outfit = { lookType = 130, lookHead = 0, lookBody = 95, lookLegs = 0, lookFeet = 0, lookAddons = 3 }
npcConfig.flags = { floorchange = false, profession = "trader" }
npcConfig.speechBubble = SPEECHBUBBLE_TRADE

local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)
local lastDay

local function atCounter(npc)
	return daytime() and npc:getPosition() == counter
end

npcType.onThink = function(npc, interval)
	local day = daytime()
	local destination = day and counter or upstairs
	if lastDay ~= day or npc:getPosition() ~= destination then
		if npc:getPosition() ~= destination and not npc:teleportTo(destination, true) then
			return
		end
		npc:setMasterPos(destination)
		npc:setName(day and npcName or "The Wizard")
		npc:setOutfit(day and npcConfig.outfit or { lookType = 99 })
		npc:setSpeechBubble(day and SPEECHBUBBLE_TRADE or SPEECHBUBBLE_NONE)
		lastDay = day
	end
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

npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, true)

npcHandler:setMessage(MESSAGE_GREET, "Welcome, traveller! Is it tea you're looking... oh, is it still morning? Anyway, browse my stock now.")
npcHandler:setMessage(MESSAGE_SENDTRADE, "Of course, traveller. Feel free to browse!")
npcHandler:setCallback(CALLBACK_ON_TRADE_REQUEST, function(npc, player)
	if atCounter(npc) then
		return true
	end
	npcHandler:say(closed, npc, player)
	return false
end)

for _, word in ipairs({ "runes", "stock", "magic" }) do
	keywordHandler:addKeyword({ word }, function(npc, player, message)
		return npcHandler:onTradeRequest(npc, player, message)
	end)
end

local replies = {
	name = "They call me TRAVELLER! Yehees! Oh, I mean, no - NO! They call me Onfroi. I am Onfroi, the wizard. Pleased to meet you, traveller!",
	job = "I am the local healer currently. Well, most of the time. I'm actually a well-known wizard, you might not know me, though.",
	wizard = "Oh yes, that's me, indeed!",
	healer = "If you are hurt my child, I will heal your wounds.",
	potions = "We offer health, spirit and mana potions in up to four sizes: normal, strong, great and ultimate. Ask me for a trade to see my offers.",
	bounac = "A fine place, I absolutely love it here. Time and space for all my experiments and I'm free to do as I please.",
	["john the carpenter"] = "John is not here, we had to send him out of town for medicine as even I couldn't treat his bite.",
	spectulus = "You know him? Spectulus is a very old friend of mine! We haven't seen in years now, however. I wonder how he's doing...!",
}
for word, reply in pairs(replies) do
	keywordHandler:addKeyword({ word }, StdModule.say, { npcHandler = npcHandler, text = reply }, function()
		return daytime()
	end)
end

keywordHandler:addKeyword({ "heal" }, StdModule.say, { npcHandler = npcHandler, text = "Let me heal your wounds." }, function(player)
	return player:getHealth() < 40
end, function(player)
	player:addHealth(40 - player:getHealth())
	player:getPosition():sendMagicEffect(CONST_ME_MAGIC_GREEN)
end)
keywordHandler:addKeyword({ "heal" }, StdModule.say, { npcHandler = npcHandler, text = "You look well, traveller." })

npcConfig.shop = {
	{ itemName = "empty potion flask", clientId = 283, sell = 5 },
	{ itemName = "empty potion flask", clientId = 284, sell = 5 },
	{ itemName = "empty potion flask", clientId = 285, sell = 5 },
	{ itemName = "great health potion", clientId = 239, buy = 225 },
	{ itemName = "great mana potion", clientId = 238, buy = 158 },
	{ itemName = "great spirit potion", clientId = 7642, buy = 254 },
	{ itemName = "health potion", clientId = 266, buy = 50 },
	{ itemName = "mana potion", clientId = 268, buy = 56 },
	{ itemName = "strong health potion", clientId = 236, buy = 115 },
	{ itemName = "strong mana potion", clientId = 237, buy = 108 },
	{ itemName = "ultimate health potion", clientId = 7643, buy = 379 },
	{ itemName = "ultimate mana potion", clientId = 23373, buy = 488 },
	{ itemName = "ultimate spirit potion", clientId = 23374, buy = 488 },
	{ itemName = "vial", clientId = 2874, sell = 5 },
	{ itemName = "spellwand", clientId = 651, sell = 299 },
	{ itemName = "avalanche rune", clientId = 3161, buy = 64 },
	{ itemName = "chameleon rune", clientId = 3178, buy = 210 },
	{ itemName = "convince creature rune", clientId = 3177, buy = 80 },
	{ itemName = "cure poison rune", clientId = 3153, buy = 65 },
	{ itemName = "destroy field rune", clientId = 3148, buy = 15 },
	{ itemName = "energy field rune", clientId = 3164, buy = 38 },
	{ itemName = "energy wall rune", clientId = 3166, buy = 85 },
	{ itemName = "explosion rune", clientId = 3200, buy = 31 },
	{ itemName = "fire bomb rune", clientId = 3192, buy = 147 },
	{ itemName = "fire field rune", clientId = 3188, buy = 28 },
	{ itemName = "fire wall rune", clientId = 3190, buy = 61 },
	{ itemName = "great fireball rune", clientId = 3191, buy = 64 },
	{ itemName = "heavy magic missile rune", clientId = 3198, buy = 12 },
	{ itemName = "intense healing rune", clientId = 3152, buy = 95 },
	{ itemName = "light magic missile rune", clientId = 3174, buy = 4 },
	{ itemName = "poison field rune", clientId = 3172, buy = 21 },
	{ itemName = "poison wall rune", clientId = 3176, buy = 52 },
	{ itemName = "sudden death rune", clientId = 3155, buy = 162 },
	{ itemName = "ultimate healing rune", clientId = 3160, buy = 175 },
	{ itemName = "hailstorm rod", clientId = 3067, buy = 15000 },
	{ itemName = "moonlight rod", clientId = 3070, buy = 1000 },
	{ itemName = "necrotic rod", clientId = 3069, buy = 5000 },
	{ itemName = "northwind rod", clientId = 8083, buy = 7500 },
	{ itemName = "snakebite rod", clientId = 3066, buy = 500 },
	{ itemName = "springsprout rod", clientId = 8084, buy = 18000 },
	{ itemName = "terra rod", clientId = 3065, buy = 10000 },
	{ itemName = "underworld rod", clientId = 8082, buy = 22000 },
	{ itemName = "wand of cosmic energy", clientId = 3073, buy = 10000 },
	{ itemName = "wand of decay", clientId = 3072, buy = 5000 },
	{ itemName = "wand of draconia", clientId = 8093, buy = 7500 },
	{ itemName = "wand of dragonbreath", clientId = 3075, buy = 1000 },
	{ itemName = "wand of inferno", clientId = 3071, buy = 15000 },
	{ itemName = "wand of starstorm", clientId = 8092, buy = 18000 },
	{ itemName = "wand of voodoo", clientId = 8094, buy = 22000 },
	{ itemName = "wand of vortex", clientId = 3074, buy = 500 },
	{ itemName = "animate dead rune", clientId = 3203, buy = 375 },
	{ itemName = "paralyze rune", clientId = 3165, buy = 700 },
	{ itemName = "stone shower rune", clientId = 3175, buy = 41 },
	{ itemName = "wild growth rune", clientId = 3156, buy = 160 },
}
-- On buy npc shop message
npcType.onBuyItem = function(npc, player, itemId, subType, amount, ignore, inBackpacks, totalCost)
	npc:sellItem(player, itemId, amount, subType, 0, ignore, inBackpacks)
end
-- On sell npc shop message
npcType.onSellItem = function(npc, player, itemId, subtype, amount, ignore, name, totalCost)
	player:sendTextMessage(MESSAGE_TRADE, string.format("Sold %ix %s for %i gold.", amount, name, totalCost))
end
-- On check npc shop message (look item)
npcType.onCheckItem = function(npc, player, clientId, subType) end

npcType:register(npcConfig)
