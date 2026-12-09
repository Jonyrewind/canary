local mType = Game.createMonsterType("Undercity Vaultkeeper")
local monster = {}

monster.description = "an undercity vaultkeeper"
monster.experience = 10500
monster.events = { "IksupanVaultkeeperDefeated" }
monster.health = 16000
monster.maxHealth = 16000
monster.race = "undead"
monster.outfit = { lookType = 67 }
monster.corpse = 6005
monster.speed = 175

monster.flags = {
	attackable = true,
	hostile = true,
	pushable = false,
	canPushItems = true,
	canPushCreatures = true,
	targetDistance = 1,
	staticAttackChance = 90,
	isBlockable = true,
	isPreyable = false,
	isForgeCreature = false,
}

monster.changeTarget = { interval = 5000, chance = 10 }
monster.strategiesTarget = { nearest = 80, damage = 20 }
monster.defenses = { defense = 95, armor = 110 }
monster.elements = {
	{ type = COMBAT_EARTHDAMAGE, percent = 45 },
	{ type = COMBAT_PHYSICALDAMAGE, percent = 15 },
	{ type = COMBAT_ENERGYDAMAGE, percent = -15 },
}
monster.immunities = {
	{ type = "paralyze", condition = true },
	{ type = "invisible", condition = true },
}

monster.attacks = {
	{ name = "melee", interval = 1900, chance = 100, minDamage = -180, maxDamage = -450 },
	{ name = "combat", interval = 2600, chance = 35, type = COMBAT_EARTHDAMAGE, minDamage = -350, maxDamage = -640, length = 6, spread = 1, effect = CONST_ME_STONE_STORM, target = false },
	{ name = "combat", interval = 4400, chance = 25, type = COMBAT_PHYSICALDAMAGE, minDamage = -220, maxDamage = -480, radius = 3, effect = CONST_ME_BLOCKHIT, target = false },
}

monster.loot = {
	{ id = 3035, chance = 100000, minCount = 10, maxCount = 36 }, -- platinum coin
	{ id = 44438, chance = 48000 }, -- broken mitmah necklace
	{ id = 3037, chance = 18000 }, -- yellow gem
	{ id = 9058, chance = 7000 }, -- gold ingot
}

mType:register(monster)
