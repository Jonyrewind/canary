local mType = Game.createMonsterType("Sea Captain")
local monster = {}

monster.description = "a sea captain"
monster.experience = 280
monster.outfit = { lookType = 98 }

-- Bestiary lore:
-- Pirates are the crime lords of the sea, always seeking to claim the wealth of others. Every ship requires a loyal crew,
-- usually consisting of former sailors, escaped prisoners and treasure hunters alike. Each member has a specific role
-- ensuring the ship remains functional and prepared for battle, even during the harshest conditions on the open sea.
-- The sea captain is the respected leader of the pirate crew, capable of commanding, navigating and leading the way of
-- the dangerous crew to their desired wealth. Often depicted wearing a tricorne and fine coat, the captain would lead
-- the attack, showing off their remarkable skills in close-quarters sword fighting to anyone bold enough to fight back.
monster.raceId = 2780
monster.Bestiary = {
	class = "Human",
	race = BESTY_RACE_HUMAN,
	toKill = 500,
	FirstUnlock = 25,
	SecondUnlock = 250,
	CharmsPoints = 15,
	Stars = 2,
	Occurrence = 2,
	Locations = "Aragonia, Goroma, Targuna.",
}

monster.health = 190
monster.maxHealth = 190
monster.race = "blood"
monster.corpse = 53102
monster.speed = 92

monster.changeTarget = { interval = 4000, chance = 15 }
monster.strategiesTarget = { nearest = 100 }

monster.flags = {
	attackable = true,
	hostile = true,
	summonable = false,
	convinceable = false,
	illusionable = false,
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
	{ id = 266, chance = 30000, maxCount = 4 }, -- health potion
	{ id = 268, chance = 28000, maxCount = 3 }, -- mana potion
	{ id = 3031, chance = 100000, maxCount = 30 }, -- gold coin
	{ id = 3273, chance = 9000 }, -- sabre
	{ id = 53002, chance = 21000 }, -- gold tooth
	{ id = 53005, chance = 5000 }, -- sailor's burn cure
	{ id = 5461, chance = 500 }, -- pirate boots
	{ id = 5552, chance = 1000 }, -- rum flask
	{ id = 5926, chance = 1000 }, -- pirate backpack
	{ id = 5927, chance = 1000 }, -- pirate bag
	{ id = 6096, chance = 1000 }, -- pirate hat
	{ id = 2995, chance = 100 }, -- piggy bank
}

monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, minDamage = 0, maxDamage = -35 },
	{ name = "combat", interval = 2000, chance = 20, type = COMBAT_ICEDAMAGE, minDamage = 0, maxDamage = -25, range = 1, target = true, effect = CONST_ME_ICEATTACK },
}

monster.defenses = { armor = 4, mitigation = 0.24 }

monster.elements = {
	{ type = COMBAT_PHYSICALDAMAGE, percent = 5 },
	{ type = COMBAT_EARTHDAMAGE, percent = 0 },
	{ type = COMBAT_FIREDAMAGE, percent = 0 },
	{ type = COMBAT_DEATHDAMAGE, percent = 0 },
	{ type = COMBAT_ENERGYDAMAGE, percent = -5 },
	{ type = COMBAT_HOLYDAMAGE, percent = 5 },
	{ type = COMBAT_ICEDAMAGE, percent = 5 },
}

monster.immunities = {
	{ type = "paralyze", condition = true },
	{ type = "invisible", condition = true },
}

mType:register(monster)
