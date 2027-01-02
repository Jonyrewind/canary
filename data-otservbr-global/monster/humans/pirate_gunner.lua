local mType = Game.createMonsterType("Pirate Gunner")
local monster = {}

monster.description = "a pirate gunner"
monster.experience = 80
monster.outfit = { lookType = 97 }

-- Bestiary lore:
-- Pirates are the crime lords of the sea, always seeking to claim the wealth of others. Every ship requires a loyal crew,
-- usually consisting of former sailors, escaped prisoners and treasure hunters alike. Each member has a specific role
-- ensuring the ship remains functional and prepared for battle, even during the harshest conditions on the open sea.
-- The pirate gunner operates the ship's artillery, often requiring a handful of men to operate a single cannon as they
-- were in charge of aiming, firing, resetting, swabbing and loading the cannons. These weapons play a big part in naval
-- battles, where the fight for precious treasure often cost many lives. Not only are these gunmen experts in ship-to-ship
-- combat, they are often skilled at hand-to-hand fighting and also know there way around throwable explosives, which
-- could devastate anything on impact.
monster.raceId = 2777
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

monster.health = 68
monster.maxHealth = 68
monster.race = "blood"
monster.corpse = 53100
monster.speed = 75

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
	{ id = 266, chance = 25000 }, -- health potion
	{ id = 3031, chance = 80000, maxCount = 16 }, -- gold coin
	{ id = 3298, chance = 9000, maxCount = 3 }, -- throwing knife
	{ id = 3273, chance = 2000 }, -- sabre
	{ id = 53002, chance = 5000 }, -- gold tooth
	{ id = 2920, chance = 1000 }, -- torch
	{ id = 6095, chance = 1000 }, -- pirate shirt
	{ id = 6097, chance = 500 }, -- hook
	{ id = 6098, chance = 500 }, -- eye patch
	{ id = 6126, chance = 500 }, -- peg leg
}

monster.attacks = {
	{ name = "combat", interval = 2000, chance = 100, type = COMBAT_PHYSICALDAMAGE, minDamage = 0, maxDamage = -25, range = 4, target = true, shootEffect = CONST_ANI_EXPLOSION, effect = CONST_ME_EXPLOSIONHIT },
}

monster.defenses = { armor = 2, mitigation = 0.12 }

monster.elements = {
	{ type = COMBAT_PHYSICALDAMAGE, percent = -5 },
	{ type = COMBAT_EARTHDAMAGE, percent = 5 },
	{ type = COMBAT_FIREDAMAGE, percent = 5 },
	{ type = COMBAT_DEATHDAMAGE, percent = -5 },
	{ type = COMBAT_ENERGYDAMAGE, percent = -5 },
	{ type = COMBAT_HOLYDAMAGE, percent = 0 },
	{ type = COMBAT_ICEDAMAGE, percent = -5 },
}

monster.events = { "TargunaPirateDeath" }

mType:register(monster)
