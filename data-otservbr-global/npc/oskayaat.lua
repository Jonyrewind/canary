local function registerNpc(config, onMessage)
	local name = config.name
	local npcType = Game.createNpcType(name)
	local keywordHandler = KeywordHandler:new()
	local npcHandler = NpcHandler:new(keywordHandler)

	config.description = name
	config.health = 100
	config.maxHealth = config.health
	config.walkInterval = 0
	config.walkRadius = 0
	config.flags.floorchange = false
	config.flags.pushable = false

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

	if config.shop then
		npcType.onBuyItem = function(npc, player, itemId, subType, amount, ignore, inBackpacks)
			npc:sellItem(player, itemId, amount, subType, 0, ignore, inBackpacks)
		end

		npcType.onSellItem = function(npc, player, itemId, subType, amount, ignore, itemName, totalCost)
			player:sendTextMessage(MESSAGE_TRADE, string.format("Sold %ix %s for %i gold.", amount, itemName, totalCost))
		end
	end

	if config.flags.profession == "banker" then
		npcHandler:setCallback(CALLBACK_GREET, NpcBankGreetCallback)
	end
	if onMessage then
		npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, function(npc, creature, type, message)
			local player = Player(creature)
			if not player or not npcHandler:checkInteraction(npc, creature) then
				return false
			end
			return onMessage(npc, creature, player, message, npcHandler)
		end)
	end

	npcHandler:setMessage(MESSAGE_GREET, config.greeting)
	npcHandler:addModule(FocusModule:new(), name, true, true, true)
	npcType:register(config)
end

registerNpc({
	name = "Gerib",
	outfit = { lookType = 134, lookHead = 58, lookBody = 68, lookLegs = 95, lookFeet = 77 },
	flags = { profession = "banker" },
	speechBubble = SPEECHBUBBLE_BANKER,
	greeting = "Welcome, |PLAYERNAME|. I can help with your {bank} account or {trade} you postal supplies.",
	shop = {
		{ itemName = "label", clientId = 3507, buy = 1 },
		{ itemName = "letter", clientId = 3505, buy = 8 },
		{ itemName = "parcel", clientId = 3503, buy = 15 },
	},
}, function(npc, creature, player, message, npcHandler)
	npc:parseBank(message, npc, creature, npcHandler)
	npc:parseGuildBank(message, npc, creature, player:getId(), npcHandler)
	npc:parseBankMessages(message, npc, creature, npcHandler)
	return true
end)

local kiruShop = {
	{ itemName = "amber", clientId = 32626, sell = 20000 },
	{ itemName = "amber with a bug", clientId = 32624, sell = 41000 },
	{ itemName = "amber with a dragonfly", clientId = 32625, sell = 56000 },
	{ itemName = "ancient coin", clientId = 24390, sell = 350 },
	{ itemName = "arrow", clientId = 3447, buy = 3 },
	{ itemName = "bar of gold", clientId = 14112, sell = 10000 },
	{ itemName = "black pearl", clientId = 3027, buy = 560, sell = 280 },
	{ itemName = "blue crystal shard", clientId = 16119, sell = 1500 },
	{ itemName = "blue crystal splinter", clientId = 16124, sell = 400 },
	{ itemName = "blue quiver", clientId = 35848, buy = 400 },
	{ itemName = "bolt", clientId = 3446, buy = 4 },
	{ itemName = "bounty talisman", clientId = 51978, buy = 5000 },
	{ itemName = "bow", clientId = 3350, buy = 400, sell = 100 },
	{ itemName = "bronze goblet", clientId = 5807, buy = 2000 },
	{ itemName = "brown crystal splinter", clientId = 16123, sell = 400 },
	{ itemName = "coral brooch", clientId = 24391, sell = 750 },
	{ itemName = "crossbow", clientId = 3349, buy = 500, sell = 120 },
	{ itemName = "crunor idol", clientId = 30055, sell = 30000 },
	{ itemName = "crystalline arrow", clientId = 15793, buy = 20 },
	{ itemName = "cyan crystal fragment", clientId = 16125, sell = 800 },
	{ itemName = "diamond", clientId = 32770, sell = 15000 },
	{ itemName = "diamond arrow", clientId = 35901, buy = 130 },
	{ itemName = "dragon figurine", clientId = 30053, sell = 45000 },
	{ itemName = "drill bolt", clientId = 16142, buy = 12 },
	{ itemName = "earth arrow", clientId = 774, buy = 5 },
	{ itemName = "eldritch crystal", clientId = 36835, sell = 48000 },
	{ itemName = "envenomed arrow", clientId = 16143, buy = 12 },
	{ itemName = "fiery tear", clientId = 39040, sell = 1070000 },
	{ itemName = "firestorm arrow", clientId = 53169, buy = 75 },
	{ itemName = "flaming arrow", clientId = 763, buy = 5 },
	{ itemName = "flash arrow", clientId = 761, buy = 5 },
	{ itemName = "froststorm arrow", clientId = 53171, buy = 75 },
	{ itemName = "gemmed figurine", clientId = 24392, sell = 3500 },
	{ itemName = "giant amethyst", clientId = 32622, sell = 60000 },
	{ itemName = "giant emerald", clientId = 30060, sell = 90000 },
	{ itemName = "giant ruby", clientId = 30059, sell = 70000 },
	{ itemName = "giant sapphire", clientId = 30061, sell = 50000 },
	{ itemName = "green giant shimmering pearl", clientId = 281, sell = 3000 },
	{ itemName = "brown giant shimmering pearl", clientId = 282, sell = 3000 },
	{ itemName = "giant topaz", clientId = 32623, sell = 80000 },
	{ itemName = "gold ingot", clientId = 9058, sell = 5000 },
	{ itemName = "gold nugget", clientId = 3040, sell = 850 },
	{ itemName = "golden amulet", clientId = 3013, buy = 6600 },
	{ itemName = "golden figurine", clientId = 5799, sell = 3000 },
	{ itemName = "golden goblet", clientId = 5805, buy = 5000 },
	{ itemName = "greater fragment", clientId = 46626, buy = 2250000, sell = 2500 },
	{ itemName = "greater guardian gem", clientId = 44604, sell = 10000 },
	{ itemName = "greater marksman gem", clientId = 44607, sell = 10000 },
	{ itemName = "greater mystic gem", clientId = 44613, sell = 10000 },
	{ itemName = "greater sage gem", clientId = 44610, sell = 10000 },
	{ itemName = "greater spiritualist gem", clientId = 49373, sell = 10000 },
	{ itemName = "green crystal fragment", clientId = 16127, sell = 800 },
	{ itemName = "green crystal shard", clientId = 16121, sell = 1500 },
	{ itemName = "green crystal splinter", clientId = 16122, sell = 400 },
	{ itemName = "guardian gem", clientId = 44603, sell = 5000 },
	{ itemName = "hexagonal ruby", clientId = 30180, sell = 30000 },
	{ itemName = "lesser fragment", clientId = 46625, buy = 750000, sell = 500 },
	{ itemName = "lesser guardian gem", clientId = 44602, sell = 2500 },
	{ itemName = "lesser marksman gem", clientId = 44605, sell = 2500 },
	{ itemName = "lesser mystic gem", clientId = 44611, sell = 2500 },
	{ itemName = "lesser sage gem", clientId = 44608, sell = 2500 },
	{ itemName = "lesser spiritualist gem", clientId = 49371, sell = 2500 },
	{ itemName = "lion figurine", clientId = 33781, sell = 10000 },
	{ itemName = "marksman gem", clientId = 44606, sell = 5000 },
	{ itemName = "moonstone", clientId = 32771, sell = 13000 },
	{ itemName = "mystic gem", clientId = 44612, sell = 5000 },
	{ itemName = "onyx arrow", clientId = 7365, buy = 7 },
	{ itemName = "onyx chip", clientId = 22193, sell = 500 },
	{ itemName = "opal", clientId = 22194, sell = 500 },
	{ itemName = "ornate locket", clientId = 30056, sell = 18000 },
	{ itemName = "piercing bolt", clientId = 7363, buy = 5 },
	{ itemName = "power bolt", clientId = 3450, buy = 7 },
	{ itemName = "prismatic bolt", clientId = 16141, buy = 20 },
	{ itemName = "prismatic quartz", clientId = 24962, sell = 450 },
	{ itemName = "quiver", clientId = 35562, buy = 400 },
	{ itemName = "rainbow quartz", clientId = 25737, sell = 500 },
	{ itemName = "red crystal fragment", clientId = 16126, sell = 800 },
	{ itemName = "red quiver", clientId = 35849, buy = 400 },
	{ itemName = "refined bow", clientId = 51760, buy = 600 },
	{ itemName = "royal almandine", clientId = 39038, sell = 460000 },
	{ itemName = "royal spear", clientId = 7378, buy = 15 },
	{ itemName = "ruby necklace", clientId = 3016, buy = 3560 },
	{ itemName = "sage gem", clientId = 44609, sell = 5000 },
	{ itemName = "shatterstorm arrow", clientId = 53168, buy = 45 },
	{ itemName = "shiver arrow", clientId = 762, buy = 5 },
	{ itemName = "silver goblet", clientId = 5806, buy = 3000 },
	{ itemName = "skull coin", clientId = 32583, sell = 12000 },
	{ itemName = "small amethyst", clientId = 3033, buy = 400, sell = 200 },
	{ itemName = "small diamond", clientId = 3028, buy = 600, sell = 300 },
	{ itemName = "small emerald", clientId = 3032, buy = 500, sell = 250 },
	{ itemName = "small enchanted amethyst", clientId = 678, sell = 200 },
	{ itemName = "small enchanted emerald", clientId = 677, sell = 250 },
	{ itemName = "small enchanted ruby", clientId = 676, sell = 250 },
	{ itemName = "small enchanted sapphire", clientId = 675, sell = 250 },
	{ itemName = "small ruby", clientId = 3030, buy = 500, sell = 250 },
	{ itemName = "small sapphire", clientId = 3029, buy = 500, sell = 250 },
	{ itemName = "small topaz", clientId = 9057, sell = 200 },
	{ itemName = "sniper arrow", clientId = 7364, buy = 5 },
	{ itemName = "spear", clientId = 3277, buy = 9, sell = 3 },
	{ itemName = "spectral bolt", clientId = 35902, buy = 70 },
	{ itemName = "spiritualist gem", clientId = 49372, sell = 5000 },
	{ itemName = "tarsal arrow", clientId = 14251, buy = 6 },
	{ itemName = "terrastorm arrow", clientId = 53170, buy = 75 },
	{ itemName = "throwing star", clientId = 3287, buy = 42 },
	{ itemName = "thunderstorm arrow", clientId = 53172, buy = 75 },
	{ itemName = "tiger eye", clientId = 24961, sell = 350 },
	{ itemName = "torch", clientId = 2920, buy = 2 },
	{ itemName = "unicorn figurine", clientId = 30054, sell = 50000 },
	{ itemName = "violet crystal shard", clientId = 16120, sell = 1500 },
	{ itemName = "vortex bolt", clientId = 14252, buy = 6 },
	{ itemName = "watermelon tourmaline", clientId = 33779, sell = 30000 },
	{ itemName = "watermelon tourmaline", clientId = 33780, sell = 230000 },
	{ itemName = "wedding ring", clientId = 3004, buy = 990, sell = 100 },
	{ itemName = "white gem", clientId = 32769, sell = 12000 },
	{ itemName = "white pearl", clientId = 3026, buy = 320, sell = 160 },
	{ itemName = "white silk flower", clientId = 34008, sell = 9000 },
}

registerNpc({
	name = "Kiru",
	outfit = { lookType = 129, lookHead = 78, lookBody = 88, lookLegs = 79, lookFeet = 114, lookAddons = 2 },
	flags = { profession = "trader" },
	speechBubble = SPEECHBUBBLE_TRADE,
	greeting = "Looking for a bow or more ammunition, |PLAYERNAME|? Ask me to {trade}.",
	shop = kiruShop,
})

local tamruShop = {
	{ itemName = "basket", clientId = 2855, buy = 6 },
	{ itemName = "bottle", clientId = 2875, buy = 3 },
	{ itemName = "bucket", clientId = 2873, buy = 4 },
	{ itemName = "candlestick", clientId = 2917, buy = 2 },
	{ itemName = "closed pocket sundial", clientId = 43888, sell = 5000 },
	{ itemName = "closed trap", clientId = 3481, buy = 280, sell = 75 },
	{ itemName = "crowbar", clientId = 3304, buy = 260, sell = 50 },
	{ itemName = "crusher", clientId = 46627, buy = 500 },
	{ itemName = "fishing rod", clientId = 3483, buy = 150, sell = 40 },
	{ itemName = "golden sun coin", clientId = 43734, sell = 11000 },
	{ itemName = "golden tiger coin", clientId = 43735, sell = 11000 },
	{ itemName = "hand auger", clientId = 31334, buy = 25 },
	{ itemName = "candelabrum", clientId = 2912, buy = 8 },
	{ itemName = "machete", clientId = 3308, buy = 35, sell = 6 },
	{ itemName = "moon compass", clientId = 43739, sell = 5000 },
	{ itemName = "moon pin", clientId = 43736, sell = 18000 },
	{ itemName = "net", clientId = 12186, buy = 50 },
	{ itemName = "net", clientId = 31489, buy = 50 },
	{ itemName = "pick", clientId = 3456, buy = 50, sell = 15 },
	{ itemName = "present", clientId = 2856, buy = 10 },
	{ itemName = "rope", clientId = 3003, buy = 50, sell = 15 },
	{ itemName = "scythe", clientId = 3453, buy = 50, sell = 10 },
	{ itemName = "shovel", clientId = 3457, buy = 50, sell = 8 },
	{ itemName = "silver foxmouse coin", clientId = 43733, sell = 11000 },
	{ itemName = "silver moon coin", clientId = 43732, sell = 11000 },
	{ itemName = "sun brooch", clientId = 43737, sell = 18000 },
	{ itemName = "torch", clientId = 2920, buy = 2 },
	{ itemName = "watch", clientId = 2906, buy = 20, sell = 6 },
	{ itemName = "werecrocodile tongue", clientId = 43729, sell = 570 },
	{ itemName = "werepanther claw", clientId = 43731, sell = 280 },
	{ itemName = "weretiger tooth", clientId = 43730, sell = 490 },
	{ itemName = "wooden hammer", clientId = 3459, sell = 15 },
	{ itemName = "worm", clientId = 3492, buy = 1 },
}

registerNpc({
	name = "Tamru",
	outfit = { lookType = 146, lookHead = 76, lookBody = 0, lookLegs = 114, lookFeet = 113 },
	flags = { profession = "trader" },
	speechBubble = SPEECHBUBBLE_TRADE,
	greeting = "Hello, |PLAYERNAME|. I {trade} tools and buy curios from around the island.",
	shop = tamruShop,
})

local yergaShop = {
	{ itemName = "animate dead rune", clientId = 3203, buy = 375 },
	{ itemName = "avalanche rune", clientId = 3161, buy = 64 },
	{ itemName = "blank rune", clientId = 3147, buy = 20 },
	{ itemName = "chameleon rune", clientId = 3178, buy = 210 },
	{ itemName = "convince creature rune", clientId = 3177, buy = 80 },
	{ itemName = "cure poison rune", clientId = 3153, buy = 65 },
	{ itemName = "destroy field rune", clientId = 3148, buy = 15 },
	{ itemName = "disintegrate rune", clientId = 3197, buy = 26 },
	{ itemName = "distilled superior mana potion", clientId = 53163, buy = 381 },
	{ itemName = "distilled ultimate mana potion", clientId = 53164, buy = 732 },
	{ itemName = "durable exercise rod", clientId = 35283, buy = 1562500 },
	{ itemName = "durable exercise wand", clientId = 35284, buy = 1562500 },
	{ itemName = "empty potion flask", clientId = 283, sell = 5 },
	{ itemName = "empty potion flask", clientId = 285, sell = 5 },
	{ itemName = "empty potion flask", clientId = 284, sell = 5 },
	{ itemName = "energy bomb rune", clientId = 3149, buy = 203 },
	{ itemName = "energy field rune", clientId = 3164, buy = 38 },
	{ itemName = "energy wall rune", clientId = 3166, buy = 85 },
	{ itemName = "exercise rod", clientId = 28556, buy = 434028 },
	{ itemName = "exercise wand", clientId = 28557, buy = 434028 },
	{ itemName = "explosion rune", clientId = 3200, buy = 31 },
	{ itemName = "fire bomb rune", clientId = 3192, buy = 147 },
	{ itemName = "fire field rune", clientId = 3188, buy = 28 },
	{ itemName = "fire wall rune", clientId = 3190, buy = 61 },
	{ itemName = "fireball rune", clientId = 3189, buy = 30 },
	{ itemName = "great fireball rune", clientId = 3191, buy = 64 },
	{ itemName = "great health potion", clientId = 239, buy = 225 },
	{ itemName = "great mana potion", clientId = 238, buy = 158 },
	{ itemName = "great spirit potion", clientId = 7642, buy = 254 },
	{ itemName = "hailstorm rod", clientId = 3067, buy = 15000 },
	{ itemName = "health potion", clientId = 266, buy = 50 },
	{ itemName = "heavy magic missile rune", clientId = 3198, buy = 12 },
	{ itemName = "holy missile rune", clientId = 3182, buy = 16 },
	{ itemName = "icicle rune", clientId = 3158, buy = 30 },
	{ itemName = "intense healing rune", clientId = 3152, buy = 95 },
	{ itemName = "lasting exercise rod", clientId = 35289, buy = 12500000 },
	{ itemName = "lasting exercise wand", clientId = 35290, buy = 12500000 },
	{ itemName = "light magic missile rune", clientId = 3174, buy = 4 },
	{ itemName = "magic wall rune", clientId = 3180, buy = 116 },
	{ itemName = "mana potion", clientId = 268, buy = 56 },
	{ itemName = "moonlight rod", clientId = 3070, buy = 1000 },
	{ itemName = "necrotic rod", clientId = 3069, buy = 5000 },
	{ itemName = "northwind rod", clientId = 8083, buy = 7500 },
	{ itemName = "paralyse rune", clientId = 3165, buy = 700 },
	{ itemName = "poison bomb rune", clientId = 3173, buy = 85 },
	{ itemName = "poison field rune", clientId = 3172, buy = 21 },
	{ itemName = "poison wall rune", clientId = 3176, buy = 52 },
	{ itemName = "snakebite rod", clientId = 3066, buy = 500 },
	{ itemName = "soulfire rune", clientId = 3195, buy = 46 },
	{ itemName = "spellwand", clientId = 651, sell = 299 },
	{ itemName = "springsprout rod", clientId = 8084, buy = 18000 },
	{ itemName = "stalagmite rune", clientId = 3179, buy = 12 },
	{ itemName = "stone shower rune", clientId = 3175, buy = 41 },
	{ itemName = "strong health potion", clientId = 236, buy = 115 },
	{ itemName = "strong mana potion", clientId = 237, buy = 108 },
	{ itemName = "sudden death rune", clientId = 3155, buy = 162 },
	{ itemName = "superior mana potion", clientId = 53162, buy = 254 },
	{ itemName = "supreme health potion", clientId = 23375, buy = 650 },
	{ itemName = "terra rod", clientId = 3065, buy = 10000 },
	{ itemName = "thunderstorm rune", clientId = 3202, buy = 52 },
	{ itemName = "ultimate healing rune", clientId = 3160, buy = 175 },
	{ itemName = "ultimate health potion", clientId = 7643, buy = 379 },
	{ itemName = "ultimate mana potion", clientId = 23373, buy = 488 },
	{ itemName = "ultimate spirit potion", clientId = 23374, buy = 488 },
	{ itemName = "underworld rod", clientId = 8082, buy = 22000 },
	{ itemName = "vial", clientId = 2874, sell = 5 },
	{ itemName = "wand of cosmic energy", clientId = 3073, buy = 10000 },
	{ itemName = "wand of decay", clientId = 3072, buy = 5000 },
	{ itemName = "wand of draconia", clientId = 8093, buy = 7500 },
	{ itemName = "wand of dragonbreath", clientId = 3075, buy = 1000 },
	{ itemName = "wand of inferno", clientId = 3071, buy = 15000 },
	{ itemName = "wand of starstorm", clientId = 8092, buy = 18000 },
	{ itemName = "wand of voodoo", clientId = 8094, buy = 22000 },
	{ itemName = "wand of vortex", clientId = 3074, buy = 500 },
	{ itemName = "wild growth rune", clientId = 3156, buy = 160 },
}

registerNpc({
	name = "Yerga",
	outfit = { lookType = 141, lookHead = 97, lookBody = 115, lookLegs = 77, lookFeet = 95 },
	flags = { profession = "trader" },
	speechBubble = SPEECHBUBBLE_TRADE,
	greeting = "Welcome, |PLAYERNAME|. I have runes, potions, rods and wands for {trade}.",
	shop = yergaShop,
})

registerNpc({
	name = "Niral",
	outfit = { lookType = 1648, lookHead = 94, lookBody = 95, lookLegs = 86, lookFeet = 81, lookAddons = 1 },
	flags = { profession = "normal" },
	speechBubble = SPEECHBUBBLE_QUEST,
	greeting = "Welcome to the temple, |PLAYERNAME|. Have you heard about the {foxmouse} near the beacon?",
}, function(npc, creature, player, message, npcHandler)
	if not MsgContains(message, "foxmouse") and not MsgContains(message, "toy ball") then
		return false
	end

	local storage = Storage.Quest.U13_20.Oskayaat.ToyBallReceived
	if player:hasMount(218) then
		npcHandler:say("You have already earned the foxmouse's trust.", npc, creature)
	elseif player:getStorageValue(storage) == 1 then
		npcHandler:say("Take the toy ball to the crack by the southern beacon. A foxmouse can sense the curse, even when you look yourself.", npc, creature)
	elseif player:addItem(43901, 1, false) then
		player:setStorageValue(storage, 1)
		npcHandler:say("Take this toy ball to the crack by the southern beacon. Use a purple nightshade blossom first if you are cursed.", npc, creature)
	else
		npcHandler:say("Make some room in your backpack and ask me again.", npc, creature)
	end
	return true
end)
