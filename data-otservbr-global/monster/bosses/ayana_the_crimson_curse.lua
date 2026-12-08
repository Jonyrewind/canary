local mType = Game.createMonsterType("Ayana the Crimson Curse")
local monster = {}

monster.description = "Ayana the Crimson Curse"
monster.experience = 12400
monster.health = 17000
monster.maxHealth = monster.health
monster.race = "blood"
monster.corpse = 44039
monster.speed = 125

monster.outfit = {
	lookType = 1647,
	lookHead = 57,
	lookBody = 132,
	lookLegs = 2,
	lookFeet = 95,
	lookAddons = 2,
}

monster.bosstiary = {
	bossRaceId = 2404,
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
	{ name = "melee", interval = 2000, chance = 100, minDamage = -185, maxDamage = -550 },
	{ name = "combat", interval = 2500, chance = 20, type = COMBAT_PHYSICALDAMAGE, minDamage = -250, maxDamage = -930, range = 6, radius = 3, effect = CONST_ME_YELLOW_ENERGY_SPARK, target = true },
	{ name = "oskayaat life drain chain", interval = 3500, chance = 25, minDamage = -350, maxDamage = -500, range = 6, target = true },
	{ name = "combat", interval = 3000, chance = 25, type = COMBAT_FIREDAMAGE, minDamage = -230, maxDamage = -350, length = 8, spread = 3, effect = CONST_ME_HITBYFIRE, target = false },
	{ name = "combat", interval = 3000, chance = 25, type = COMBAT_DEATHDAMAGE, minDamage = -300, maxDamage = -350, range = 6, radius = 3, shootEffect = CONST_ANI_DEATH, effect = CONST_ME_MORTAREA, target = true },
	{ name = "werecrocodile fire ring", interval = 4000, chance = 25, minDamage = -600, maxDamage = -840, target = false },
}

monster.defenses = {
	{ name = "combat", interval = 4000, chance = 20, type = COMBAT_HEALING, minDamage = 1000, maxDamage = 1652, effect = CONST_ME_MAGIC_BLUE, target = false },
}

monster.elements = {
	{ type = COMBAT_EARTHDAMAGE, percent = 30 },
	{ type = COMBAT_FIREDAMAGE, percent = 100 },
	{ type = COMBAT_DEATHDAMAGE, percent = 50 },
	{ type = COMBAT_ENERGYDAMAGE, percent = -5 },
}

monster.immunities = {
	{ type = "paralyze", condition = true },
	{ type = "invisible", condition = true },
}

monster.loot = {
	{ name = "platinum coin", chance = 100000, minCount = 2, maxCount = 35 },
	{ name = "small ruby", chance = 67000, maxCount = 4 },
	{ name = "magma amulet", chance = 44000 },
	{ name = "werecrocodile tongue", chance = 30000 },
	{ name = "golden sun coin", chance = 28000 },
	{ id = 3039, chance = 26000 }, -- red gem
	{ name = "moonlight crystals", chance = 35000, maxCount = 4 },
	{ name = "closed pocket sundial", chance = 20000 },
	{ name = "sun brooch", chance = 17000 },
	{ name = "violet gem", chance = 6000 },
	{ name = "ornate crossbow", chance = 1000 },
	{ name = "demonrage sword", chance = 2000 },
	{ name = "giant ruby", chance = 1000 },
	{ name = "terra mantle", chance = 1000 },
}

mType:register(monster)
