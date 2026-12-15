local config = {
	boss = {
		name = "The Dread Maiden",
		position = Position(33712, 31503, 14),
	},
	requiredLevel = 250,
	playerPositions = {
		{ pos = Position(33739, 31506, 14), teleport = Position(33712, 31509, 14), effect = CONST_ME_TELEPORT },
		{ pos = Position(33740, 31506, 14), teleport = Position(33712, 31509, 14), effect = CONST_ME_TELEPORT },
		{ pos = Position(33741, 31506, 14), teleport = Position(33712, 31509, 14), effect = CONST_ME_TELEPORT },
		{ pos = Position(33742, 31506, 14), teleport = Position(33712, 31509, 14), effect = CONST_ME_TELEPORT },
		{ pos = Position(33743, 31506, 14), teleport = Position(33712, 31509, 14), effect = CONST_ME_TELEPORT },
	},
	specPos = {
		from = Position(33703, 31494, 14),
		to = Position(33721, 31512, 14),
	},
	exit = Position(33555, 31518, 10),
}

local quest = FeasterOfSouls
local name = config.boss.name
local colors = {
	[32414] = "Red Soul Stealer",
	[32415] = "Green Soul Stealer",
	[32416] = "Blue Soul Stealer",
}
local vortices = {
	Position(33710, 31498, 14),
	Position(33716, 31508, 14),
	Position(33718, 31501, 14),
	Position(33707, 31504, 14),
	Position(33715, 31499, 14),
	Position(33709, 31507, 14),
}

local function spawnSoul(run, id)
	local soul = run:spawn(colors[id], config.boss.position)
	if not soul then
		return false
	end
	run.souls[soul:getId()] = id
	return true
end

quest.onStep(vortices, function(creature, item, pos)
	if not creature:isMonster() then
		return true
	end
	local run = quest.run(name, creature)
	local color = run and run.souls[creature:getId()]
	local boss = run and run:monster(run.boss)
	if not color or not boss then
		return true
	end
	for id in pairs(colors) do
		if Tile(pos):getItemById(id) then
			if color == id then
				run.souls[creature:getId()] = nil
				run:remove(creature:getId())
				run.percent = math.min(100, run.percent + 10)
				pos:sendMagicEffect(CONST_ME_HOLYAREA)
				if run.percent < 100 and not spawnSoul(run, color) then
					run:abort()
				end
			elseif math.random(2) == 1 then
				boss:addHealth(5000)
			else
				run:eachPlayer(function(player)
					if player:getPosition():getDistance(pos) <= 3 then
						doTargetCombatHealth(0, player, COMBAT_DEATHDAMAGE, -650, -950, CONST_ME_MORTAREA)
					end
				end)
			end
			break
		end
	end
	return true
end)

local shield = CreatureEvent("FeasterMaidenShield")
function shield.onHealthChange(creature, attacker, primary, primaryType, secondary, secondaryType)
	local run = quest.run(name, creature)
	if run then
		if primaryType ~= COMBAT_HEALING then
			primary = math.ceil(primary * run.percent / 100)
		end
		if secondaryType ~= COMBAT_HEALING then
			secondary = math.ceil(secondary * run.percent / 100)
		end
	end
	return primary, primaryType, secondary, secondaryType
end
shield:register()

quest.registerLever(config, Position(33738, 31506, 14), {
	start = function(run, boss)
		boss:registerEvent("FeasterMaidenShield")
		run.souls, run.percent = {}, 10
		for id in pairs(colors) do
			if not spawnSoul(run, id) then
				return false
			end
		end
		return true
	end,
})
