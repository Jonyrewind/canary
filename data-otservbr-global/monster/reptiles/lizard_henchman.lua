local mType = Game.createMonsterType("Lizard Henchman")
local monster = {}

monster.description = "a lizard henchman"
monster.experience = 70
monster.outfit = { lookType = 1927, lookHead = 117, lookBody = 4, lookLegs = 56, lookFeet = 11 }

-- Hidden deep inside ancient ruins and forsaken temples, a new green-scaled lizard tribe has arisen from the shadows.
-- These reptiles serve the head of the clan by following every order in pursuit of a greater cause. The clan gathers
-- resources, recruits new members and trains in secrecy to build up strength in order to accomplish their yet unknown goals.
-- The lizard henchman represents the lowest rank within the clan hierarchy. Armed with a spear and shield, these
-- rather simple warriors are trained to focus only on close-quarter combat. The henchman will act only under
-- direct orders from higher ranks, lacking serious independence and free
-- will.
monster.raceId = 2781
monster.Bestiary = {
	class = "Reptile",
	race = BESTY_RACE_REPTILE,
	toKill = 500,
	FirstUnlock = 25,
	SecondUnlock = 250,
	CharmsPoints = 15,
	Stars = 2,
	Occurrence = 0,
}

monster.health = 58
monster.maxHealth = 58
monster.race = "blood"
monster.corpse = 53078
monster.speed = 76

monster.changeTarget = { interval = 4000, chance = 15 }
monster.strategiesTarget = { nearest = 100 }

monster.flags = {
	attackable = true,
	hostile = true,
	summonable = false,
	convinceable = false,
	illusionable = true,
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
	{ id = 3031, chance = 71000, maxCount = 15 },
	{ id = 3447, chance = 20000, maxCount = 14 },
	{ id = 266, chance = 15000 },
	{ id = 53167, chance = 10000 },
	{ id = 3277, chance = 11000 },
	{ id = 3457, chance = 2000 },
	{ id = 53003, chance = 4000 },
	{ id = 5881, chance = 1000 },
	{ id = 5876, chance = 1000 },
	{ id = 3444, chance = 1000 },
}

monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, minDamage = 0, maxDamage = -15, condition = { type = CONDITION_POISON, totalDamage = 10, interval = 4000 } },
}

monster.defenses = {
	armor = 2,
	mitigation = 0.12,
}

monster.elements = {
	{ type = COMBAT_PHYSICALDAMAGE, percent = 0 },
	{ type = COMBAT_EARTHDAMAGE, percent = 15 },
	{ type = COMBAT_FIREDAMAGE, percent = -15 },
	{ type = COMBAT_DEATHDAMAGE, percent = 0 },
	{ type = COMBAT_ENERGYDAMAGE, percent = 0 },
	{ type = COMBAT_HOLYDAMAGE, percent = 0 },
	{ type = COMBAT_ICEDAMAGE, percent = 20 },
}

mType:register(monster)
