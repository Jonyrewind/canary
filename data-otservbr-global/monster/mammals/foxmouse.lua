local mType = Game.createMonsterType("Foxmouse")
local monster = {}

monster.description = "a foxmouse"
monster.experience = 0
monster.health = 25
monster.maxHealth = monster.health
monster.race = "blood"
monster.corpse = 0
monster.speed = 110
monster.outfit = { lookType = 1632 }

monster.flags = {
	summonable = false,
	attackable = false,
	hostile = false,
	convinceable = false,
	pushable = false,
	illusionable = false,
	canPushItems = true,
	canWalkOnEnergy = true,
	canWalkOnFire = false,
	canWalkOnPoison = true,
}

monster.elements = {
	{ type = COMBAT_ENERGYDAMAGE, percent = 15 },
	{ type = COMBAT_FIREDAMAGE, percent = -10 },
}

mType:register(monster)
