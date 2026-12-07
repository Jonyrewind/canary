local name = "lord azaram"
local center = Position(33424, 31472, 13)
local splinterId = 31160
local splinterSpawns = {
	Position(33422, 31470, 13),
	Position(33427, 31470, 13),
	Position(33422, 31476, 13),
	Position(33427, 31476, 13),
}

local function removeSplinters(run)
	for id in pairs(run.splinters) do
		run:remove(id)
	end
	for _, position in pairs(run.cleansedTiles) do
		local tile = Tile(position)
		for _, item in ipairs(tile and tile:getItems() or {}) do
			if item:getId() == splinterId and item:getCustomAttribute("grave-danger-run") == run.number then
				item:remove()
			end
		end
	end
	run.splinters = {}
	run.cleansedTiles = {}
end

local function beginSoulPhase(run)
	local boss = run:monster(run.boss)
	if not boss then
		return
	end
	run.bodyHealth, run.bodyMaxHealth = boss:getHealth(), boss:getMaxHealth()
	run.cleansed = 0
	run.phase = "soul"
	run:setDamageImmune(boss, true)
	boss:teleportTo(center)
	boss:setType("Azaram's Soul", true)
	boss:setHealth(math.max(1, boss:getHealth()))
	boss:getPosition():sendMagicEffect(CONST_ME_MORTAREA)
	for _, position in ipairs(splinterSpawns) do
		local splinter = run:spawn("Tainted Soul Splinter", position, true)
		if not splinter then
			run:abort()
			return
		end
		run.splinters[splinter:getId()] = true
		splinter:registerEvent("GraveDangerSplinterDeath")
	end
	run.zone:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Lure Azaram's Soul over three cleansed soul splinters to bring him back.")
end

local function restoreAzaram(run)
	local boss = run:monster(run.boss)
	if not boss or run.phase ~= "soul" then
		return
	end
	run.phase = "body"
	run:setDamageImmune(boss, false)
	removeSplinters(run)
	boss:setType("Lord Azaram", true)
	boss:setMaxHealth(run.bodyMaxHealth)
	boss:setHealth(run.bodyHealth)
	run:after(30000, beginSoulPhase)
end

function GraveDanger.startAzaram()
	local run = GraveDanger.startRoom(name, removeSplinters)
	run.splinters = {}
	run.cleansedTiles = {}
	local boss = run:spawn("Lord Azaram", Position(33424, 31473, 13))
	if not boss then
		run:finish()
		return false
	end
	run.boss = boss:getId()
	run.phase = "body"
	boss:registerEvent("BossLeverOnDeath")
	run:after(30000, beginSoulPhase)
	return true
end

local splinterDeath = CreatureEvent("GraveDangerSplinterDeath")
function splinterDeath.onDeath(creature)
	local run = GraveDanger.room(name, creature)
	if run and run.splinters[creature:getId()] then
		run.splinters[creature:getId()] = nil
		run:forget(creature:getId())
		local position = creature:getPosition()
		local item = Game.createItem(splinterId, 1, position)
		if not item then
			run:abort()
			return true
		end
		item:setCustomAttribute("grave-danger-run", run.number)
		table.insert(run.cleansedTiles, position)
	end
	return true
end
splinterDeath:register()

function GraveDanger.cleanseAzaram(creature, item)
	local run = GraveDanger.room(name, creature)
	if not run or run.phase ~= "soul" or creature:getId() ~= run.boss or item:getCustomAttribute("grave-danger-run") ~= run.number then
		return
	end
	if not item:remove() then
		return
	end
	run.cleansed = run.cleansed + 1
	creature:getPosition():sendMagicEffect(CONST_ME_HOLYAREA)
	if run.cleansed == 3 then
		restoreAzaram(run)
	else
		creature:addHealth(math.floor(creature:getMaxHealth() / 3))
	end
end

local soulHealth = CreatureEvent("soul_heal")
function soulHealth.onHealthChange(creature, attacker, primary, primaryType, secondary, secondaryType)
	local run = GraveDanger.room(name, creature)
	if not run then
		return primary, primaryType, secondary, secondaryType
	end
	if primaryType ~= COMBAT_HEALING then
		return 0, primaryType, 0, secondaryType
	end
	-- A fully healed soul still needs the splinters on later cycles.
	run.healingCycles = run.healingCycles or 0
	if run.healingCycles < 2 and attacker and attacker:isPlayer() and creature:getHealth() + primary >= creature:getMaxHealth() then
		run.healingCycles = run.healingCycles + 1
		run:after(1, restoreAzaram)
	end
	return primary, primaryType, secondary, secondaryType
end
soulHealth:register()

local azaramDeath = CreatureEvent("GraveDangerAzaramDeath")
function azaramDeath.onDeath(creature)
	local run = GraveDanger.room(name, creature)
	if run and run.boss == creature:getId() and run.phase == "body" then
		GraveDanger.awardBoss(run, creature, "LordAzaram", "Ghostlands")
		run:finish()
	end
	return true
end
azaramDeath:register()
