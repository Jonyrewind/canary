local mType = Game.createMonsterType("Infernoid Soul")
local monster = {}

monster.description = "an infernoid soul"
monster.experience = 115
monster.outfit = { lookType = 242 }

-- Bestiary lore:
-- Forged from molten debris and corrupted with pure hatred and malice, these infernal entities feed on chaos and
-- destruction. Their true origin remains unknown, yet sightings of these creatures have increased since the last great
-- earthquake. Rumours claim that they are connected to a new demonic force, seeking to prove its raging power and
-- establish dominance.
-- The infernoid soul seems to be closely related to other elementals, though it appears to be a weaker version of other
-- entities that can be found in the most dangerous Tibian areas. Nearly every casual equipment melts on impact, making
-- it difficult to fight and even harder to survive. This is especially true as surrounding lava or fire seems to empower
-- their abilities and strength.
monster.raceId = 2788
monster.Bestiary = {
	class = "Elemental",
	race = BESTY_RACE_ELEMENTAL,
	toKill = 500,
	FirstUnlock = 25,
	SecondUnlock = 250,
	CharmsPoints = 15,
	Stars = 2,
	Occurrence = 0,
	Locations = "Crimson Court, Targuna.",
}

monster.health = 95
monster.maxHealth = 95
monster.race = "fire"
monster.corpse = 53106
monster.speed = 92

monster.light = { level = 5, color = 206 }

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
	isBlockable = true,
	canWalkOnFire = true,
	canWalkOnEnergy = false,
	canWalkOnPoison = false,
}

monster.loot = {
	{ id = 3031, chance = 65000, maxCount = 15 }, -- gold coin
	{ id = 3449, chance = 20000, maxCount = 9 }, -- burst arrow
	{ id = 268, chance = 20000 }, -- mana potion
	{ id = 53004, chance = 8000 }, -- infernoid ember
	{ id = 2920, chance = 2000 }, -- torch
	{ id = 3731, chance = 3000 }, -- fire mushroom
	{ id = 12600, chance = 500 }, -- coal
	{ id = 3048, chance = 100 }, -- might ring
}

monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, minDamage = 0, maxDamage = -25 },
	{ name = "combat", interval = 2000, chance = 20, type = COMBAT_FIREDAMAGE, minDamage = 0, maxDamage = -20, range = 1, target = true, effect = CONST_ME_HITBYFIRE },
}

monster.defenses = { armor = 2, mitigation = 0.12 }

monster.elements = {
	{ type = COMBAT_PHYSICALDAMAGE, percent = 0 },
	{ type = COMBAT_EARTHDAMAGE, percent = 0 },
	{ type = COMBAT_FIREDAMAGE, percent = 30 },
	{ type = COMBAT_DEATHDAMAGE, percent = 5 },
	{ type = COMBAT_ENERGYDAMAGE, percent = -10 },
	{ type = COMBAT_HOLYDAMAGE, percent = 0 },
	{ type = COMBAT_ICEDAMAGE, percent = -15 },
}

mType:register(monster)
