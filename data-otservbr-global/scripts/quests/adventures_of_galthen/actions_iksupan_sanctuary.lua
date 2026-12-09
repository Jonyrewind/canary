local quest = IksupanPartTwo

quest.registerAction(Position(34070, 31445, 11), 44700, function(player)
	if not quest.checkSanctuaryAccess(player) then
		return true
	end
	return quest.travel(player, Position(34071, 31440, 11))
end)

quest.registerAction(Position(34070, 31442, 11), 33017, function(player)
	return quest.travel(player, Position(34070, 31446, 11))
end)
