local reflectedDamage = EventCallback("GraveDangerOriginlessCombat")

function reflectedDamage.creatureOnCombat(caster, target, damage)
	-- Reflected damage reaches combat with ORIGIN_NONE and skips onHealthChange.
	if damage.origin ~= ORIGIN_NONE or not target or not GraveDanger.isDamageImmune(target) then
		return
	end
	if damage.primary.type ~= COMBAT_HEALING and damage.primary.value < 0 then
		damage.primary.value = 0
	end
	if damage.secondary.type ~= COMBAT_HEALING and damage.secondary.value < 0 then
		damage.secondary.value = 0
	end
end

reflectedDamage:register()

local soulDeath = CreatureEvent("GraveDangerSoulPrepareDeath")
function soulDeath.onPrepareDeath(creature)
	return not GraveDanger.isDamageImmune(creature)
end
soulDeath:register()
