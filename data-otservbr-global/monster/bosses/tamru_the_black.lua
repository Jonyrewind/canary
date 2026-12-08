local mType = Game.createMonsterType("Tamru the Black")
local monster = {}

monster.description = "Tamru the Black"
monster.experience = 11200
monster.health = 15500
monster.maxHealth = monster.health
monster.race = "blood"
monster.corpse = 44043
monster.speed = 125

monster.outfit = {
	lookType = 1646,
	lookHead = 76,
	lookBody = 0,
	lookLegs = 114,
	lookFeet = 113,
	lookAddons = 3,
}

monster.bosstiary = {
	bossRaceId = 2405,
	bossRace = RARITY_ARCHFOE,
}

monster.changeTarget = { interval = 5000, chance = 20 }
monster.strategiesTarget = { nearest = 70, health = 10, damage = 10, random = 10 }

monster.flags = {
	summonable = false,
	attackable = true,
	hostile = true,
	convinceable = false,
	pushable = false,
	illusionable = false,
	canPushItems = true,
	canPushCreatures = true,
	staticAttackChance = 90,
	targetDistance = 1,
	runHealth = 0,
	isBlockable = false,
	canWalkOnEnergy = true,
	canWalkOnFire = true,
	canWalkOnPoison = true,
}

monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, minDamage = -160, maxDamage = -520 },
	{ name = "combat", interval = 2500, chance = 25, type = COMBAT_ENERGYDAMAGE, minDamage = -200, maxDamage = -400, range = 6, radius = 2, effect = CONST_ME_ENERGYAREA, target = true },
	{ name = "combat", interval = 2500, chance = 20, type = COMBAT_PHYSICALDAMAGE, minDamage = -350, maxDamage = -800, range = 6, shootEffect = CONST_ANI_SMALLSTONE, target = true },
	{ name = "energy ring", interval = 3500, chance = 30, minDamage = -300, maxDamage = -550, target = false },
	{ name = "combat", interval = 3600, chance = 20, type = COMBAT_ENERGYDAMAGE, minDamage = -300, maxDamage = -500, range = 6, radius = 4, effect = CONST_ME_YELLOW_ENERGY_SPARK, target = true },
	{ name = "oskayaat mana drain chain", interval = 3500, chance = 25, minDamage = -300, maxDamage = -450, range = 6, target = true },
	{ name = "white weretiger ice ring", interval = 4000, chance = 25, minDamage = -300, maxDamage = -540, target = false },
}

monster.elements = {
	{ type = COMBAT_EARTHDAMAGE, percent = 20 },
	{ type = COMBAT_ENERGYDAMAGE, percent = 100 },
	{ type = COMBAT_ICEDAMAGE, percent = 50 },
}

monster.immunities = {
	{ type = "paralyze", condition = true },
	{ type = "invisible", condition = true },
}

monster.loot = {
	{ name = "platinum coin", chance = 100000, maxCount = 32 },
	{ name = "small diamond", chance = 69000, maxCount = 3 },
	{ name = "lightning pendant", chance = 52000 },
	{ name = "moonlight crystals", chance = 34000, maxCount = 8 },
	{ name = "weretiger tooth", chance = 25000 },
	{ name = "silver moon coin", chance = 30000 },
	{ name = "moon compass", chance = 20000 },
	{ name = "yellow gem", chance = 20000 },
	{ name = "noble axe", chance = 8000 },
	{ name = "moon pin", chance = 17000 },
	{ name = "crystal mace", chance = 3000 },
	{ name = "white gem", chance = 5000 },
	{ name = "blue robe", chance = 3000 },
	{ name = "giant sapphire", chance = 1000 },
	{ name = "blue gem", chance = 5000 },
}

mType:register(monster)
