local spell = Spell("instant")
function spell.onCastSpell(creature, variant)
	local target = Player(variant:getNumber())
	local run = GraveDanger.room("lord azaram", creature) or GraveDanger.room("sir nictros", creature)
	if not run or not target or not run.zone:isInZone(target:getPosition()) then
		return false
	end
	if run.name == "sir nictros" and run.phase ~= "both" and (run.phase ~= "nictros" or run.nictros ~= creature:getId()) and (run.phase ~= "baeloc" or run.baeloc ~= creature:getId()) then
		return false
	end
	GraveDanger.lesserHex(target)
	target:getPosition():sendMagicEffect(CONST_ME_MORTAREA)
	return true
end
spell:name("grave danger lesser hex")
spell:words("grave danger lesser hex")
spell:needTarget(true)
spell:needLearn(true)
spell:isAggressive(true)
spell:register()

local healing = CreatureEvent("GraveDangerLesserHexHealing")
function healing.onHealthChange(player, attacker, primary, primaryType, secondary, secondaryType)
	if not player:getCondition(CONDITION_LESSERHEX) then
		player:unregisterEvent("GraveDangerLesserHexHealing")
		return primary, primaryType, secondary, secondaryType
	end
	if primaryType == COMBAT_HEALING then
		primary = math.floor(primary / 2)
	end
	if secondaryType == COMBAT_HEALING then
		secondary = math.floor(secondary / 2)
	end
	return primary, primaryType, secondary, secondaryType
end
healing:register()
