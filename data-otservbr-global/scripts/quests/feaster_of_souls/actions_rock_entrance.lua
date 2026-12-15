local rocks = {
	{ clickPos = { x = 33221, y = 31703, z = 7 }, destination = Position(33876, 31884, 8) }, -- Edron
	{ clickPos = { x = 33876, y = 31883, z = 8 }, destination = Position(33220, 31704, 7) }, -- Barren Drift
}

local feasterrocks = Action()
function feasterrocks.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	for i = 1, #rocks do
		if item:getPosition() == Position(rocks[i].clickPos) then
			local tile = Tile(rocks[i].clickPos)
			if not tile or not tile:getItemById(i == 1 and 32571 or 28907) or (i == 1 and not FeasterOfSouls.access(player, 13)) then
				return true
			end
			player:teleportTo(rocks[i].destination)
			player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
			return true
		end
	end
end

for j = 1, #rocks do
	feasterrocks:position(rocks[j].clickPos)
end
feasterrocks:register()

-- The custom teleports room has two more routes to Barren Drift.
FeasterOfSouls.onStep({ Position(1111, 980, 7), Position(1112, 980, 7) }, function(creature)
	if creature:isPlayer() and not FeasterOfSouls.access(creature, 13) then
		creature:teleportTo(Position(1118, 978, 7), true)
	end
	return true
end)
