local mType = Game.createMonsterType("Pirate Quartermaster")
local monster = {}

monster.description = "a pirate quartermaster"
monster.experience = 95
monster.outfit = { lookType = 151, lookHead = 114, lookBody = 19, lookLegs = 23, lookFeet = 40, lookAddons = 2 }

-- Bestiary lore:
-- Pirates are the crime lords of the sea, always seeking to claim the wealth of others. Every ship requires a loyal crew,
-- usually consisting of former sailors, escaped prisoners and treasure hunters alike. Each member has a specific role
-- ensuring the ship remains functional and prepared for battle, even during the harshest conditions on the open sea.
-- The pirate quartermaster serves as the captain's right hand and holds the second most authority. They are responsible
-- for managing resources like food and water and maintaining order among the crew. Therefore, the quartermaster also
-- had the authority to punish members for not obeying commands, in rare cases even resulting in sentencing a troublemaker
-- to walk the plank. In combat, the quartermaster is fighting from a distance while supporting his wounded crew with healing.
monster.raceId = 2779
monster.Bestiary = {
	class = "Human",
	race = BESTY_RACE_HUMAN,
	toKill = 500,
	FirstUnlock = 25,
	SecondUnlock = 250,
	CharmsPoints = 15,
	Stars = 2,
	Occurrence = 0,
	Locations = "Aragonia, Goroma, Targuna.",
}

monster.health = 80
monster.maxHealth = 80
monster.race = "blood"
monster.corpse = 53103
monster.speed = 85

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
	{ id = 3031, chance = 61000, maxCount = 20 }, -- gold coin
	{ id = 268, chance = 29000 }, -- mana potion
	{ id = 53002, chance = 7000 }, -- gold tooth
	{ id = 5792, chance = 1000 }, -- die
	{ id = 5918, chance = 1000 }, -- pirate knee breeches
	{ id = 5927, chance = 1000 }, -- pirate bag
	{ id = 6097, chance = 100 }, -- hook
	{ id = 6098, chance = 100 }, -- eye patch
	{ id = 6126, chance = 100 }, -- peg leg
}

monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, minDamage = 0, maxDamage = -30 },
	{ name = "combat", interval = 2000, chance = 20, type = COMBAT_ICEDAMAGE, minDamage = 0, maxDamage = -20, range = 4, shootEffect = CONST_ANI_ICE, target = true, effect = CONST_ME_ICEATTACK },
}

monster.defenses = {
	armor = 3,
	mitigation = 0.2,
	{ name = "combat", interval = 2000, chance = 20, type = COMBAT_HEALING, minDamage = 5, maxDamage = 10, radius = 3, effect = CONST_ME_MAGIC_GREEN, target = false },
}

monster.elements = {
	{ type = COMBAT_PHYSICALDAMAGE, percent = 0 },
	{ type = COMBAT_EARTHDAMAGE, percent = -5 },
	{ type = COMBAT_FIREDAMAGE, percent = -5 },
	{ type = COMBAT_DEATHDAMAGE, percent = 0 },
	{ type = COMBAT_ENERGYDAMAGE, percent = -5 },
	{ type = COMBAT_HOLYDAMAGE, percent = 5 },
	{ type = COMBAT_ICEDAMAGE, percent = 5 },
}

monster.events = { "TargunaPirateDeath" }

mType:register(monster)
