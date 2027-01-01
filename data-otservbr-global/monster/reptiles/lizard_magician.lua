local mType = Game.createMonsterType("Lizard Magician")
local monster = {}

monster.description = "a lizard magician"
monster.experience = 75
monster.outfit = { lookType = 1928, lookHead = 117, lookBody = 4, lookLegs = 20, lookFeet = 57 }

-- Hidden deep inside ancient ruins and forsaken temples, a new green-scaled lizard tribe has arisen from the shadows.
-- These reptiles serve the head of the clan by following every order in pursuit of a greater cause. The clan gathers
-- resources, recruits new members and trains in secrecy to build up strength in order to accomplish their yet unknown goals.
-- The lizard magician is an arcane novice, that mastered the arts of destruction and restoration. With
-- earth-focused attack spells, this caster deals damage from range and supports allies with recovery spells.
-- Armed with a wand and a magic tome, it not only supports other more versed melee fighters on the frontlines
-- but can output crucial damage from
-- range.
monster.raceId = 2782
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

monster.health = 62
monster.maxHealth = 62
monster.race = "blood"
monster.corpse = 53082
monster.speed = 80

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
	targetDistance = 4,
	runHealth = 0,
	canWalkOnFire = false,
	canWalkOnEnergy = false,
	canWalkOnPoison = false,
}

monster.loot = {
	{ id = 3031, chance = 65000, maxCount = 14 },
	{ id = 268, chance = 32000 },
	{ id = 3565, chance = 9000 },
	{ id = 53003, chance = 4000 },
	{ id = 5881, chance = 1000 },
	{ id = 5876, chance = 1000 },
	{ id = 3407, chance = 1000 },
}

monster.attacks = {
	{ name = "combat", interval = 2000, chance = 100, minDamage = 0, maxDamage = -20, type = COMBAT_PHYSICALDAMAGE, range = 4, target = true, shootEffect = CONST_ANI_SMALLSTONE },
	{ name = "combat", interval = 2000, chance = 20, type = COMBAT_EARTHDAMAGE, minDamage = 0, maxDamage = -15, range = 4, shootEffect = CONST_ANI_EARTH, target = true, effect = CONST_ME_HITBYPOISON },
}

monster.defenses = {
	armor = 1,
	mitigation = 0.16,
	{ name = "combat", interval = 2000, chance = 20, type = COMBAT_HEALING, minDamage = 5, maxDamage = 10, radius = 3, effect = CONST_ME_MAGIC_GREEN, target = false },
}

monster.elements = {
	{ type = COMBAT_PHYSICALDAMAGE, percent = -10 },
	{ type = COMBAT_EARTHDAMAGE, percent = 20 },
	{ type = COMBAT_FIREDAMAGE, percent = -5 },
	{ type = COMBAT_DEATHDAMAGE, percent = -5 },
	{ type = COMBAT_ENERGYDAMAGE, percent = 5 },
	{ type = COMBAT_HOLYDAMAGE, percent = 0 },
	{ type = COMBAT_ICEDAMAGE, percent = -5 },
}

mType:register(monster)
