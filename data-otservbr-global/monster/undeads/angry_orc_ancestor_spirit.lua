local mType = Game.createMonsterType("Angry Orc Ancestor Spirit")
local monster = {}

monster.description = "an angry orc ancestor spirit"
monster.outfit = { lookType = 1268, lookHead = 94, lookBody = 94, lookLegs = 94, lookFeet = 94 }
monster.health = 100
monster.maxHealth = 100
monster.experience = 0
monster.race = "undead"
monster.speed = 120
monster.flags = {
	attackable = false,
	hostile = true,
	pushable = false,
	targetDistance = 3,
}

monster.attacks = {
	{ name = "angry ancestor curse", interval = 2000, chance = 50, range = 3, target = true },
}

mType:register(monster)
