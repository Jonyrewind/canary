local mType = Game.createMonsterType("Lizard Executioner")
local monster = {}

monster.description = "a lizard executioner"
monster.experience = 90
monster.outfit = { lookType = 1929, lookHead = 114, lookBody = 57, lookLegs = 75, lookFeet = 75 }

-- Hidden deep inside ancient ruins and forsaken temples, a new green-scaled lizard tribe has arisen from the shadows.
-- These reptiles serve the head of the clan by following every order in pursuit of a greater cause. The clan gathers
-- resources, recruits new members and trains in secrecy to build up strength in order to accomplish their yet unknown goals.
-- The Lizard Executioner represents the highest achievable rank in the hidden lizard clan, only receiving
-- contracts from the commander himself. Due to their mysterious darker appearance, these elite warriors
-- specialise in nightly sabotage, capture or assassination of high-value targets. Equipped with high-tier
-- equipment and perfect expertise in combat, this scaled warrior is feared by those how know about their still
-- mysterious
-- origins.
monster.raceId = 2784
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

monster.health = 74
monster.maxHealth = 74
monster.race = "blood"
monster.corpse = 53094
monster.speed = 82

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

monster.voices = {
	interval = 5000,
	chance = 10,
	{ text = "Zztab Zztab", yell = false },
	{ text = "Zzzzz!", yell = false },
}

monster.loot = {
	{ id = 3031, chance = 61000, maxCount = 25 },
	{ id = 266, chance = 21000 },
	{ id = 53003, chance = 5000 },
	{ id = 5881, chance = 1000 },
	{ id = 5876, chance = 1000 },
	{ id = 3286, chance = 1000 },
	{ id = 3445, chance = 1000 },
	{ id = 3345, chance = 1000 },
	{ id = 3276, chance = 1000 },
}

monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, minDamage = 0, maxDamage = -25 },
	{ name = "combat", interval = 2000, chance = 20, type = COMBAT_EARTHDAMAGE, minDamage = 0, maxDamage = -25, range = 1, target = true, effect = CONST_ME_HITBYPOISON },
}

monster.defenses = {
	armor = 3,
	mitigation = 0.16,
}

monster.elements = {
	{ type = COMBAT_PHYSICALDAMAGE, percent = 0 },
	{ type = COMBAT_EARTHDAMAGE, percent = 20 },
	{ type = COMBAT_FIREDAMAGE, percent = -10 },
	{ type = COMBAT_DEATHDAMAGE, percent = 0 },
	{ type = COMBAT_ENERGYDAMAGE, percent = 0 },
	{ type = COMBAT_HOLYDAMAGE, percent = -10 },
	{ type = COMBAT_ICEDAMAGE, percent = 0 },
}

mType:register(monster)
