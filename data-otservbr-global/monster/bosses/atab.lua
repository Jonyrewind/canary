local mType = Game.createMonsterType("Atab")
local monster = {}

monster.description = "Atab"
monster.experience = 6800
monster.events = { "IksupanAtabDefeated", "IksupanAtabCharge", "IksupanAtabCombat" }
monster.outfit = {
	lookType = 1701,
	lookHead = 0,
	lookBody = 0,
	lookLegs = 0,
	lookFeet = 0,
	lookAddons = 0,
	lookMount = 0,
}

monster.bosstiary = {
	bossRaceId = 2438,
	bossRace = RARITY_BANE,
}

monster.health = 8100
monster.maxHealth = 8100
monster.race = "blood"
monster.corpse = 44448
monster.speed = 200
monster.manaCost = 0

monster.changeTarget = {
	interval = 4000,
	chance = 10,
}

monster.strategiesTarget = {
	nearest = 70,
	health = 10,
	damage = 10,
	random = 10,
}

monster.flags = {
	summonable = false,
	attackable = true,
	hostile = true,
	convinceable = false,
	pushable = false,
	rewardBoss = true,
	illusionable = false,
	canPushItems = true,
	canPushCreatures = true,
	staticAttackChance = 90,
	targetDistance = 1,
	runHealth = 0,
	healthHidden = false,
	isBlockable = false,
	canWalkOnEnergy = false,
	canWalkOnFire = true,
	canWalkOnPoison = true,
}

monster.voices = {
	interval = 5000,
	chance = 10,
	{ text = "You come with me now! FIGHT!", yell = true },
	{ text = "IT BURNS!!!", yell = true },
	{ text = "Crushing you will make me rise in their favour!", yell = true },
	{ text = "The Mitmah are legion!", yell = true },
	{ text = "Get out of here as long as you can!", yell = true },
	{ text = "I FEEL ELECTRIFIED!!!", yell = true },
}

monster.loot = {
	{ id = 44438, chance = 40000 }, -- broken mitmah necklace
	{ id = 44439, chance = 39000 }, -- crystal of the mitmah
	{ id = 44440, chance = 22000 }, -- yapunac dagger
	{ id = 44436, chance = 980 }, -- idol of Tukh
	{ id = 44673, chance = 330 }, -- Mitmah east key
}

monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, minDamage = -150, maxDamage = -735 },
	{ name = "combat", interval = 2000, chance = 20, type = COMBAT_EARTHDAMAGE, minDamage = -450, maxDamage = -625, radius = 3, effect = CONST_ME_POISONAREA, target = false },
	{ name = "combat", interval = 2000, chance = 20, type = COMBAT_PHYSICALDAMAGE, minDamage = -300, maxDamage = -650, range = 7, radius = 2, effect = CONST_ME_HITAREA, target = true },
	{ name = "combat", interval = 2000, chance = 15, type = COMBAT_DEATHDAMAGE, minDamage = -450, maxDamage = -715, radius = 3, effect = CONST_ME_MORTAREA, target = false },
}

monster.defenses = {
	defense = 45,
	armor = 50,
	mitigation = 3.59,
	{ name = "combat", interval = 6000, chance = 20, type = COMBAT_HEALING, minDamage = 450, maxDamage = 550, effect = CONST_ME_MAGIC_BLUE, target = false },
}

monster.elements = {
	{ type = COMBAT_PHYSICALDAMAGE, percent = 0 },
	{ type = COMBAT_ENERGYDAMAGE, percent = -15 },
	{ type = COMBAT_EARTHDAMAGE, percent = 0 },
	{ type = COMBAT_FIREDAMAGE, percent = 0 },
	{ type = COMBAT_LIFEDRAIN, percent = 0 },
	{ type = COMBAT_MANADRAIN, percent = 0 },
	{ type = COMBAT_DROWNDAMAGE, percent = 0 },
	{ type = COMBAT_ICEDAMAGE, percent = 0 },
	{ type = COMBAT_HOLYDAMAGE, percent = 50 },
	{ type = COMBAT_DEATHDAMAGE, percent = 0 },
}

monster.immunities = {
	{ type = "paralyze", condition = true },
	{ type = "outfit", condition = false },
	{ type = "invisible", condition = true },
	{ type = "bleed", condition = false },
}

mType:register(monster)
