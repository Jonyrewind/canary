if not Zone.setSpawnReplacements then
	logger.error("Seacrest Grounds spawn rotation requires a Canary build with Zone:setSpawnReplacements.")
	return
end

local quest = SeacrestGrounds
local killsPerPhase = quest.killsPerPhase
local progress = quest.world
local fromPosition = quest.fromPosition
local toPosition = quest.toPosition
local zone = Zone("worldchange.seacrest-grounds")
local centerX = math.floor((fromPosition.x + toPosition.x) / 2)
local centerY = math.floor((fromPosition.y + toPosition.y) / 2)

local serpent = "Seacrest Serpent"
local renegades = {
	"Renegade Quara Constrictor",
	"Renegade Quara Hydromancer",
	"Renegade Quara Mantassin",
	"Renegade Quara Pincher",
	"Renegade Quara Predator",
}
local replacements = {
	[serpent] = renegades,
	["Sea Serpent"] = renegades,
	["Young Sea Serpent"] = renegades,
	["Quara Constrictor"] = { "Renegade Quara Constrictor" },
	["Quara Hydromancer"] = { "Renegade Quara Hydromancer" },
	["Quara Mantassin"] = { "Renegade Quara Mantassin" },
	["Quara Pincher"] = { "Renegade Quara Pincher" },
	["Quara Predator"] = { "Renegade Quara Predator" },
}

local appliedPhase
local initialized = false
local function getProgress()
	local state = progress:get("state")
	if not state then
		state = { renegades = false, kills = 0 }
		progress:set("state", state)
	end
	return state
end

local function isAreaSpawn(monster)
	return not monster:getMaster() and not monster:soulPit() and monster:getSpawnPosition():isInRange(fromPosition, toPosition)
end

local function canCount(name)
	return name == serpent or table.contains(renegades, name)
end

local deathEventName = "SeacrestSpawnRotationDeath"
local death = CreatureEvent(deathEventName)

local function isPlayerKill(creature)
	if not creature then
		return false
	end
	local owner = creature:getMaster()
	return creature:isPlayer() or (owner and owner:isPlayer())
end

function death.onDeath(creature, corpse, killer, mostDamageKiller)
	local monster = creature:getMonster()
	if not monster or not isAreaSpawn(monster) or not (isPlayerKill(killer) or isPlayerKill(mostDamageKiller)) then
		return true
	end
	local state = getProgress()
	if state.kills >= killsPerPhase then
		return true
	end
	local name = monster:getType():getTypeName()
	if (state.renegades and table.contains(renegades, name)) or (not state.renegades and name == serpent) then
		state.kills = state.kills + 1
		progress:set("state", state)
		if not state.renegades and state.kills == math.floor(killsPerPhase / 2) then
			Game.broadcastMessage("The water off Oramond has grown warm. Something is stirring on the seabed.", MESSAGE_EVENT_ADVANCE)
		end
	end
	return true
end

death:register()

local encounters = ZoneEvent(zone)
function encounters.onSpawn(monster)
	-- The native spawn position is assigned after the zone entry callback.
	if canCount(monster:getType():getTypeName()) then
		monster:registerEvent(deathEventName)
	end
end

encounters:register()

local function synchronize()
	if not initialized then
		zone:addArea(fromPosition, toPosition)
		initialized = true
	end
	local state = getProgress()
	local switching = state.kills >= killsPerPhase
	local nextPhase = state.renegades
	if switching then
		nextPhase = not state.renegades
	end
	if appliedPhase == nextPhase and not switching then
		return true
	end
	if nextPhase then
		for _, name in ipairs(renegades) do
			if not MonsterType(name) then
				logger.error("Seacrest Grounds replacement monster {} is unavailable.", name)
				return true
			end
		end
	end
	if switching and not progress:setPersistent("state", { renegades = nextPhase, kills = 0 }) then
		logger.error("Failed to save the Seacrest Grounds spawn rotation.")
		nextPhase, switching = state.renegades, false
		if appliedPhase == nextPhase then
			return true
		end
	end
	if not zone:setSpawnReplacements(nextPhase and replacements or {}) then
		logger.error("Failed to apply the Seacrest Grounds spawn rotation.")
		return true
	end
	appliedPhase = nextPhase
	quest.updateAltars(nextPhase)

	-- Retire only affected living spawns, outside the death callback. Their usual timers repopulate the slots.
	for z = fromPosition.z, toPosition.z do
		local spectators = Game.getSpectators(Position(centerX, centerY, z), false, false, centerX - fromPosition.x, toPosition.x - centerX, centerY - fromPosition.y, toPosition.y - centerY)
		for _, creature in ipairs(spectators) do
			local monster = creature:getMonster()
			if monster and monster:getHealth() > 0 and isAreaSpawn(monster) then
				local name = monster:getType():getTypeName()
				if (nextPhase and replacements[name]) or (not nextPhase and table.contains(renegades, name)) then
					monster:remove()
				elseif canCount(name) then
					monster:registerEvent(deathEventName)
				end
			end
		end
	end
	if switching then
		Game.broadcastMessage(nextPhase and "Renegade Quaras have taken over the Seacrest Grounds." or "The serpents have returned to the Seacrest Grounds.", MESSAGE_EVENT_ADVANCE)
	end
	return true
end

local startup = GlobalEvent("SeacrestSpawnRotationStartup")
startup.onCustomMapStartup = synchronize
startup:register()

local update = GlobalEvent("SeacrestSpawnRotation")
update.onThink = synchronize
update:interval(1000)
update:register()
