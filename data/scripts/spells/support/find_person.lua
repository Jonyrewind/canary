local spell = Spell("instant")

function spell.onCastSpell(creature, variant)
	local target = Player(variant:getString())
	if not target or target:getGroup():getAccess() and not creature:getGroup():getAccess() then
		creature:sendCancelMessage(RETURNVALUE_PLAYERWITHTHISNAMEISNOTONLINE)
		creature:getPosition():sendMagicEffect(CONST_ME_POFF)
		return false
	end

	local creaturePosition = creature:getPosition()
	local location = TrackingSpells.describe(creaturePosition, target:getPosition())
	creature:sendTextMessage(MESSAGE_LOOK, target:getName() .. " " .. location)
	creaturePosition:sendMagicEffect(CONST_ME_MAGIC_BLUE)
	return true
end

spell:name("Find Person")
spell:words("exiva")
spell:group("support")
spell:vocation("druid;true", "elder druid;true", "knight;true", "elite knight;true", "paladin;true", "royal paladin;true", "sorcerer;true", "master sorcerer;true", "monk;true", "exalted monk;true")
spell:castSound(SOUND_EFFECT_TYPE_SPELL_FIND_PERSON)
spell:id(20)
spell:cooldown(2 * 1000)
spell:groupCooldown(2 * 1000)
spell:level(8)
spell:mana(20)
spell:hasParams(true)
spell:hasPlayerNameParam(true)
spell:isAggressive(false)

spell:register()
