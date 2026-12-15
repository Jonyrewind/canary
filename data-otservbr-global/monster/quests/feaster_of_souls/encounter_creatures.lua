-- Only spawned by the quest. No ambient spawns, loot or bestiary progress.
local creatures = {
	{ name = "Red Soul Stealer", color = 94, invulnerable = true },
	{ name = "Green Soul Stealer", color = 82, invulnerable = true },
	{ name = "Blue Soul Stealer", color = 88, invulnerable = true },
	{ name = "Horror", look = 273, health = 12000, range = 4, damage = 600 },
	{ name = "Phobia", look = 219, health = 4500, damage = 460 },
	{ name = "Fear", look = 246, health = 18000, damage = 800 },
	{ name = "Symbol of Fear", item = 7059, health = 18000, stationary = true },
	{ name = "Empty", look = 48, invulnerable = true },
	{ name = "Innocent Soul", look = 48, passive = true, invulnerable = true },
	{ name = "Bad Thought", look = 232, health = 5000, range = 4, damage = 500, energy = true },
	{ name = "Thaian's Ghost", look = 48, health = 12000, damage = 450 },
}
for _, entry in ipairs(creatures) do
	local monster = Game.createMonsterType(entry.name)
	local color = entry.color or 0
	local attacks = {}
	if entry.damage then
		attacks[1] = {
			name = "combat",
			interval = 2000,
			chance = 75,
			target = true,
			type = entry.energy and COMBAT_ENERGYDAMAGE or COMBAT_DEATHDAMAGE,
			effect = entry.energy and CONST_ME_ENERGYHIT or CONST_ME_MORTAREA,
			minDamage = -200,
			maxDamage = -entry.damage,
			range = entry.range or 1,
		}
	end
	monster:register({
		description = entry.name,
		outfit = entry.item and { lookTypeEx = entry.item } or { lookType = entry.look or 1268, lookHead = color, lookBody = color, lookLegs = color, lookFeet = color },
		health = entry.health or 10000,
		maxHealth = entry.health or 10000,
		speed = entry.stationary and 0 or 190,
		race = "undead",
		experience = 0,
		corpse = 0,
		flags = {
			attackable = not entry.invulnerable,
			hostile = not entry.passive,
			pushable = false,
			summonable = false,
			convinceable = false,
			illusionable = false,
			targetDistance = entry.range or 1,
			staticAttackChance = 95,
			canWalkOnFire = true,
			canWalkOnEnergy = true,
			canWalkOnPoison = true,
		},
		attacks = attacks,
		loot = {},
	})
end
