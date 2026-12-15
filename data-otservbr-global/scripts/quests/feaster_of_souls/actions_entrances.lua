local positions = {
	{ stage = 17, position = { x = 32962, y = 31497, z = 7 }, destination = { x = 33647, y = 31438, z = 10 } }, -- entrance vengoth
	{ stage = 17, position = { x = 32963, y = 31497, z = 7 }, destination = { x = 33647, y = 31438, z = 10 } },
	{ stage = 8, position = { x = 32883, y = 32518, z = 7 }, destination = { x = 33613, y = 31415, z = 8 } }, -- entrance port hope
	{ stage = 8, position = { x = 32884, y = 32518, z = 7 }, destination = { x = 33613, y = 31415, z = 8 } },
	{ stage = 2, position = { x = 32625, y = 32076, z = 7 }, destination = { x = 31914, y = 32354, z = 8 } }, -- entrance jakundaf
	{ stage = 2, position = { x = 32626, y = 32076, z = 7 }, destination = { x = 31914, y = 32354, z = 8 } },
	{ stage = 17, position = { x = 33863, y = 31854, z = 9 }, destination = { x = 33602, y = 31443, z = 10 } }, -- edron to vengoth
	{ stage = 17, position = { x = 33601, y = 31441, z = 10 }, destination = { x = 33861, y = 31855, z = 9 } }, --  vengoth to edron
	{ stage = 9, position = { x = 31904, y = 32346, z = 9 }, destination = { x = 33573, y = 31461, z = 8 } }, --  jakundaf to banuta
	{ stage = 9, position = { x = 33572, y = 31459, z = 8 }, destination = { x = 31904, y = 32348, z = 9 } }, --  banuta to jakundaf
	{ stage = 13, position = { x = 33581, y = 31465, z = 9 }, destination = { x = 33887, y = 31786, z = 8 } }, --  banuta to edron
	{ stage = 13, position = { x = 33886, y = 31784, z = 8 }, destination = { x = 33581, y = 31466, z = 9 } }, --  edron to banuta
}

local feasterEntrances = MoveEvent()
function feasterEntrances.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return true
	end
	for _, route in ipairs(positions) do
		if Position(route.position) == position then
			if not FeasterOfSouls.access(player, route.stage) then
				player:teleportTo(fromPosition, true)
				return false
			end
			if route.stage == 8 and FeasterOfSouls.stage(player) < 10 then
				local armor = player:getSlotItem(CONST_SLOT_ARMOR)
				if not armor or armor:getId() ~= 32585 or not FeasterOfSouls.knellComplete(player, 8) then
					player:sendCancelMessage("Ring the second set of bells and wear your burial shroud.")
					player:teleportTo(fromPosition, true)
					return false
				end
				FeasterOfSouls.advance(player, 9)
			end
			player:teleportTo(Position(route.destination))
			player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
			break
		end
	end
	return true
end

for index, value in pairs(positions) do
	feasterEntrances:position(value.position)
end

feasterEntrances:type("stepin")
feasterEntrances:register()
