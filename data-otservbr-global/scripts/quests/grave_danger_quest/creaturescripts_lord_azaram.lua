local name = "lord azaram"
local center = Position(33424, 31472, 13)
local splinterId = 31160
local soulPhases = {
	{ body = 80, soul = 20 },
	{ body = 50, soul = 50 },
	{ body = 20, soul = 100 },
}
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

local function beginSoulPhase(run, boss, bodyHealth, soulPercent)
	run.bodyHealth, run.bodyMaxHealth = bodyHealth, boss:getMaxHealth()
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
	run.zone:sendTextMessage(MESSAGE_EVENT_ADVANCE, string.format("Heal Azaram's Soul to %d%% to bring him back. Cleansed soul splinters can help heal him.", soulPercent))
end

local function restoreAzaram(run, boss)
	run.soulPhase = run.soulPhase + 1
	run.phase = "body"
	removeSplinters(run)
	boss:setType("Lord Azaram", true)
	boss:setMaxHealth(run.bodyMaxHealth)
	boss:setHealth(run.bodyHealth)
	run:setDamageImmune(boss, false)
end

local function azaramRun(creature)
	local run = GraveDanger.room(name, creature)
	if run and run.boss == creature:getId() then
		return run
	end
end

local function queueHealthCheck(run)
	if run.healthCheckPending or not soulPhases[run.soulPhase] then
		return
	end
	run.healthCheckPending = true
	-- Read the applied health after combat, including any damage or healing modifiers.
	run:after(1, function(active)
		active.healthCheckPending = nil
		local boss = active:monster(active.boss)
		if not boss then
			return
		end
		local phase = soulPhases[active.soulPhase]
		if active.phase == "soul" then
			local target = math.ceil(boss:getMaxHealth() * phase.soul / 100)
			if boss:getHealth() >= target then
				restoreAzaram(active, boss)
			end
		else
			local target = math.max(1, math.floor(boss:getMaxHealth() * phase.body / 100))
			if active.lethalHit or boss:getHealth() <= target then
				active.lethalHit = nil
				beginSoulPhase(active, boss, target, phase.soul)
			end
		end
	end)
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
	run.soulPhase = 1
	boss:registerEvent("BossLeverOnDeath")
	boss:registerEvent("GraveDangerAzaramHealth")
	boss:registerEvent("GraveDangerAzaramPrepareDeath")
	return true
end

local bodyHealth = CreatureEvent("GraveDangerAzaramHealth")
function bodyHealth.onHealthChange(creature, attacker, primary, primaryType, secondary, secondaryType)
	local run = azaramRun(creature)
	if run and run.phase == "body" and GraveDanger.hitDamage(primary, primaryType, secondary, secondaryType) > 0 then
		queueHealthCheck(run)
	end
	return primary, primaryType, secondary, secondaryType
end
bodyHealth:register()

local bodyDeath = CreatureEvent("GraveDangerAzaramPrepareDeath")
function bodyDeath.onPrepareDeath(creature)
	local run = azaramRun(creature)
	if not run or not soulPhases[run.soulPhase] then
		return true
	end
	if run.phase == "body" then
		run.lethalHit = true
		queueHealthCheck(run)
	end
	return false
end
bodyDeath:register()

local originlessHealth = EventCallback("GraveDangerAzaramOriginlessHealth")
function originlessHealth.creatureOnCombat(caster, target, damage)
	if damage.origin ~= ORIGIN_NONE or not target then
		return
	end
	local run = azaramRun(target)
	if not run then
		return
	end
	if run.phase == "body" and GraveDanger.hitDamage(damage.primary.value, damage.primary.type, damage.secondary.value, damage.secondary.type) > 0 then
		queueHealthCheck(run)
	elseif run.phase == "soul" and damage.primary.type == COMBAT_HEALING and damage.primary.value > 0 then
		queueHealthCheck(run)
	end
end
originlessHealth:register()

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
	local run = azaramRun(creature)
	if not run or run.phase ~= "soul" or item:getCustomAttribute("grave-danger-run") ~= run.number then
		return
	end
	if not item:remove() then
		return
	end
	creature:getPosition():sendMagicEffect(CONST_ME_HOLYAREA)
	creature:addHealth(math.ceil(creature:getMaxHealth() / 3))
	queueHealthCheck(run)
end

local soulHealth = CreatureEvent("soul_heal")
function soulHealth.onHealthChange(creature, attacker, primary, primaryType, secondary, secondaryType)
	local run = azaramRun(creature)
	if not run or run.phase ~= "soul" then
		return primary, primaryType, secondary, secondaryType
	end
	if primaryType ~= COMBAT_HEALING then
		return 0, primaryType, 0, secondaryType
	end
	if primary > 0 then
		queueHealthCheck(run)
	end
	return primary, primaryType, secondary, secondaryType
end
soulHealth:register()

local azaramDeath = CreatureEvent("GraveDangerAzaramDeath")
function azaramDeath.onDeath(creature)
	local run = azaramRun(creature)
	if run and run.phase == "body" and not soulPhases[run.soulPhase] then
		GraveDanger.awardBoss(run, creature, "LordAzaram", "Ghostlands")
		run:finish()
	end
	return true
end
azaramDeath:register()
