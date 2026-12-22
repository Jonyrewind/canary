local script = "data-otservbr-global/scripts/world_changes/seacrest_grounds.lua"
local state, persisted
local failSave = false
local events, death, zoneEvent = {}, nil, nil
local zone = { monsters = {}, replacements = {} }
function zone:addArea(fromPosition, toPosition)
	self.fromPosition, self.toPosition = fromPosition, toPosition
end
function zone:setSpawnReplacements(replacements)
	self.replacements = replacements
	return true
end
Zone = setmetatable(zone, {
	__call = function()
		return zone
	end,
})

function Position(x, y, z)
	return {
		x = x,
		y = y,
		z = z,
		isInRange = function(_, first, last)
			return x >= first.x and x <= last.x and y >= first.y and y <= last.y and z >= first.z and z <= last.z
		end,
	}
end

function table.contains(values, value)
	for _, entry in ipairs(values) do
		if entry == value then
			return true
		end
	end
	return false
end

local function copy(value)
	return value and { renegades = value.renegades, kills = value.kills }
end

local scope = {}
function scope:scoped(name)
	assert(name == "seacrest-grounds")
	return self
end
function scope:get(key)
	assert(key == "state")
	return copy(state)
end
function scope:set(key, value)
	assert(key == "state")
	state = copy(value)
end
function scope:setPersistent(key, value)
	if failSave then
		return false
	end
	self:set(key, value)
	persisted = copy(value)
	return true
end
KV = {
	scoped = function(name)
		assert(name == "worldchanges")
		return scope
	end,
}

function CreatureEvent(name)
	return {
		register = function(self)
			assert(not death)
			self.name = name
			death = self
		end,
	}
end
function ZoneEvent(candidate)
	assert(candidate == zone)
	return {
		register = function(self)
			zoneEvent = self
		end,
	}
end
function GlobalEvent(name)
	return {
		interval = function(_, ms)
			assert(ms == 1000)
		end,
		register = function(self)
			events[name] = self
		end,
	}
end

local broadcasts, errors = 0, 0
Game = {
	getSpectators = function(position)
		return position.z == 14 and zone.monsters or {}
	end,
	broadcastMessage = function()
		broadcasts = broadcasts + 1
	end,
}
logger = {
	error = function()
		errors = errors + 1
	end,
}
function MonsterType(name)
	assert(name:match("^Renegade Quara "))
	return {}
end

local player = {
	isPlayer = function()
		return true
	end,
	getMaster = function() end,
}
local familiar = {
	isPlayer = function()
		return false
	end,
	getMaster = function()
		return player
	end,
}
local function monster(name, spawnPosition, master, health)
	local instance = { registered = {}, removed = false }
	function instance:getMonster()
		return self
	end
	function instance:getMaster()
		return master
	end
	function instance:soulPit()
		return false
	end
	function instance:getHealth()
		return health or 100
	end
	function instance:getSpawnPosition()
		return spawnPosition
	end
	function instance:getType()
		return {
			getTypeName = function()
				return name
			end,
		}
	end
	function instance:registerEvent(eventName)
		self.registered[eventName] = true
	end
	function instance:remove()
		self.removed = true
	end
	return instance
end

local inside = Position(33542, 31632, 14)
local outside = Position(32000, 32000, 14)
local serpent = monster("Seacrest Serpent", inside)
local deadSerpent = monster("Seacrest Serpent", inside, nil, 0)
local outsideSerpent = monster("Seacrest Serpent", outside)
local summoned = monster("Seacrest Serpent", inside, player)
local calamary = monster("Abyssal Calamary", inside)
local quara = monster("Renegade Quara Mantassin", inside)

local altars = { [33538] = 21787, [33542] = 21796, [33546] = 100 }
function Tile(pos)
	assert(pos.y == 31636 and pos.z == 15)
	return {
		getItemById = function(_, id)
			if altars[pos.x] == id then
				return {
					transform = function(_, nextId)
						altars[pos.x] = nextId
					end,
				}
			end
		end,
	}
end
dofile("data-otservbr-global/lib/core/storages.lua")
dofile("data-otservbr-global/lib/quests/seacrest_grounds.lua")
dofile(script)
local startup = events.SeacrestSpawnRotationStartup.onCustomMapStartup
local think = events.SeacrestSpawnRotation.onThink
assert(startup() and not state.renegades and next(zone.replacements) == nil)
assert(altars[33538] == 21796 and altars[33542] == 21796 and altars[33546] == 100)
zoneEvent.onSpawn(serpent)
assert(serpent.registered[death.name])
zoneEvent.onSpawn(calamary)
assert(next(calamary.registered) == nil)

scope:set("state", { renegades = false, kills = 1998 })
assert(death.onDeath(outsideSerpent, nil, player))
assert(death.onDeath(summoned, nil, player))
assert(death.onDeath(serpent, nil, nil, nil) and state.kills == 1998)
assert(death.onDeath(serpent, nil, player) and state.kills == 1999)
assert(think() and not state.renegades)
assert(death.onDeath(deadSerpent, nil, familiar) and state.kills == 2000)
assert(death.onDeath(deadSerpent, nil, player) and state.kills == 2000)
zone.monsters = { serpent, deadSerpent, outsideSerpent, summoned, calamary }
failSave = true
assert(think() and not state.renegades and not serpent.removed and errors == 1)
failSave = false
assert(think() and state.renegades and state.kills == 0)
assert(persisted.renegades and broadcasts == 1 and #zone.replacements["Seacrest Serpent"] == 5)
assert(altars[33538] == 21787 and altars[33542] == 21787 and altars[33546] == 100)
assert(serpent.removed and not deadSerpent.removed and not outsideSerpent.removed and not summoned.removed and not calamary.removed)
assert(think() and broadcasts == 1)

-- Recreate script-local state using persisted progress, as on restart.
state = copy(persisted)
death = nil
zone.monsters = {}
zone.replacements = {}
dofile(script)
assert(events.SeacrestSpawnRotationStartup.onCustomMapStartup())
assert(state.renegades and broadcasts == 1 and #zone.replacements["Sea Serpent"] == 5)
zoneEvent.onSpawn(quara)
assert(quara.registered[death.name])
scope:set("state", { renegades = true, kills = 1999 })
assert(death.onDeath(deadSerpent, nil, player) and state.kills == 1999)
assert(death.onDeath(quara, nil, nil, player) and state.kills == 2000)
zone.monsters = { quara, calamary }
assert(events.SeacrestSpawnRotation.onThink())
assert(not persisted.renegades and persisted.kills == 0 and broadcasts == 2)
assert(next(zone.replacements) == nil and quara.removed and not calamary.removed)
assert(altars[33538] == 21796 and altars[33542] == 21796 and altars[33546] == 100)
scope:set("state", { renegades = false, kills = 999 })
assert(death.onDeath(deadSerpent, nil, player) and state.kills == 1000 and broadcasts == 3)
assert(death.onDeath(deadSerpent, nil, player) and state.kills == 1001 and broadcasts == 3)
print("Seacrest spawn rotation thresholds, recovery, and spawn scope passed")
