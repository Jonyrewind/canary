local config = {
	boss = {
		name = "The Fear Feaster",
		position = Position(33711, 31469, 14),
	},
	requiredLevel = 250,
	playerPositions = {
		{ pos = Position(33734, 31471, 14), teleport = Position(33711, 31474, 14), effect = CONST_ME_TELEPORT },
		{ pos = Position(33735, 31471, 14), teleport = Position(33711, 31474, 14), effect = CONST_ME_TELEPORT },
		{ pos = Position(33736, 31471, 14), teleport = Position(33711, 31474, 14), effect = CONST_ME_TELEPORT },
		{ pos = Position(33737, 31471, 14), teleport = Position(33711, 31474, 14), effect = CONST_ME_TELEPORT },
		{ pos = Position(33738, 31471, 14), teleport = Position(33711, 31474, 14), effect = CONST_ME_TELEPORT },
	},
	specPos = {
		from = Position(33705, 31463, 14),
		to = Position(33719, 31477, 14),
	},
	exit = Position(33609, 31495, 10),
}

local quest = FeasterOfSouls
local name = config.boss.name
local function horrors(run)
	local boss = run:monster(run.boss)
	if not boss then
		return
	end
	local healers = {}
	for id, kind in pairs(run.monsters) do
		if kind == "Horror" and run:monster(id) then
			table.insert(healers, run:monster(id))
		end
	end
	for _, healer in ipairs(healers) do
		boss:addHealth(350)
		for _, other in ipairs(healers) do
			if other ~= healer then
				other:addHealth(500)
			end
		end
	end
	run:after(5000, horrors)
end

local function terror(run, symbolId, step)
	if run.symbol ~= symbolId or not run:monster(symbolId) then
		return
	end
	local damage = -250 * 2 ^ math.min(step, 6)
	run:eachPlayer(function(player)
		doTargetCombatHealth(0, player, COMBAT_DEATHDAMAGE, damage, damage, CONST_ME_MORTAREA)
	end)
	run:after(3000, terror, symbolId, step + 1)
end

local function sendToSymbol(run)
	if not run:monster(run.boss) then
		return
	end
	local symbol = run:spawn("Symbol of Fear", Position(33780, 31470, 14))
	if not symbol then
		run:abort()
		return
	end
	run.symbol = symbol:getId()
	symbol:registerEvent("FeasterSymbolDeath")
	run:eachPlayer(function(player)
		player:teleportTo(Position(33780, 31473, 14))
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Destroy the Symbol of Fear to escape!")
	end)
	run:after(3000, terror, run.symbol, 0)
end

local event = CreatureEvent("FeasterSymbolDeath")
function event.onDeath(creature)
	local run = quest.run(name, creature)
	if run and run.symbol == creature:getId() then
		run.symbol = nil
		run:eachPlayer(function(player)
			player:teleportTo(Position(33711, 31474, 14))
		end)
		run:after(30000, sendToSymbol)
	end
	return true
end
event:register()

quest.registerLever(config, Position(33733, 31471, 14), {
	extra = { from = Position(33777, 31468, 14), to = Position(33783, 31474, 14) },
	start = function(run)
		for _, kind in ipairs({ "Horror", "Horror", "Phobia", "Phobia", "Fear" }) do
			if not run:spawn(kind, config.boss.position) then
				return false
			end
		end
		run:after(5000, horrors)
		run:after(30000, sendToSymbol)
		return true
	end,
})
