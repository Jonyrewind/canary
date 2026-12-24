local dangerousDepthWooden = Action()

function dangerousDepthWooden.onUse(creature, item)
	if not creature or not creature:isPlayer() then
		return true
	end
	local r = math.random(1, 100)
	local stgValueP = creature:getStorageValue(Storage.Quest.U11_50.DangerousDepths.Dwarves.Prisoners)

	if creature:getStorageValue(Storage.Quest.U11_50.DangerousDepths.Dwarves.Home) == 1 and stgValueP < 3 then
		if r <= 25 then
			local prisoner = Game.createMonster("Captured Dwarf", item:getPosition())
			if not prisoner then
				creature:sendCancelMessage(RETURNVALUE_NOTENOUGHROOM)
				return true
			end
			prisoner:setFollowCreature(creature)
			creature:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have five minutes to escort your prisoner to the dwarf outpost!")
			item:getPosition():sendMagicEffect(CONST_ME_POFF)
			item:remove()
			addEvent(function(pid)
				local prisoner = Monster(pid)
				if prisoner then
					prisoner:getPosition():sendMagicEffect(CONST_ME_POFF)
					prisoner:remove()
				end
			end, 5 * 60 * 1000, prisoner:getId())
		else
			creature:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You find nothing of interest beneath the rubble.")
			item:getPosition():sendMagicEffect(CONST_ME_POFF)
			item:remove()
		end
	end
	return true
end

dangerousDepthWooden:aid(57233)
dangerousDepthWooden:register()
