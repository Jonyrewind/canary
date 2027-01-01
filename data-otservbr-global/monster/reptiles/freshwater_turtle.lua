local mType = Game.createMonsterType("Freshwater Turtle")
local monster = {}

monster.description = "a freshwater turtle"
monster.experience = 0
monster.outfit = { lookType = 197 }

-- Keep the passive turtle alive while preventing combat damage.
monster.health = 1
monster.maxHealth = 1
monster.race = "blood"
monster.corpse = 0
monster.speed = 65

monster.flags = {
	summonable = false,
	convinceable = false,
	attackable = false,
	hostile = false,
	pushable = true,
	healthHidden = true,
}

monster.attacks = {}
monster.loot = {}

mType:register(monster)
