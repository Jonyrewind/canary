local mType = Game.createMonsterType("Waterways Sluicekeeper")
local monster = {}

monster.description = "a waterways sluicekeeper"
monster.experience = 12500
monster.health = 18500
monster.maxHealth = 18500
monster.race = "venom"
monster.outfit = { lookType = 600 }
monster.corpse = 20972
monster.speed = 165

monster.flags = {
	attackable = true,
	hostile = true,
	pushable = false,
	canPushItems = true,
	canPushCreatures = true,
	targetDistance = 2,
	staticAttackChance = 90,
	isBlockable = true,
	isPreyable = false,
	isForgeCreature = false,
}

monster.changeTarget = { interval = 4500, chance = 15 }
monster.strategiesTarget = { nearest = 70, health = 30 }
monster.defenses = { defense = 80, armor = 90 }
monster.elements = {
	{ type = COMBAT_DROWNDAMAGE, percent = 100 },
	{ type = COMBAT_ICEDAMAGE, percent = 30 },
	{ type = COMBAT_ENERGYDAMAGE, percent = -20 },
}
monster.immunities = {
	{ type = "paralyze", condition = true },
	{ type = "invisible", condition = true },
}

monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, minDamage = -120, maxDamage = -350 },
	{ name = "combat", interval = 2300, chance = 45, type = COMBAT_DROWNDAMAGE, minDamage = -280, maxDamage = -460, range = 6, effect = CONST_ME_WATERSPLASH, target = true },
	{ name = "combat", interval = 3700, chance = 30, type = COMBAT_DROWNDAMAGE, minDamage = -420, maxDamage = -720, length = 7, spread = 2, effect = CONST_ME_WATERSPLASH, target = false },
	{ name = "speed", interval = 5000, chance = 20, speedChange = -220, range = 5, effect = CONST_ME_WATERSPLASH, target = true, duration = 2500 },
}

monster.loot = {
	{ id = 3035, chance = 100000, minCount = 12, maxCount = 42 }, -- platinum coin
	{ id = 44439, chance = 50000 }, -- crystal of the mitmah
	{ id = 3028, chance = 19000, maxCount = 3 }, -- small diamond
	{ id = 3043, chance = 6000 }, -- crystal coin
}

mType:register(monster)
