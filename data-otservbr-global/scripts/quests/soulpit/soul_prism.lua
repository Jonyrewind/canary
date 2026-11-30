local soulPrism = Action()
function soulPrism.onUse(player, item, fromPosition, target)
	if not target or not target:isItem() then
		return false
	end
	local monsterType = SoulPit.getMonsterForCore(target:getId())
	if not monsterType then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Use a Soul Prism on a creature's Soul Core.")
		return true
	end

	if math.random(100) <= SoulPit.SoulCoresConfiguration.chanceToGetOminousSoulCore then
		return SoulPit.exchangeCores(player, item, target, SoulPit.ominousCoreId, true)
	end
	return SoulPit.exchangeCores(player, item, target, SoulPit.randomCore(math.min(monsterType:BestiaryStars() + 1, 5)))
end
soulPrism:id(SoulPit.soulPrismId)
soulPrism:register()
