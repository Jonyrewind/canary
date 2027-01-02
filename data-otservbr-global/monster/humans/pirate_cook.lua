local mType = Game.createMonsterType("Pirate Cook")
local monster = {}

monster.description = "a pirate cook"
monster.experience = 105
monster.outfit = { lookType = 96 }

-- Bestiary lore:
-- Pirates are the crime lords of the sea, always seeking to claim the wealth of others. Every ship requires a loyal crew,
-- usually consisting of former sailors, escaped prisoners and treasure hunters alike. Each member has a specific role
-- ensuring the ship remains functional and prepared for battle, even during the harshest conditions on the open sea.
-- Pirate cooks are often inexperienced deckhands or low-ranking sailors seeking new adventures at sea. Food aboard
-- a pirate ship can become scarce and cooks are known to hide sought-after rations from others to avoid hunger
-- themselves. Despite their title, the cook commonly had to perform amputations after battle when no real surgeon is
-- available. This task earned them the feared nickname "sea butcher". Their experience with blades makes them
-- surprisingly capable fighters in close combat.
monster.raceId = 2778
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

monster.health = 90
monster.maxHealth = 90
monster.race = "blood"
monster.corpse = 53101
monster.speed = 70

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
	{ id = 266, chance = 24000 }, -- health potion
	{ id = 3031, chance = 70000, maxCount = 14 }, -- gold coin
	{ id = 53002, chance = 8000 }, -- gold tooth
	{ id = 5710, chance = 2000 }, -- light shovel
	{ id = 5552, chance = 1000 }, -- rum flask
	{ id = 5918, chance = 1000 }, -- pirate knee breeches
	{ id = 6097, chance = 500 }, -- hook
	{ id = 6126, chance = 500 }, -- peg leg
	{ id = 6098, chance = 500 }, -- eye patch
}

monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, minDamage = 0, maxDamage = -25 },
	{ name = "combat", interval = 2000, chance = 20, type = COMBAT_ICEDAMAGE, minDamage = 0, maxDamage = -20, range = 1, target = true, effect = CONST_ME_ICEATTACK },
}

monster.defenses = { armor = 0, mitigation = 0.2 }

monster.elements = {
	{ type = COMBAT_PHYSICALDAMAGE, percent = 0 },
	{ type = COMBAT_EARTHDAMAGE, percent = -5 },
	{ type = COMBAT_FIREDAMAGE, percent = 0 },
	{ type = COMBAT_DEATHDAMAGE, percent = -5 },
	{ type = COMBAT_ENERGYDAMAGE, percent = 0 },
	{ type = COMBAT_HOLYDAMAGE, percent = 0 },
	{ type = COMBAT_ICEDAMAGE, percent = 5 },
}

monster.events = { "TargunaPirateDeath" }

mType:register(monster)
