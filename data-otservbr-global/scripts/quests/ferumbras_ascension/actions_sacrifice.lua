local ferumbrasAscendantSacrifice = Action()
function ferumbrasAscendantSacrifice.onUse(player, item, fromPosition, target, toPosition)
	return FerumbrasAscension.sacrifice(player, item, toPosition)
end

ferumbrasAscendantSacrifice:id(9685, 22158, 22170)
ferumbrasAscendantSacrifice:register()
