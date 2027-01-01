local mType = Game.createMonsterType("Herald of Fire")
local monster = {}

monster.description = "the herald of fire"
monster.experience = 1350
monster.outfit = { lookType = 1931 }

monster.bosstiary = {
	bossRaceId = 2790,
	bossRace = RARITY_BANE,
}

monster.health = 900
monster.maxHealth = 900
monster.race = "fire"
monster.corpse = 53108

monster.changeTarget = { interval = 4000, chance = 15 }
monster.strategiesTarget = { nearest = 100 }

monster.flags = {
	attackable = true,
	hostile = true,
	rewardBoss = true,
	summonable = false,
	convinceable = false,
	illusionable = false,
	pushable = false,
	canPushItems = true,
	canPushCreatures = false,
	targetDistance = 1,
	runHealth = 0,
	canWalkOnFire = false,
	canWalkOnEnergy = false,
	canWalkOnPoison = false,
}

monster.loot = {
	{ id = 3031, chance = 100000, minCount = 0, maxCount = 100 }, -- gold coin
	{ id = 3035, chance = 100000 }, -- platinum coin
	{ id = 3030, chance = 69000 }, -- small ruby
	{ id = 53004, chance = 63000 }, -- infernoid ember
	{ id = 52964, chance = 27000 }, -- charred mask
	{ id = 268, chance = 55000, minCount = 5, maxCount = 5 }, -- mana potion
	{ id = 266, chance = 56000, minCount = 5, maxCount = 5 }, -- health potion
	{ id = 3266, chance = 4000 }, -- battle axe
	{ id = 54266, chance = 2000 }, -- lesser proficiency catalyst
	{ id = 17812, chance = 6000 }, -- ratana
	{ id = 3075, chance = 5000 }, -- wand of dragonbreath
	{ id = 3305, chance = 3000 }, -- battle hammer
	{ id = 12600, chance = 10000 }, -- coal
	{ id = 7438, chance = 4000 }, -- elvish bow
	{ id = 50181, chance = 5000 }, -- pair of monk fists
	{ id = 3070, chance = 5000 }, -- moonlight rod
}

monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, minDamage = 0, maxDamage = -25 },
	{ name = "combat", interval = 2000, chance = 20, type = COMBAT_FIREDAMAGE, minDamage = 0, maxDamage = -25, length = 6, spread = 0, target = false, effect = CONST_ME_FIREAREA },
}

monster.defenses = {
	armor = 5,
	mitigation = 0.32,
	{ name = "combat", interval = 2000, chance = 20, type = COMBAT_HEALING, minDamage = 0, maxDamage = 20, target = false, effect = CONST_ME_MAGIC_BLUE },
}

monster.elements = {
	{ type = COMBAT_PHYSICALDAMAGE, percent = -10 },
	{ type = COMBAT_EARTHDAMAGE, percent = 10 },
	{ type = COMBAT_FIREDAMAGE, percent = 30 },
	{ type = COMBAT_DEATHDAMAGE, percent = 5 },
	{ type = COMBAT_ENERGYDAMAGE, percent = -5 },
	{ type = COMBAT_HOLYDAMAGE, percent = -10 },
	{ type = COMBAT_ICEDAMAGE, percent = -10 },
}

monster.immunities = {
	{ type = "invisible", condition = true },
}

mType:register(monster)
