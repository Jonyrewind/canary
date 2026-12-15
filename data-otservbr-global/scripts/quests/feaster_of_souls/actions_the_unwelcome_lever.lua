local config = {
	boss = {
		name = "The Unwelcome",
		position = Position(33708, 31539, 14),
	},
	requiredLevel = 250,
	playerPositions = {
		{ pos = Position(33736, 31537, 14), teleport = Position(33707, 31545, 14), effect = CONST_ME_TELEPORT },
		{ pos = Position(33737, 31537, 14), teleport = Position(33707, 31545, 14), effect = CONST_ME_TELEPORT },
		{ pos = Position(33738, 31537, 14), teleport = Position(33707, 31545, 14), effect = CONST_ME_TELEPORT },
		{ pos = Position(33739, 31537, 14), teleport = Position(33707, 31545, 14), effect = CONST_ME_TELEPORT },
		{ pos = Position(33740, 31537, 14), teleport = Position(33707, 31545, 14), effect = CONST_ME_TELEPORT },
	},
	specPos = {
		from = Position(33699, 31529, 14),
		to = Position(33719, 31547, 14),
	},
	exit = Position(33609, 31522, 10),
}

local function cycle(run)
	local boss = run:monster(run.boss)
	if not boss then
		return
	end
	local brother = run:monster(run.proxy)
	if brother and os.time() >= run.hideAt then
		run:remove(run.proxy)
		run.proxy = nil
		run:after(5000, cycle)
		return
	end
	if not brother then
		brother = run:spawn("Brother Worm", Position(33705, 31539, 14))
		if not brother then
			run:after(2000, cycle)
			return
		end
		run.proxy = brother:getId()
		run.hideAt = os.time() + 20
	end
	brother:setHealth(boss:getHealth())
	run:after(1000, cycle)
end

FeasterOfSouls.registerLever(config, Position(33735, 31537, 14), {
	start = function(run)
		run:after(20000, cycle)
		return true
	end,
})
