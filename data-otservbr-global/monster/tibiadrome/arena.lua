-- Base stats for wave zero. The encounter scales these instances after placement.
local roster = {
	{ name = "Murmillion", look = 1422, corpse = 36898, hp = 1100, hit = 72, armor = 18 },
	{ name = "Scissorion", look = 1423, corpse = 36902, hp = 950, hit = 110, invisible = true },
	{ name = "Hoodinion", look = 1424, corpse = 36906, hp = 800, hit = 66, ranged = true, burst = true },
	{ name = "Mearidion", look = 1425, corpse = 36910, hp = 850, hit = 85, ranged = true },
	{ name = "Domestikion", look = 1426, corpse = 36914, hp = 750, hit = 50 },
}

for _, spec in ipairs(roster) do
	local monster = Game.createMonsterType(spec.name)
	local defenses = { defense = spec.armor or 8, armor = spec.armor or 6 }
	if spec.invisible then
		defenses[1] = { name = "invisible", interval = 4000, chance = 25, duration = 2000, effect = CONST_ME_MAGIC_BLUE }
	end
	local attack = { name = "melee", interval = 2000, chance = 100, minDamage = -15, maxDamage = -spec.hit }
	if spec.ranged then
		attack.name = "combat"
		attack.type = COMBAT_PHYSICALDAMAGE
		attack.range = 7
		attack.target = true
		attack.shootEffect = spec.burst and CONST_ANI_EXPLOSION or CONST_ANI_ARROW
		attack.effect = spec.burst and CONST_ME_EXPLOSIONAREA or CONST_ME_HITAREA
		attack.radius = spec.burst and 1 or nil
	end
	monster:register({
		description = "a " .. spec.name:lower(),
		outfit = { lookType = spec.look },
		experience = 0,
		health = spec.hp,
		maxHealth = spec.hp,
		speed = 180,
		race = "blood",
		corpse = spec.corpse,
		changeTarget = { interval = 4000, chance = 20 },
		strategiesTarget = { nearest = 80, damage = 20 },
		flags = {
			summonable = false,
			attackable = true,
			hostile = true,
			convinceable = false,
			pushable = false,
			illusionable = false,
			canPushItems = true,
			canPushCreatures = false,
			staticAttackChance = 90,
			targetDistance = spec.ranged and 4 or 1,
			runHealth = 0,
		},
		attacks = { attack },
		defenses = defenses,
		loot = {},
	})
end
