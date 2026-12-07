local soulCleanse = MoveEvent()
function soulCleanse.onStepIn(creature, item)
	if creature:isMonster() then
		GraveDanger.cleanseAzaram(creature, item)
	end
	return true
end
soulCleanse:id(31160)
soulCleanse:register()
