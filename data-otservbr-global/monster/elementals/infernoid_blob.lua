local mType = Game.createMonsterType("Infernoid Blob")
local monster = {}

monster.description = "an infernoid blob"
monster.experience = 100
monster.outfit = { lookType = 49 }

-- Bestiary lore:
-- Forged from molten debris and corrupted with pure hatred and malice, these infernal entities feed on chaos and
-- destruction. Their true origin remains unknown, yet sightings of these creatures have increased since the last great
-- earthquake. Rumours claim that they are connected to a new demonic force, seeking to prove its raging power and
-- establish dominance.
-- The infernoid blob outlines a round lava-shaped entity encasing a core of concentrated rage. Though it appears smaller
-- than other similar entities, this molten creature is far from harmless. It can unleash an array of fire attacks and
-- occasionally radiate a scorching area of pure heat around itself, burning anything that comes to close.
monster.raceId = 2786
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

monster.health = 85
monster.maxHealth = 85
monster.race = "fire"
monster.corpse = 8136
monster.speed = 85

monster.light = { level = 4, color = 208 }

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
	canWalkOnFire = true,
	canWalkOnEnergy = false,
	canWalkOnPoison = false,
}

monster.loot = {
	{ id = 3031, chance = 59000, maxCount = 14 }, -- gold coin
	{ id = 268, chance = 25000 }, -- mana potion
	{ id = 53167, chance = 10000 }, -- sail pass
	{ id = 53004, chance = 5000 }, -- infernoid ember
	{ id = 3731, chance = 2000 }, -- fire mushroom
	{ id = 12600, chance = 500 }, -- coal
	{ id = 3048, chance = 100 }, -- might ring
}

monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, minDamage = 0, maxDamage = -25 },
	{ name = "combat", interval = 2000, chance = 20, type = COMBAT_FIREDAMAGE, minDamage = 0, maxDamage = -25, radius = 3, target = false, effect = CONST_ME_FIREAREA },
}

monster.defenses = { armor = 2, mitigation = 0.12 }

monster.elements = {
	{ type = COMBAT_PHYSICALDAMAGE, percent = 0 },
	{ type = COMBAT_EARTHDAMAGE, percent = 0 },
	{ type = COMBAT_FIREDAMAGE, percent = 30 },
	{ type = COMBAT_DEATHDAMAGE, percent = 0 },
	{ type = COMBAT_ENERGYDAMAGE, percent = -10 },
	{ type = COMBAT_HOLYDAMAGE, percent = 0 },
	{ type = COMBAT_ICEDAMAGE, percent = -15 },
}

mType:register(monster)
