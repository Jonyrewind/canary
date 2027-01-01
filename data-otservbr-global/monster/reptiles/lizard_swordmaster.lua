local mType = Game.createMonsterType("Lizard Swordmaster")
local monster = {}

monster.description = "a lizard swordmaster"
monster.experience = 80
monster.outfit = { lookType = 1929, lookHead = 117, lookBody = 4, lookLegs = 11, lookFeet = 6 }

-- Hidden deep inside ancient ruins and forsaken temples, a new green-scaled lizard tribe has arisen from the shadows.
-- These reptiles serve the head of the clan by following every order in pursuit of a greater cause. The clan gathers
-- resources, recruits new members and trains in secrecy to build up strength in order to accomplish their yet unknown goals.
-- Swordmasters have perfected close-up sword combat using the signature scytheblade coated in an unknown
-- poisonous substance. Due to their higher rank in the military, swordmasters are granted superior armour and
-- equipment, making them more durable and even more dangerous than the lower-ranked combatants. They are also
-- entrusted with commanding warriors beneath them, leading them into battle with experience and unmatched
-- discipline.
monster.raceId = 2783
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

monster.health = 68
monster.maxHealth = 68
monster.race = "blood"
monster.corpse = 53086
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

monster.voices = {
	interval = 5000,
	chance = 10,
	{ text = "My zzword will guide me!", yell = false },
	{ text = "Thizz will be your end!", yell = false },
}

monster.loot = {
	{ id = 3031, chance = 65000, maxCount = 22 },
	{ id = 266, chance = 15000 },
	{ id = 3447, chance = 15000, maxCount = 14 },
	{ id = 53003, chance = 6000 },
	{ id = 5881, chance = 1000 },
	{ id = 5876, chance = 1000 },
	{ id = 3345, chance = 1000 },
	{ id = 3445, chance = 1000 },
}

monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, minDamage = 0, maxDamage = -20 },
	{ name = "combat", interval = 2000, chance = 20, type = COMBAT_EARTHDAMAGE, minDamage = 0, maxDamage = -15, range = 1, target = true, effect = CONST_ME_HITBYPOISON },
}

monster.defenses = {
	armor = 3,
	mitigation = 0.12,
}

monster.elements = {
	{ type = COMBAT_PHYSICALDAMAGE, percent = 0 },
	{ type = COMBAT_EARTHDAMAGE, percent = 20 },
	{ type = COMBAT_FIREDAMAGE, percent = -10 },
	{ type = COMBAT_DEATHDAMAGE, percent = 0 },
	{ type = COMBAT_ENERGYDAMAGE, percent = 0 },
	{ type = COMBAT_HOLYDAMAGE, percent = 0 },
	{ type = COMBAT_ICEDAMAGE, percent = 0 },
}

mType:register(monster)
