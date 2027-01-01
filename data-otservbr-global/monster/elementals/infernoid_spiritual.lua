local mType = Game.createMonsterType("Infernoid Spiritual")
local monster = {}

monster.description = "an infernoid spiritual"
monster.experience = 120
monster.outfit = { lookType = 243 }

-- Bestiary lore:
-- Forged from molten debris and corrupted with pure hatred and malice, these infernal entities feed on chaos and
-- destruction. Their true origin remains unknown, yet sightings of these creatures have increased since the last great
-- earthquake. Rumours claim that they are connected to a new demonic force, seeking to prove its raging power and
-- establish dominance.
-- The infernoid spiritual is an enhanced and armoured version of its pure soul, empowered by even more evil magic or
-- hatred towards intruders or enemies alike. It attacks with a multitude of fire spells, burning everything in its path
-- to eliminate its prey. The spiritual is often tasked with protecting important areas or valuable resources.
monster.raceId = 2789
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

monster.health = 102
monster.maxHealth = 102
monster.race = "fire"
monster.corpse = 53107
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
	isBlockable = false,
	canWalkOnFire = true,
	canWalkOnEnergy = false,
	canWalkOnPoison = true,
}

monster.loot = {
	{ id = 3031, chance = 76000, maxCount = 22 }, -- gold coin
	{ id = 3449, chance = 32000, maxCount = 9 }, -- burst arrow
	{ id = 268, chance = 26000 }, -- mana potion
	{ id = 266, chance = 15000 }, -- health potion
	{ id = 53004, chance = 8000 }, -- infernoid ember
	{ id = 3731, chance = 3000 }, -- fire mushroom
	{ id = 12600, chance = 500 }, -- coal
	{ id = 3048, chance = 100 }, -- might ring
}

monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, minDamage = 0, maxDamage = -25 },
	{ name = "combat", interval = 2000, chance = 20, type = COMBAT_FIREDAMAGE, minDamage = 0, maxDamage = -20, radius = 3, target = false, effect = CONST_ME_FIREAREA },
}

monster.defenses = { armor = 3, mitigation = 0.2 }

monster.elements = {
	{ type = COMBAT_PHYSICALDAMAGE, percent = 0 },
	{ type = COMBAT_EARTHDAMAGE, percent = 0 },
	{ type = COMBAT_FIREDAMAGE, percent = 30 },
	{ type = COMBAT_DEATHDAMAGE, percent = 5 },
	{ type = COMBAT_ENERGYDAMAGE, percent = -10 },
	{ type = COMBAT_HOLYDAMAGE, percent = 0 },
	{ type = COMBAT_ICEDAMAGE, percent = -10 },
}

mType:register(monster)
