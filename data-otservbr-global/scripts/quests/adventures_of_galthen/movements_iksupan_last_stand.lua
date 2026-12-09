local upperFlame = Position(34036, 31728, 10)
local upperLanding = Position(34038, 31725, 10)
local lowerPassage = Position(34073, 31671, 9)
local lowerLanding = Position(34073, 31673, 9)

SimpleTeleport(upperFlame, lowerLanding, function(player, _, position)
	local tile = Tile(position)
	if not tile or not tile:getItemById(1959) then
		return false
	end
	if not player:kv():scoped("iksupan"):get("ahau-defeated") and (player:getBosstiaryKills("Ahau") or 0) <= 0 then
		player:sendCancelMessage("Defeat Ahau to open the passage to the undercity.")
		return false
	end
	return true
end)

SimpleTeleport(lowerPassage, upperLanding, function(_, _, position)
	local tile = Tile(position)
	return tile and tile:getItemById(44530) ~= nil
end)
