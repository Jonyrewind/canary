local owners = { ["Brother Worm"] = "The Unwelcome", ["A Weak Spot"] = "The Pale Worm" }
local function proxyRun(creature)
	local name = owners[creature:getName()]
	local run = name and FeasterOfSouls.run(name, creature)
	if run and run.proxy == creature:getId() then
		return run
	end
end

-- Relay damage to the real boss so the attacker receives loot credit.
local event = CreatureEvent("FeasterProxy")
function event.onHealthChange(creature, attacker, primary, primaryType, secondary, secondaryType)
	local run = proxyRun(creature)
	if run then
		local boss = run:monster(run.boss)
		local damage = (primaryType ~= COMBAT_HEALING and math.max(0, -primary) or 0) + (secondaryType ~= COMBAT_HEALING and math.max(0, -secondary) or 0)
		if boss and damage > 0 then
			doTargetCombatHealth(attacker or 0, boss, COMBAT_NEUTRALDAMAGE, -damage, -damage, CONST_ME_MORTAREA)
		end
		return 0, primaryType, 0, secondaryType
	end
	return primary, primaryType, secondary, secondaryType
end
event:register()

-- Reflections skip onHealthChange. They must not kill the proxy independently.
local guard = EventCallback("FeasterProxyReflections")
function guard.creatureOnCombat(caster, target, damage)
	if damage.origin ~= ORIGIN_NONE or not target or not target:isMonster() or not proxyRun(target) then
		return
	end
	if damage.primary.type ~= COMBAT_HEALING and damage.primary.value < 0 then
		damage.primary.value = 0
	end
	if damage.secondary.type ~= COMBAT_HEALING and damage.secondary.value < 0 then
		damage.secondary.value = 0
	end
end
guard:register()
