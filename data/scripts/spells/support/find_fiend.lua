local spell = Spell("instant")

function spell.onCastSpell(creature, variant)
	local targetId = ForgeMonster:pickClosestFiendish(creature)
	if not targetId then
		creature:sendCancelMessage("No creatures around")
		creature:getPosition():sendMagicEffect(CONST_ME_POFF)
		return false
	end
	local target = Creature(targetId)
	if not target then
		creature:sendCancelMessage("No creatures around")
		creature:getPosition():sendMagicEffect(CONST_ME_POFF)
		return false
	end

	local creaturePosition = creature:getPosition()
	local location = TrackingSpells.describe(creaturePosition, target:getPosition())

	local monsterType = target:getType()
	local stringLevel = "Unknown"
	if monsterType and creature:isMonsterBestiaryUnlocked(monsterType:raceId()) then
		local bestiaryKillsAmount = monsterType:BestiarytoKill()
		if bestiaryKillsAmount >= 5 and bestiaryKillsAmount <= 25 then
			stringLevel = "Harmless"
		elseif bestiaryKillsAmount <= 250 then
			stringLevel = "Trivial"
		elseif bestiaryKillsAmount <= 500 then
			stringLevel = "Easy"
		elseif bestiaryKillsAmount <= 1000 then
			stringLevel = "Medium"
		elseif bestiaryKillsAmount <= 2500 then
			stringLevel = "Hard"
		elseif bestiaryKillsAmount <= 5000 then
			stringLevel = "Challenging"
		end
	end

	local message = "The monster " .. location .. ' Be prepared to find a creature of difficulty level "' .. stringLevel .. '".'
	local timeLeft = math.floor((target:getTimeToChangeFiendish() - os.time()) / 60)
	if timeLeft < 15 then
		message = message .. " " .. ForgeMonster:getTimeLeftToChangeMonster(target)
	end

	creature:sendTextMessage(MESSAGE_LOOK, message)
	creaturePosition:sendMagicEffect(CONST_ME_MAGIC_BLUE)
	return true
end

spell:name("Find Fiend")
spell:words("exiva moe res")
spell:group("support")
spell:vocation("druid;true", "elder druid;true", "knight;true", "elite knight;true", "paladin;true", "royal paladin;true", "sorcerer;true", "master sorcerer;true", "monk;true", "exalted monk;true")
spell:id(248)
spell:cooldown(2 * 1000)
spell:groupCooldown(2 * 1000)
spell:level(25)
spell:mana(20)
spell:isAggressive(false)

spell:register()
