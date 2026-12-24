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
			attackable = true,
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
		immunities = { { type = "paralyze", condition = true }, { type = "invisible", condition = true } },
		loot = spec.loot or {},
		elements = spec.elements,
		attacks = {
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
	damage = 250,
	element = COMBAT_EARTHDAMAGE,
	effect = CONST_ME_GREEN_RINGS,
	elements = inkSplashElements,
})

register("Crusader Guardian", {
	outfit = { lookType = 1847, lookHead = 58, lookBody = 58, lookLegs = 58, lookFeet = 58 },
	health = 3400,
	damage = 260,
	element = COMBAT_PHYSICALDAMAGE,
	effect = CONST_ME_HITAREA,
})

register("Inkwing", {
	outfit = { lookType = 1850, lookHead = 19, lookBody = 95, lookLegs = 68, lookFeet = 86, lookAddons = 3 },
	health = 12000,
	experience = 17500,
	damage = 380,
	corpse = 51374,
	boss = { bossRaceId = 2679, bossRace = RARITY_BANE },
	areaElement = COMBAT_ICEDAMAGE,
	areaEffect = CONST_ME_ICEAREA,
	loot = {
		{ id = 51588, chance = 12000 },
		{ id = 3035, chance = 100000, maxCount = 18 },
		{ id = 236, chance = 8500 },
		{ id = 237, chance = 8500 },
	},
})

register("Sir Leonard", {
	loot = { { id = 51588, chance = 12000 } },
	outfit = { lookType = 1847, lookHead = 0, lookBody = 19, lookLegs = 100, lookFeet = 95, lookAddons = 3 },
	health = 22000,
	experience = 26000,
	damage = 600,
	corpse = 51497,
	boss = { bossRaceId = 2680, bossRace = RARITY_BANE },
	summon = { maxSummons = 5, summons = { { name = "Crusader Guardian", interval = 6000, chance = 50, count = 5 } } },
	element = COMBAT_PHYSICALDAMAGE,
	effect = CONST_ME_HITAREA,
})

register("Tropical Desolator", {
	loot = { { id = 51588, chance = 12000 } },
	outfit = { lookType = 1589, lookAddons = 3 },
	health = 20500,
	experience = 23000,
	damage = 580,
	boss = { bossRaceId = 2683, bossRace = RARITY_ARCHFOE },
	element = COMBAT_EARTHDAMAGE,
	effect = CONST_ME_GREEN_RINGS,
})

register("Blight Mariner", {
	loot = { { id = 51588, chance = 12000 } },
	outfit = { lookType = 1221, lookHead = 57, lookBody = 9, lookLegs = 90, lookFeet = 57, lookAddons = 3 },
	health = 20500,
	experience = 25500,
	damage = 580,
	boss = { bossRaceId = 2682, bossRace = RARITY_ARCHFOE },
	element = COMBAT_LIFEDRAIN,
	effect = CONST_ME_DRAWBLOOD,
})

register("Wrathful Archivist", {
	loot = { { id = 51588, chance = 12000 } },
	outfit = { lookType = 194, lookHead = 90, lookBody = 116, lookLegs = 90, lookFeet = 57, lookAddons = 3 },
	health = 15000,
	experience = 24000,
	damage = 500,
	boss = { bossRaceId = 2681, bossRace = RARITY_ARCHFOE },
	element = COMBAT_ENERGYDAMAGE,
	effect = CONST_ME_ENERGYAREA,
})

register("Blind Monstrosity", { outfit = { lookType = 1869 }, health = 24000, damage = 630 })
register("Norcferatu Minion", { outfit = { lookType = 1852 }, health = 4800, damage = 425 })
register("Norcferatu Abomination", { outfit = { lookTypeEx = 50960 }, health = 9000, damage = 575 })
register("Norcferatu Monstrosity", { outfit = { lookType = 1869 }, health = 26000, damage = 875 })
register("Digestive Ooze", { outfit = { lookType = 314 }, health = 5500, damage = 500, element = COMBAT_EARTHDAMAGE, effect = CONST_ME_GREEN_RINGS })
register("Vampiric Flesh", { outfit = { lookType = 1868 }, health = 16000, damage = 800, speed = 0, race = "undead" })
register("Vampiric Heart", { outfit = { lookType = 1868 }, health = 35000, damage = 1000, speed = 0, element = COMBAT_EARTHDAMAGE, effect = CONST_ME_GREEN_RINGS })
register("Vampiric Essence", { outfit = { lookType = 1841 }, health = 12000, damage = 675, race = "undead" })
register("Vampire Bat", { outfit = { lookType = 1868 }, health = 2100, damage = 400, race = "undead" })

register("Vladrukh", {
	outfit = { lookType = 1862 },
	health = 390000,
	experience = 450000,
	damage = 1900,
	race = "undead",
	corpse = 51572,
	boss = { bossRaceId = 2642, bossRace = RARITY_ARCHFOE },
	rewardBoss = true,
	element = COMBAT_LIFEDRAIN,
	effect = CONST_ME_DRAWBLOOD,
	areaElement = COMBAT_EARTHDAMAGE,
	areaEffect = CONST_ME_GREEN_RINGS,
	loot = {
		{ id = 51588, chance = 12000 },
		{ id = 3035, chance = 100000, maxCount = 168 },
		{ id = 3043, chance = 76000, maxCount = 3 },
		{ id = 51275, chance = 15000 },
		{ id = 51260, chance = 100 },
		{ id = 51261, chance = 100 },
		{ id = 51262, chance = 100 },
		{ id = 51263, chance = 100 },
		{ id = 51264, chance = 100 },
		{ id = 51265, chance = 100 },
		{ id = 51266, chance = 100 },
		{ id = 51267, chance = 100 },
		{ id = 51268, chance = 100 },
		{ id = 51269, chance = 100 },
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
		{ id = 3035, chance = 100000, maxCount = 100 },
		{ id = 51442, chance = 12000 },
		{ id = 51443, chance = 12000 },
		{ id = 51588, chance = 12000 },
		{ id = 51421, chance = 6000 },
	},
})
