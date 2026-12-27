local function register(name, spec)
	local boss = spec.boss
	local stationary = spec.speed == 0
	local element = spec.element or COMBAT_DEATHDAMAGE
	local effect = spec.effect or CONST_ME_MORTAREA
	Game.createMonsterType(name):register({
		description = boss and name or "a " .. name:lower(),
		outfit = spec.outfit,
		experience = spec.experience or 0,
		bosstiary = boss,
		voices = spec.voices,
		raceId = spec.raceId,
		Bestiary = spec.bestiary,
		summon = spec.summon,
		health = spec.health,
		maxHealth = spec.health,
		speed = spec.speed or 210,
		corpse = spec.corpse or 0,
		race = spec.race or "blood",
		changeTarget = { interval = 4000, chance = 10 },
		strategiesTarget = { nearest = 80, damage = 20 },
		flags = {
			attackable = spec.attackable ~= false,
			hostile = true,
			illusionable = false,
			convinceable = false,
			pushable = false,
			canPushItems = not stationary,
			canPushCreatures = not stationary,
			rewardBoss = spec.rewardBoss or false,
			staticAttackChance = 90,
			targetDistance = 1,
			runHealth = 0,
			canWalkOnPoison = true,
			canWalkOnFire = true,
			canWalkOnEnergy = true,
		},
		defenses = { defense = spec.armor or 30, armor = spec.armor or 30, mitigation = spec.mitigation },
		immunities = spec.immunities or { { type = "paralyze", condition = true }, { type = "invisible", condition = true } },
		loot = spec.loot or {},
		elements = spec.elements,
		attacks = spec.attacks or {
			{ name = "melee", interval = 2000, chance = 100, minDamage = 0, maxDamage = -spec.damage },
			{ name = "combat", interval = 2000, chance = 30, type = element, minDamage = -math.floor(spec.damage / 2), maxDamage = -spec.damage, range = 7, target = true, effect = effect },
			{ name = "combat", interval = 3500, chance = 25, type = spec.areaElement or element, minDamage = -math.floor(spec.damage / 3), maxDamage = -spec.damage, radius = stationary and 4 or 3, target = false, effect = spec.areaEffect or effect },
		},
	})
end

local inkSplashElements = {
	{ type = COMBAT_PHYSICALDAMAGE, percent = 10 },
	{ type = COMBAT_EARTHDAMAGE, percent = 15 },
	{ type = COMBAT_DEATHDAMAGE, percent = 15 },
	{ type = COMBAT_FIREDAMAGE, percent = -5 },
	{ type = COMBAT_ENERGYDAMAGE, percent = -10 },
}

register("Ink Splash", {
	outfit = { lookType = 1064 },
	health = 1950,
	experience = 1450,
	speed = 190,
	armor = 36,
	mitigation = 1.56,
	corpse = 28601,
	race = "ink",
	raceId = 2639,
	bestiary = {
		class = "Elemental",
		race = BESTY_RACE_ELEMENTAL,
		toKill = 1000,
		FirstUnlock = 50,
		SecondUnlock = 500,
		CharmsPoints = 25,
		Stars = 3,
		Occurrence = 0,
		Locations = "Fields of Glory.",
	},
	damage = 250,
	element = COMBAT_EARTHDAMAGE,
	effect = CONST_ME_GREEN_RINGS,
	elements = inkSplashElements,
	loot = {
		{ id = 3031, chance = 59000, maxCount = 100 },
		{ id = 3035, chance = 64000, maxCount = 9 },
		{ id = 51422, chance = 6000 },
		{ id = 28568, chance = 3000 },
	},
})

register("Vicious Ink Splash", {
	outfit = { lookType = 1064 },
	health = 1950,
	speed = 190,
	race = "ink",
	damage = 600,
	element = COMBAT_EARTHDAMAGE,
	effect = CONST_ME_GREEN_RINGS,
	elements = inkSplashElements,
})

register("Crusader Guardian", {
	outfit = { lookType = 1847, lookHead = 58, lookBody = 58, lookLegs = 58, lookFeet = 58 },
	health = 3400,
	damage = 260,
	voices = {
		interval = 5000,
		chance = 10,
		{ text = "Protect Sir Leonard!" },
		{ text = "The pen is *not* mightier than the sword!" },
		{ text = "Surrender or die!" },
	},
	element = COMBAT_PHYSICALDAMAGE,
	effect = CONST_ME_HITAREA,
})

register("Inkwing", {
	outfit = { lookType = 1850, lookHead = 19, lookBody = 95, lookLegs = 68, lookFeet = 86, lookAddons = 3 },
	health = 12000,
	experience = 17500,
	damage = 935,
	armor = 52,
	mitigation = 2.09,
	race = "ink",
	voices = {
		interval = 5000,
		chance = 10,
		{ text = "Cherrp!" },
		{ text = "Rarrr!" },
		{ text = "Crawwwk!" },
	},
	summon = { maxSummons = 2, summons = { { name = "Vicious Ink Splash", interval = 6000, chance = 50, count = 2 } } },
	element = COMBAT_DEATHDAMAGE,
	elements = {
		{ type = COMBAT_ICEDAMAGE, percent = -10 },
		{ type = COMBAT_PHYSICALDAMAGE, percent = 5 },
		{ type = COMBAT_EARTHDAMAGE, percent = -5 },
		{ type = COMBAT_HOLYDAMAGE, percent = 5 },
		{ type = COMBAT_FIREDAMAGE, percent = 20 },
	},
	corpse = 51374,
	boss = { bossRaceId = 2679, bossRace = RARITY_BANE },
	areaElement = COMBAT_ICEDAMAGE,
	areaEffect = CONST_ME_ICEAREA,
	loot = {
		{ id = 51423, chance = 51000 }, -- book with a dragon
		{ id = 3583, chance = 80000, minCount = 0, maxCount = 2 }, -- dragon ham
		{ id = 3035, chance = 100000, minCount = 0, maxCount = 19 }, -- platinum coin
		{ id = 51588, chance = 1000 }, -- proficiency catalyst
		{ id = 237, chance = 6000 }, -- strong mana potion
		{ id = 3041, chance = 2000 }, -- blue gem
		{ id = 3085, chance = 5000 }, -- dragon necklace
		{ id = 3039, chance = 10000 }, -- red gem
		{ id = 236, chance = 4000 }, -- strong health potion
		{ id = 3075, chance = 4000 }, -- wand of dragonbreath
		{ id = 3037, chance = 10000 }, -- yellow gem
		{ id = 3416, chance = 3000 }, -- dragon shield
		{ id = 51442, chance = 1000 }, -- blank imbuement scroll
		{ id = 7402, chance = 1000 }, -- dragon slayer
		{ id = 8093, chance = 2000 }, -- wand of draconia
	},
})

register("Sir Leonard", {
	outfit = { lookType = 1847, lookHead = 0, lookBody = 19, lookLegs = 100, lookFeet = 95, lookAddons = 3 },
	health = 22000,
	experience = 26000,
	damage = 600,
	mitigation = 2.22,
	elements = {
		{ type = COMBAT_PHYSICALDAMAGE, percent = 10 },
		{ type = COMBAT_EARTHDAMAGE, percent = 5 },
		{ type = COMBAT_DEATHDAMAGE, percent = 30 },
		{ type = COMBAT_ENERGYDAMAGE, percent = -5 },
		{ type = COMBAT_ICEDAMAGE, percent = -10 },
	},
	voices = {
		interval = 5000,
		chance = 10,
		{ text = "Joran! Each pen is indeed mightier than *your* sword!" },
		{ text = "Miserable wretch! You won't save Tibia's colours!" },
		{ text = "Yvette! Your annoying fiddling will not save you and your would-be lover!" },
		{ text = "Surrender or die!" },
	},
	corpse = 51497,
	boss = { bossRaceId = 2680, bossRace = RARITY_BANE },
	summon = { maxSummons = 5, summons = { { name = "Crusader Guardian", interval = 6000, chance = 50, count = 5 } } },
	element = COMBAT_PHYSICALDAMAGE,
	effect = CONST_ME_HITAREA,
	loot = {
		{ id = 3035, chance = 100000, maxCount = 20 }, -- platinum coin
		{ id = 3054, chance = 21000 }, -- silver amulet
		{ id = 3084, chance = 20000 }, -- protection amulet
		{ id = 3056, chance = 18000 }, -- bronze amulet
		{ id = 3038, chance = 13000 }, -- green gem
		{ id = 3369, chance = 11000 }, -- warrior helmet
		{ id = 3053, chance = 11000 }, -- time ring
		{ id = 6299, chance = 11000 }, -- death ring
		{ id = 3371, chance = 10000 }, -- knight legs
		{ id = 3092, chance = 9000 }, -- axe ring
		{ id = 3370, chance = 7000 }, -- knight armor
		{ id = 3318, chance = 6000 }, -- knight axe
		{ id = 51588, chance = 5000 }, -- proficiency catalyst
		{ id = 51430, chance = 5000 }, -- helmet of sir leonard
		{ id = 32769, chance = 5000 }, -- white gem
		{ id = 3432, chance = 4000 }, -- ancient shield
		{ id = 3081, chance = 3000 }, -- stone skin amulet
		{ id = 51429, chance = 3000 }, -- axe of sir leonard
		{ id = 21170, chance = 2000 }, -- gearwheel chain
		{ id = 51442, chance = 1000 }, -- blank imbuement scroll
		{ id = 51273, chance = 490 }, -- ink vine
		{ id = 51272, chance = 490 }, -- ink claw
		{ id = 51270, chance = 240 }, -- ink blade
		{ id = 51271, chance = 240 }, -- ink quill
		{ id = 51274, chance = 240 }, -- ink brush
	},
})

register("Tropical Desolator", {
	corpse = 42061,
	outfit = { lookType = 1589, lookAddons = 3 },
	health = 20500,
	experience = 23000,
	damage = 580,
	boss = { bossRaceId = 2683, bossRace = RARITY_ARCHFOE },
	element = COMBAT_EARTHDAMAGE,
	effect = CONST_ME_GREEN_RINGS,
	loot = {
		{ id = 3035, chance = 100000, minCount = 15, maxCount = 94 }, -- platinum coin
		{ id = 3026, chance = 52000, maxCount = 6 }, -- white pearl
		{ id = 3027, chance = 49000, maxCount = 6 }, -- black pearl
		{ id = 5096, chance = 40000, maxCount = 6 }, -- mango
		{ id = 3589, chance = 38000, maxCount = 6 }, -- coconut
		{ id = 3593, chance = 37000, maxCount = 6 }, -- melon
		{ id = 11459, chance = 34000, maxCount = 5 }, -- pineapple
		{ id = 3587, chance = 34000, maxCount = 5 }, -- banana
		{ id = 22194, chance = 30000, maxCount = 6 }, -- opal
		{ id = 9058, chance = 28000, maxCount = 2 }, -- gold ingot
		{ id = 25737, chance = 26000, maxCount = 5 }, -- rainbow quartz
		{ id = 16121, chance = 24000, maxCount = 4 }, -- green crystal shard
		{ id = 3039, chance = 22000, maxCount = 2 }, -- red gem
		{ id = 3038, chance = 15600, maxCount = 2 }, -- green gem
		{ id = 281, chance = 13100, maxCount = 2 }, -- giant shimmering pearl
		{ id = 51588, chance = 9100 }, -- proficiency catalyst
		{ id = 51443, chance = 8000 }, -- etcher
		{ id = 51656, chance = 3400 }, -- scallop shell
		{ id = 23543, chance = 2000 }, -- collar of green plasma
		{ id = 23544, chance = 2000 }, -- collar of red plasma
		{ id = 50152, chance = 850 }, -- collar of orange plasma
		{ id = 23542, chance = 570 }, -- collar of blue plasma
	},
})

register("Blight Mariner", {
	corpse = 31599,
	outfit = { lookType = 1221, lookHead = 57, lookBody = 9, lookLegs = 90, lookFeet = 57, lookAddons = 3 },
	health = 20500,
	experience = 25500,
	damage = 580,
	boss = { bossRaceId = 2682, bossRace = RARITY_ARCHFOE },
	element = COMBAT_LIFEDRAIN,
	effect = CONST_ME_DRAWBLOOD,
	loot = {
		{ id = 3035, chance = 100000, minCount = 10, maxCount = 69 }, -- platinum coin
		{ id = 3026, chance = 37000, maxCount = 2 }, -- white pearl
		{ id = 3027, chance = 35000, maxCount = 2 }, -- black pearl
		{ id = 3091, chance = 32000, maxCount = 2 }, -- sword ring
		{ id = 9057, chance = 28000, maxCount = 9 }, -- small topaz
		{ id = 6299, chance = 28000, maxCount = 2 }, -- death ring
		{ id = 3050, chance = 28000, maxCount = 2 }, -- power ring
		{ id = 22193, chance = 26000, maxCount = 4 }, -- onyx chip
		{ id = 16125, chance = 25000, maxCount = 2 }, -- cyan crystal fragment
		{ id = 3265, chance = 20000, maxCount = 2 }, -- two handed sword
		{ id = 3373, chance = 18300, maxCount = 2 }, -- strange helmet
		{ id = 3383, chance = 18000, maxCount = 2 }, -- dark armor
		{ id = 813, chance = 16500, maxCount = 2 }, -- terra boots
		{ id = 32771, chance = 15900, maxCount = 2 }, -- moonstone
		{ id = 9058, chance = 13600, maxCount = 2 }, -- gold ingot
		{ id = 812, chance = 8400 }, -- terra legs
		{ id = 7386, chance = 7000 }, -- mercenary sword
		{ id = 51588, chance = 7000 }, -- proficiency catalyst
		{ id = 3081, chance = 6100 }, -- stone skin amulet
		{ id = 8050, chance = 5800, maxCount = 2 }, -- crystalline armor
		{ id = 51443, chance = 5800 }, -- etcher
	},
})

register("Wrathful Archivist", {
	corpse = 18041,
	outfit = { lookType = 194, lookHead = 90, lookBody = 116, lookLegs = 90, lookFeet = 57, lookAddons = 3 },
	health = 15000,
	experience = 24000,
	damage = 500,
	boss = { bossRaceId = 2681, bossRace = RARITY_ARCHFOE },
	element = COMBAT_ENERGYDAMAGE,
	effect = CONST_ME_ENERGYAREA,
	loot = {
		{ id = 3035, chance = 100000, minCount = 10, maxCount = 69 }, -- platinum coin
		{ id = 3041, chance = 37000, maxCount = 2 }, -- blue gem
		{ id = 3031, chance = 37000, maxCount = 2 }, -- gold coin
		{ id = 6299, chance = 36000, maxCount = 2 }, -- death ring
		{ id = 3053, chance = 35000, maxCount = 2 }, -- time ring
		{ id = 268, chance = 33000, maxCount = 15 }, -- mana potion
		{ id = 3052, chance = 32000, maxCount = 2 }, -- life ring
		{ id = 237, chance = 28000, maxCount = 10 }, -- strong mana potion
		{ id = 238, chance = 28000, maxCount = 5 }, -- great mana potion
		{ id = 3032, chance = 21000, maxCount = 5 }, -- small emerald
		{ id = 3036, chance = 21000, maxCount = 2 }, -- violet gem
		{ id = 16120, chance = 20000, maxCount = 2 }, -- violet crystal shard
		{ id = 16124, chance = 19800, maxCount = 2 }, -- blue crystal splinter
		{ id = 3030, chance = 18700, maxCount = 4 }, -- small ruby
		{ id = 3029, chance = 18200, maxCount = 5 }, -- small sapphire
		{ id = 3033, chance = 18200, maxCount = 4 }, -- small amethyst
		{ id = 16119, chance = 16200, maxCount = 2 }, -- blue crystal shard
		{ id = 23373, chance = 11500 }, -- ultimate mana potion
		{ id = 51588, chance = 7800 }, -- proficiency catalyst
		{ id = 51442, chance = 7300 }, -- blank imbuement scroll
		{ id = 3071, chance = 7000, maxCount = 2 }, -- wand of inferno
		{ id = 10438, chance = 6700 }, -- spellweaver's robe
		{ id = 3073, chance = 5300, maxCount = 2 }, -- wand of cosmic energy
		{ id = 8074, chance = 5300 }, -- spellbook of mind control
		{ id = 816, chance = 4200 }, -- lightning pendant
		{ id = 817, chance = 3900 }, -- magma amulet
		{ id = 814, chance = 3900, maxCount = 2 }, -- terra amulet
		{ id = 815, chance = 2800 }, -- glacier amulet
		{ id = 51657, chance = 2000 }, -- sand-filled horn
	},
})

local function registerGateActor(name, outfit, speed)
	Game.createMonsterType(name):register({
		description = "a " .. name:lower(),
		outfit = outfit,
		corpse = 0,
		health = 10000,
		maxHealth = 10000,
		speed = speed,
		race = "blood",
		flags = { hostile = false, attackable = false, pushable = false, healthHidden = true },
	})
end

registerGateActor("Ancestral Behemoth", { lookType = 55 }, 170)
registerGateActor("Blood Guardian", { lookType = 12, lookHead = 77, lookBody = 94, lookLegs = 78, lookFeet = 113 }, 0)

Game.createMonsterType("Blind Monstrosity"):register({
	description = "a blind monstrosity",
	outfit = { lookType = 1869 },
	health = 24000,
	maxHealth = 24000,
	speed = 170,
	race = "blood",
	flags = { hostile = false, attackable = false, pushable = false },
})

Game.createMonsterType("Crate"):register({
	description = "a crate",
	outfit = { lookTypeEx = 35128 },
	health = 1,
	maxHealth = 1,
	speed = 0,
	corpse = 0,
	experience = 0,
	flags = { hostile = false, attackable = true, pushable = false },
	events = { "BloodbathCrateDeath" },
})

Game.createMonsterType("Blood Totem"):register({
	description = "a blood totem",
	outfit = { lookTypeEx = 51192 },
	health = 10000,
	maxHealth = 10000,
	speed = 0,
	flags = { hostile = false, attackable = false, pushable = false },
})
-- The ritual clock directs these actors. Native targeting must not divert them.
local function ritualActor(name, outfit, health, speed, corpse)
	Game.createMonsterType(name):register({
		description = name,
		outfit = outfit,
		health = health,
		maxHealth = health,
		corpse = corpse or 0,
		race = "blood",
		speed = speed,
		experience = 0,
		flags = { hostile = false, attackable = true, pushable = false, summonable = false, convinceable = false },
	})
end

ritualActor("Anaztassja Moroia", { lookType = 312 }, 12000, 0)
ritualActor("Ritual Bat", { lookType = 122 }, 2000, 0)
ritualActor("Norcferatu Minion", { lookType = 1852 }, 4800, 210)
ritualActor("Norcferatu Abomination", { lookType = 1869 }, 9000, 160, 51533)
ritualActor("Norcferatu Monstrosity", { lookType = 12, lookHead = 77, lookBody = 94, lookLegs = 78, lookFeet = 113 }, 26000, 190)
register("Digestive Ooze", {
	outfit = { lookType = 238 },
	health = 5500,
	attacks = { { name = "melee", interval = 2000, chance = 100, minDamage = -350, maxDamage = -700 } },
})
register("Vampiric Flesh", { outfit = { lookTypeEx = 50960 }, health = 16000, attacks = {}, speed = 0, race = "undead" })
-- The room clock applies the four-square pulse, even without a selected target.
register("Vampiric Heart", { outfit = { lookTypeEx = 50898 }, health = 35000, speed = 0, attacks = {} })
register("Vampiric Essence", {
	outfit = { lookType = 1841 },
	health = 20000,
	speed = 0,
	race = "undead",
	attacks = {
		{ name = "combat", interval = 2000, chance = 100, type = COMBAT_LIFEDRAIN, minDamage = -350, maxDamage = -675, range = 7, target = true, effect = CONST_ME_DRAWBLOOD },
	},
})
register("Blood Pool", {
	outfit = { lookType = 1624 },
	health = 10000,
	speed = 155,
	attackable = true,
	attacks = {
		{ name = "combat", interval = 2000, chance = 100, type = COMBAT_PHYSICALDAMAGE, minDamage = -350, maxDamage = -650, range = 1, target = true, effect = CONST_ME_DRAWBLOOD },
	},
})
register("Vampire Bat", {
	outfit = { lookType = 1868 },
	health = 2100,
	race = "undead",
	immunities = { { type = "paralyze", condition = true }, { type = "invisible", condition = false } },
	attacks = {
		{ name = "melee", interval = 2000, chance = 100, minDamage = -150, maxDamage = -400 },
		{ name = "fear", interval = 3000, chance = 30, target = true, range = 4, duration = 2000 },
		{ name = "drunk", interval = 2000, chance = 40, target = true, range = 4, duration = 4000, effect = CONST_ME_SMALLCLOUDS },
	},
})

register("Vladrukh", {
	outfit = { lookType = 1862 },
	health = 390000,
	experience = 450000,
	mitigation = 7.36,
	damage = 1900,
	race = "undead",
	corpse = 51572,
	boss = { bossRaceId = 2642, bossRace = RARITY_ARCHFOE },
	rewardBoss = true,
	elements = {
		{ type = COMBAT_FIREDAMAGE, percent = -5 },
		{ type = COMBAT_DEATHDAMAGE, percent = 20 },
		{ type = COMBAT_ICEDAMAGE, percent = 10 },
		{ type = COMBAT_PHYSICALDAMAGE, percent = 5 },
	},
	attacks = {
		{ name = "melee", interval = 2000, chance = 100, minDamage = -650, maxDamage = -1900 },
		{ name = "combat", interval = 2000, chance = 35, type = COMBAT_DEATHDAMAGE, minDamage = -500, maxDamage = -1100, range = 7, target = true, effect = CONST_ME_MORTAREA },
		{ name = "vladrukh stakes", interval = 3000, chance = 35, minDamage = -500, maxDamage = -950, target = false },
		{ name = "vladrukh death burst", interval = 4000, chance = 30, minDamage = -900, maxDamage = -1800, target = false },
	},
	loot = {
		{ id = 3043, chance = 100000, maxCount = 3 }, -- crystal coin
		{ id = 3035, chance = 100000, maxCount = 199 }, -- platinum coin
		{ id = 23373, chance = 47000, maxCount = 40 }, -- ultimate mana potion
		{ id = 238, chance = 47000, maxCount = 6 }, -- great mana potion
		{ id = 237, chance = 42000, maxCount = 20 }, -- strong mana potion
		{ id = 3037, chance = 42000, maxCount = 2 }, -- yellow gem
		{ id = 23374, chance = 37000, maxCount = 7 }, -- ultimate spirit potion
		{ id = 23375, chance = 32000, maxCount = 5 }, -- supreme health potion
		{ id = 7643, chance = 26000, minCount = 10, maxCount = 19 }, -- ultimate health potion
		{ id = 3041, chance = 26000, maxCount = 2 }, -- blue gem
		{ id = 3039, chance = 21000, maxCount = 2 }, -- red gem
		{ id = 5911, chance = 21000 }, -- red piece of cloth
		{ id = 11449, chance = 21000 }, -- blood preservation
		{ id = 7642, chance = 16000, maxCount = 15 }, -- great spirit potion
		{ id = 11480, chance = 16000 }, -- skull belt
		{ id = 9685, chance = 11000 }, -- vampire teeth
		{ id = 51275, chance = 11000 }, -- greater garlic necklace
		{ id = 3383, chance = 11000 }, -- dark armor
		{ id = 51481, chance = 11000 }, -- blood sceptre
		{ id = 30059, chance = 5000 }, -- giant ruby
		{ id = 3316, chance = 5000 }, -- orcish axe
		{ id = 30060, chance = 5000 }, -- giant emerald
		{ id = 3324, chance = 5000 }, -- skull staff
		{ id = 51483, chance = 5000 }, -- blood crown
		{ id = 6299, chance = 5000 }, -- death ring
		{ id = 3434, chance = 5000 }, -- vampire shield
		{ id = 51589, chance = 1000 }, -- greater proficiency catalyst
		{ id = 51588, chance = 12000 }, -- proficiency catalyst
		{ id = 3081, chance = 1000 }, -- stone skin amulet
		{ id = 5741, chance = 1000 }, -- skull helmet
		{ id = 3326, chance = 1000 }, -- epee
		{ id = 51260, chance = 100 }, -- norcferatu skullguard
		{ id = 51261, chance = 100 }, -- norcferatu bonehood
		{ id = 51262, chance = 100 }, -- norcferatu tuskplate
		{ id = 51263, chance = 100 }, -- norcferatu bloodhide
		{ id = 51264, chance = 100 }, -- norcferatu bonecloak
		{ id = 51265, chance = 100 }, -- norcferatu thornwraps
		{ id = 51266, chance = 100 }, -- norcferatu bloodstrider
		{ id = 51267, chance = 100 }, -- norcferatu fleshguards
		{ id = 51268, chance = 100 }, -- norcferatu goretrampers
		{ id = 51269, chance = 100 }, -- norcferatu fangstompers
	},
})

register("Sir Leopold", {
	outfit = { lookType = 1847, lookHead = 78, lookBody = 19, lookLegs = 94, lookFeet = 95, lookAddons = 3 },
	health = 81000,
	experience = 26000,
	damage = 920,
	corpse = 51497,
	boss = { bossRaceId = 2694, bossRace = RARITY_NEMESIS },
	rewardBoss = true,
	areaElement = COMBAT_FIREDAMAGE,
	areaEffect = CONST_ME_FIREAREA,
	loot = {
		{ id = 51442, chance = 100000 }, -- blank imbuement scroll
		{ id = 3035, chance = 100000, minCount = 20, maxCount = 69 }, -- platinum coin
		{ id = 51588, chance = 100000 }, -- proficiency catalyst
		{ id = 51443, chance = 100000 }, -- etcher
		{ id = 3041, chance = 73000, maxCount = 2 }, -- blue gem
		{ id = 32769, chance = 38000, maxCount = 2 }, -- white gem
		{ id = 51421, chance = 36000 }, -- colourful quill
		{ id = 3084, chance = 29000 }, -- protection amulet
		{ id = 3054, chance = 29000 }, -- silver amulet
		{ id = 3056, chance = 20000 }, -- bronze amulet
		{ id = 3371, chance = 11100 }, -- knight legs
		{ id = 3318, chance = 11100 }, -- knight axe
		{ id = 3053, chance = 8900 }, -- time ring
		{ id = 6299, chance = 6700 }, -- death ring
		{ id = 3092, chance = 4400 }, -- axe ring
		{ id = 3369, chance = 4400 }, -- warrior helmet
		{ id = 3432, chance = 2200 }, -- ancient shield
		{ id = 3081, chance = 2200 }, -- stone skin amulet
		{ id = 3370, chance = 1000 }, -- knight armor
	},
})
