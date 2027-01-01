local mType = Game.createMonsterType("Infernoid Hound")
local monster = {}

monster.description = "an infernoid hound"
monster.experience = 102
monster.outfit = { lookType = 414 }

-- Bestiary lore:
-- Forged from molten debris and corrupted with pure hatred and malice, these infernal entities feed on chaos and
-- destruction. Their true origin remains unknown, yet sightings of these creatures have increased since the last great
-- earthquake. Rumours claim that they are connected to a new demonic force, seeking to prove its raging power and
-- establish dominance.
-- The infernoid hound is often referred to as the helldog of the layers beneath. Legends tell of demonic figures
-- training their hounds to obey every command, as they function as the first line of personal proctection. It is
-- unclear whether the hounds were created in their current form or if their master corrupted them into bloodhungry
-- hunters while also setting them apart from the typically fiery forms of other infernoids.
monster.raceId = 2787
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

monster.health = 86
monster.maxHealth = 86
monster.race = "fire"
monster.corpse = 53105
monster.speed = 95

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
	canWalkOnPoison = false,
}

monster.loot = {
	{ id = 3031, chance = 70000, maxCount = 20 }, -- gold coin
	{ id = 3447, chance = 50000, maxCount = 9 }, -- arrow
	{ id = 266, chance = 31000 }, -- health potion
	{ id = 53004, chance = 6000 }, -- infernoid ember
	{ id = 5897, chance = 4000 }, -- wolf paw
	{ id = 3577, chance = 2000 }, -- meat
	{ id = 3048, chance = 100 }, -- might ring
}

monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, minDamage = 0, maxDamage = -25 },
	{ name = "combat", interval = 2000, chance = 20, type = COMBAT_FIREDAMAGE, minDamage = 0, maxDamage = -25, range = 1, target = true, effect = CONST_ME_HITBYFIRE },
}

monster.defenses = {
	armor = 3,
	mitigation = 0.12,
	{ name = "combat", interval = 2000, chance = 20, type = COMBAT_HEALING, minDamage = 1, maxDamage = 8, target = false, effect = CONST_ME_MAGIC_BLUE },
}

monster.elements = {
	{ type = COMBAT_PHYSICALDAMAGE, percent = 0 },
	{ type = COMBAT_EARTHDAMAGE, percent = 5 },
	{ type = COMBAT_FIREDAMAGE, percent = 15 },
	{ type = COMBAT_DEATHDAMAGE, percent = 5 },
	{ type = COMBAT_ENERGYDAMAGE, percent = -5 },
	{ type = COMBAT_HOLYDAMAGE, percent = -10 },
	{ type = COMBAT_ICEDAMAGE, percent = -10 },
}

mType:register(monster)
