local mType = Game.createMonsterType("Lizard Commander")
local monster = {}

monster.description = "a lizard commander"
monster.experience = 240
monster.outfit = { lookType = 1930, lookHead = 117, lookBody = 6, lookLegs = 11, lookFeet = 79 }

-- Hidden deep inside ancient ruins and forsaken temples, a new green-scaled lizard tribe has arisen from the shadows.
-- These reptiles serve the head of the clan by following every order in pursuit of a greater cause. The clan gathers
-- resources, recruits new members and trains in secrecy to build up strength in order to accomplish their yet unknown goals.
-- The commander is the undisputed leader of the clan, ruling with military authority and unmatched combat
-- expertise. Armed with a uniquely crafted poisonous spear and a massive scale shield, the commander has
-- everything he needs to defeat any enemy coming its way. Although it still remains uncertain which corrupted
-- ritual the fierce commander had to endure in order to claim their lead. Undoubtedly, witchcraft and sacrifice
-- had to be a part of the
-- ascension.
monster.raceId = 2785
monster.Bestiary = {
	class = "Reptile",
	race = BESTY_RACE_REPTILE,
	toKill = 500,
	FirstUnlock = 25,
	SecondUnlock = 250,
	CharmsPoints = 15,
	Stars = 2,
	Occurrence = 2,
}

monster.health = 160
monster.maxHealth = 160
monster.race = "blood"
monster.corpse = 53090
monster.speed = 88

monster.changeTarget = { interval = 4000, chance = 15 }
monster.strategiesTarget = { nearest = 100 }

monster.flags = {
	attackable = true,
	hostile = true,
	summonable = false,
	convinceable = false,
	illusionable = false,
	pushable = true,
	canPushItems = true,
	canPushCreatures = false,
	targetDistance = 1,
	runHealth = 0,
	canWalkOnFire = false,
	canWalkOnEnergy = true,
	canWalkOnPoison = true,
}

monster.voices = {
	interval = 5000,
	chance = 10,
	{ text = "Way to zzlow!", yell = false },
	{ text = "Thizz is our temple!", yell = false },
}

monster.loot = {
	{ id = 3031, chance = 76000, minCount = 18, maxCount = 22 },
	{ id = 266, chance = 31000, minCount = 2, maxCount = 4 },
	{ id = 268, chance = 29000, minCount = 3, maxCount = 3 },
	{ id = 3085, chance = 52000 },
	{ id = 3377, chance = 7000 },
	{ id = 53003, chance = 18000 },
	{ id = 3032, chance = 4000 },
	{ id = 5876, chance = 500 },
	{ id = 5881, chance = 1000 },
}

monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, minDamage = 0, maxDamage = -30 },
	{ name = "combat", interval = 2000, chance = 20, type = COMBAT_EARTHDAMAGE, minDamage = 0, maxDamage = -25, range = 1, target = true, effect = CONST_ME_HITBYPOISON },
}

monster.defenses = {
	armor = 4,
	mitigation = 0.24,
}

monster.elements = {
	{ type = COMBAT_PHYSICALDAMAGE, percent = 0 },
	{ type = COMBAT_EARTHDAMAGE, percent = 15 },
	{ type = COMBAT_FIREDAMAGE, percent = -10 },
	{ type = COMBAT_DEATHDAMAGE, percent = 0 },
	{ type = COMBAT_ENERGYDAMAGE, percent = 0 },
	{ type = COMBAT_HOLYDAMAGE, percent = -5 },
	{ type = COMBAT_ICEDAMAGE, percent = -5 },
}

monster.immunities = {
	{ type = "paralyze", condition = true },
	{ type = "invisible", condition = true },
}

monster.events = { "TargunaCommanderDeath" }

mType:register(monster)
