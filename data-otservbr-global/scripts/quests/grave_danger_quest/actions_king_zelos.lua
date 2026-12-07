local config = {
	boss = {
		name = "King Zelos",
		createFunction = function()
			return GraveDanger.startZelos()
		end,
	},
	requiredLevel = 250,
	timeToDefeat = 24 * 60,
	timeToFightAgain = 20 * 60 * 60,
	onUseExtra = function(player)
		local storage = Storage.Quest.U12_20.GraveDanger.Bosses.KingZelos.Room
		if player:getStorageValue(storage) < 1 and player:getAccountType() < ACCOUNT_TYPE_GAMEMASTER then
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Report to Jack Springer before challenging King Zelos.")
			return false
		end
		return true
	end,
	onTimeout = function()
		GraveDanger.endRoom("king zelos")
	end,
	playerPositions = {
		{ pos = Position(33485, 31546, 13), teleport = Position(33436, 31572, 13), effect = CONST_ME_TELEPORT },
		{ pos = Position(33485, 31547, 13), teleport = Position(33436, 31572, 13), effect = CONST_ME_TELEPORT },
		{ pos = Position(33485, 31548, 13), teleport = Position(33436, 31572, 13), effect = CONST_ME_TELEPORT },
		{ pos = Position(33485, 31545, 13), teleport = Position(33436, 31572, 13), effect = CONST_ME_TELEPORT },
		{ pos = Position(33485, 31544, 13), teleport = Position(33436, 31572, 13), effect = CONST_ME_TELEPORT },
		{ pos = Position(33486, 31546, 13), teleport = Position(33436, 31572, 13), effect = CONST_ME_TELEPORT },
		{ pos = Position(33486, 31547, 13), teleport = Position(33436, 31572, 13), effect = CONST_ME_TELEPORT },
		{ pos = Position(33486, 31548, 13), teleport = Position(33436, 31572, 13), effect = CONST_ME_TELEPORT },
		{ pos = Position(33486, 31545, 13), teleport = Position(33436, 31572, 13), effect = CONST_ME_TELEPORT },
		{ pos = Position(33486, 31544, 13), teleport = Position(33436, 31572, 13), effect = CONST_ME_TELEPORT },
	},
	specPos = {
		from = Position(33414, 31520, 13),
		to = Position(33474, 31575, 13),
	},
	exit = Position(32172, 31918, 8),
}

local lever = BossLever(config)
lever:position(Position(33484, 31546, 13))
lever:register()

GraveDanger.watchRoom(lever, function(creature)
	GraveDanger.removeZelosHex(creature)
end)
