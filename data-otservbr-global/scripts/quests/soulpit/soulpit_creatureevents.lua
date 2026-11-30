local enrage = CreatureEvent("enrageSoulPit")
function enrage.onHealthChange(creature, attacker, primaryDamage, primaryType, secondaryDamage, secondaryType)
	if not creature or not creature:isMonster() or creature:getMaster() then
		return primaryDamage, primaryType, secondaryDamage, secondaryType
	end

	local healthPercentage = creature:getHealth() / creature:getMaxHealth()

	for bounds, reduction in pairs(SoulPit.bossAbilities.enrageSoulPit.bounds) do
		if healthPercentage > bounds[2] and healthPercentage <= bounds[1] then
			if primaryType ~= COMBAT_HEALING then
				primaryDamage = primaryDamage * reduction
			end
			if secondaryType ~= COMBAT_HEALING then
				secondaryDamage = secondaryDamage * reduction
			end
			break
		end
	end

	return primaryDamage, primaryType, secondaryDamage, secondaryType
end
enrage:register()
