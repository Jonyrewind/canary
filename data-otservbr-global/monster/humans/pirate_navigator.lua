local mType = Game.createMonsterType("Pirate Navigator")
local monster = {}

monster.description = "a pirate navigator"
monster.experience = 75
monster.outfit = { lookType = 93 }

-- Bestiary lore:
-- Pirates are the crime lords of the sea, always seeking to claim the wealth of others. Every ship requires a loyal crew,
-- usually consisting of former sailors, escaped prisoners and treasure hunters alike. Each member has a specific role
-- ensuring the ship remains functional and prepared for battle, even during the harshest conditions on the open sea.
-- The pirate navigator is responsible for piloting the ship even through the most dangerous of uncharted waters, a task
-- that requires many years of experience, as maps and charts are often unreliable or nonexistent. The whole crew relies
-- on the navigator's expertise in currents, coastlines and astronomy in order to reach their destined treasure without
-- vanishing into the abyss.
monster.raceId = 2776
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

monster.health = 64
monster.maxHealth = 64
monster.race = "blood"
monster.corpse = 53099
monster.speed = 77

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
	{ id = 268, chance = 25000 }, -- mana potion
	{ id = 3031, chance = 70000, maxCount = 16 }, -- gold coin
	{ id = 3447, chance = 20000, maxCount = 14 }, -- arrow
	{ id = 53167, chance = 9000 }, -- sail pass
	{ id = 3003, chance = 3000 }, -- rope
	{ id = 3277, chance = 6000 }, -- spear
	{ id = 53002, chance = 5000 }, -- gold tooth
	{ id = 5917, chance = 1000 }, -- bandana
	{ id = 5928, chance = 1000 }, -- empty goldfish bowl
	{ id = 6097, chance = 500 }, -- hook
	{ id = 6098, chance = 500 }, -- eye patch
	{ id = 6126, chance = 500 }, -- peg leg
}

monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, minDamage = 0, maxDamage = -22 },
	{ name = "combat", interval = 2000, chance = 20, type = COMBAT_ICEDAMAGE, minDamage = 0, maxDamage = -13, range = 1, target = true, effect = CONST_ME_ICEATTACK },
}

monster.defenses = { armor = 2, mitigation = 0.08 }

monster.elements = {
	{ type = COMBAT_PHYSICALDAMAGE, percent = -10 },
	{ type = COMBAT_EARTHDAMAGE, percent = 0 },
	{ type = COMBAT_FIREDAMAGE, percent = -10 },
	{ type = COMBAT_DEATHDAMAGE, percent = -5 },
	{ type = COMBAT_ENERGYDAMAGE, percent = -5 },
	{ type = COMBAT_HOLYDAMAGE, percent = 0 },
	{ type = COMBAT_ICEDAMAGE, percent = 5 },
}

monster.events = { "TargunaPirateDeath" }

mType:register(monster)
