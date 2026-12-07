local mType = Game.createMonsterType("Unleashed Hex")
local monster = {}

monster.description = "unleashed hex"
monster.experience = 0
monster.outfit = { lookType = 293 }
monster.health = 20000
monster.maxHealth = 20000
monster.race = "energy"
monster.corpse = 0
monster.speed = 140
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
	{ name = "melee", interval = 2000, chance = 100, minDamage = -300, maxDamage = -900 },
}

mType:register(monster)
