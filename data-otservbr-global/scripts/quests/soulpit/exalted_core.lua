local exaltedCore = Action()
function exaltedCore.onUse(player, item, fromPosition, target)
	if not target or not target:isItem() then
		return false
	end
	local monsterType = SoulPit.getMonsterForCore(target:getId())
	if not monsterType then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Use an Exalted Core on a creature's Soul Core.")
		return true
	end

	return SoulPit.exchangeCores(player, item, target, SoulPit.randomCore(math.max(monsterType:BestiaryStars() - 1, 0)))
end
exaltedCore:id(37110)
exaltedCore:register()
