local mType = Game.createMonsterType("Dark Merudri")
local monster = {}

monster.description = "a dark merudri"
monster.experience = 0
monster.outfit = { lookType = 1823, lookHead = 0, lookBody = 0, lookLegs = 0, lookFeet = 0 }
monster.health = 6500
monster.maxHealth = 6500
monster.race = "blood"
monster.corpse = 50311
monster.speed = 120
monster.flags = {
	attackable = true,
	hostile = true,
	pushable = false,
	illusionable = false,
	canPushItems = true,
	staticAttackChance = 90,
	targetDistance = 1,
}
monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, minDamage = 0, maxDamage = -160 },
	{ name = "combat", interval = 2500, chance = 30, type = COMBAT_ENERGYDAMAGE, minDamage = -430, maxDamage = -550, radius = 1, effect = CONST_ME_ENERGYAREA, target = false },
	{ name = "combat", interval = 3000, chance = 30, type = COMBAT_ENERGYDAMAGE, minDamage = -290, maxDamage = -460, radius = 1, range = 6, effect = CONST_ME_ENERGYAREA, target = true },
}
monster.immunities = {
	{ type = "paralyze", condition = true },
	{ type = "invisible", condition = true },
}

mType:register(monster)
