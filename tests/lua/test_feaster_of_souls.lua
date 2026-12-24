-- Run from the repository root with LuaJIT.
local root = "data-otservbr-global/"
local scripts = root .. "scripts/quests/feaster_of_souls/"
local events, moves, actions, zones, timers, tiles, players, monsters = {}, {}, {}, {}, {}, {}, {}, {}
local enabled, failSpawn = false, nil
local function noop() end
local function yes()
	return true
end
configKeys = {}
configManager = {
	getNumber = function()
		return 1
	end,
	getBoolean = function()
		return enabled
	end,
}
GROUP_TYPE_GOD, ACCOUNT_TYPE_GAMEMASTER = 6, 4
COMBAT_HEALING, COMBAT_EARTHDAMAGE, COMBAT_DEATHDAMAGE = 1, 2, 3
CONDITION_GREATERHEX, CONDITION_PARAM_STAT_MAXHITPOINTSPERCENT = 4, 5
function Condition()
	return {
		setParameter = function(self, key, value)
			if key then
				self[key] = value
			end
		end,
	}
end
function addEvent(fn, delay, ...)
	local args = { ... }
	local id = #timers + 1
	timers[id] = {
		fn = function()
			fn(unpack(args))
		end,
		delay = delay,
	}
	return id
end
function stopEvent(id)
	timers[id].stopped = true
end
local function nextTimer(ms)
	for _, timer in ipairs(timers) do
		if timer.delay == ms and not timer.stopped then
			timer.stopped = true
			return timer.fn
		end
	end
	error("missing timer " .. ms)
end
local position = { sendMagicEffect = noop }
position.__index = position
function position:toString()
	return table.concat({ self.x, self.y, self.z }, ",")
end
function position.__eq(a, b)
	return a:toString() == b:toString()
end
function position:getDistance(other)
	return math.max(math.abs(self.x - other.x), math.abs(self.y - other.y))
end
function position:isInRange(a, b)
	return self.x >= a.x and self.x <= b.x and self.y >= a.y and self.y <= b.y and self.z >= a.z and self.z <= b.z
end
function Position(x, y, z)
	if type(x) == "table" then
		return Position(x.x, x.y, x.z)
	end
	return setmetatable({ x = x, y = y, z = z }, position)
end
function Tile(pos)
	local key = Position(pos):toString()
	if not tiles[key] then
		local t = { items = { [8911] = true }, ground = {
			getActionId = noop,
			getUniqueId = noop,
			getId = function()
				return 351
			end,
			transform = noop,
		} }
		function t:getItemById(id)
			return self.items[id]
		end
		function t:getGround()
			return self.ground
		end
		function t:getItems()
			return {}
		end
		function t:getBottomCreature()
			for _, p in ipairs(players) do
				if p.pos == Position(pos) then
					return p
				end
			end
		end
		tiles[key] = t
	end
	return tiles[key]
end
local function register(name)
	local event = { register = noop, interval = noop }
	events[name] = event
	return event
end
GlobalEvent, CreatureEvent, ZoneEvent, EventCallback = register, register, register, register
local function registration(list)
	return {
		register = noop,
		type = noop,
		position = function(self, pos)
			local key = Position(pos):toString()
			assert(not list[key], "duplicate " .. key)
			list[key] = self
		end,
		id = function(self, ...)
			for _, id in ipairs({ ... }) do
				assert(not list[id], id)
				list[id] = self
			end
		end,
	}
end
function MoveEvent()
	return registration(moves)
end
function Action()
	return registration(actions)
end
function toKey(s)
	return s:lower():gsub(" ", "-")
end
function Zone(name)
	if zones[name] then
		return zones[name]
	end
	local zone = { areas = {}, blockFamiliars = noop, refresh = noop, removeMonsters = noop }
	function zone:addArea(a, b)
		table.insert(self.areas, { a, b })
	end
	function zone:setRemoveDestination(pos)
		self.exit = pos
	end
	function zone:isInZone(pos)
		for _, area in ipairs(self.areas) do
			if pos:isInRange(unpack(area)) then
				return true
			end
		end
	end
	function zone:getPlayers()
		local result = {}
		for _, p in ipairs(players) do
			if self:isInZone(p.pos) then
				table.insert(result, p)
			end
		end
		return result
	end
	function zone:countPlayers()
		return #self:getPlayers()
	end
	function zone:removePlayers()
		for _, p in ipairs(self:getPlayers()) do
			p.pos = self.exit
			if events[self] then
				events[self].afterLeave(self, p)
			end
		end
	end
	zones[name] = zone
	return zone
end
local actor = {
	getGroup = function()
		return {
			getId = function()
				return 1
			end,
		}
	end,
	getAccountType = function()
		return 1
	end,
	registerEvent = noop,
	say = noop,
	sendTextMessage = noop,
	sendCancelMessage = noop,
	sendBosstiaryCooldownTimer = noop,
}
actor.__index = actor
function actor:getId()
	return self.id
end
function actor:getGuid()
	return self.id + 100
end
function actor:getLastLoginSaved()
	return self.session or 1
end
function actor:getName()
	return self.name
end
function actor:isMonster()
	return self.name ~= nil
end
function actor:isPlayer()
	return self.name == nil
end
function actor:getPlayer()
	if self:isPlayer() then
		return self
	end
end
function actor:isPremium()
	return self.premium
end
function actor:getLevel()
	return self.level
end
function actor:getPosition()
	return self.pos
end
function actor:teleportTo(pos)
	self.pos = Position(pos)
	return true
end
function actor:getStorageValue(key)
	return self.storage[key] or -1
end
function actor:setStorageValue(key, value)
	self.storage[key] = value
end
function actor:getBossCooldown(name)
	return self.cooldowns[name] or 0
end
function actor:setBossCooldown(name, time)
	self.cooldowns[name] = time
end
function actor:getHealth()
	return self.hp
end
function actor:setHealth(hp)
	self.hp = hp
end
function actor:addHealth(amount)
	self.hp = self.hp + amount
end
function actor:remove()
	monsters[self.id] = nil
end
function actor:addCondition(hex)
	self.hex = hex
end
function actor:getCondition()
	return self.hex
end
function actor:removeCondition()
	self.hex = nil
end
function actor:addOutfit(id)
	self.outfits[id] = (self.outfits[id] or 0) + 1
end
function actor:addAchievement(name)
	self.achievement = name
end
function actor:getItemCount(id)
	return self.bag[id] or 0
end
function actor:removeItem(id, count)
	if self:getItemCount(id) < count then
		return false
	end
	self.bag[id] = self.bag[id] - count
	return true
end
function actor:addItem(id, count)
	self.bag[id] = self:getItemCount(id) + count
	return true
end
local seq = 100
Game = { getTimeInWords = tostring }
function Game.createMonster(name, pos)
	if name == failSpawn then
		return nil
	end
	seq = seq + 1
	monsters[seq] = setmetatable({ id = seq, pos = pos, name = name, hp = 300000, storage = {} }, actor)
	return monsters[seq]
end
function Monster(id)
	return monsters[id]
end
function Player(id)
	return players[id]
end
function doTargetCombatHealth(_, target, _, value)
	target:addHealth(value)
end
function MonsterType(name)
	return {
		name = function()
			return name
		end,
	}
end
local function character()
	local p = setmetatable({ id = #players + 1, pos = Position(0, 0, 0), level = 250, premium = true, storage = {}, hp = 3000, bag = {}, outfits = {}, cooldowns = {} }, actor)
	table.insert(players, p)
	return p
end
dofile(root .. "lib/core/storages.lua")
dofile("data/libs/functions/lever.lua")
dofile("data/libs/functions/boss_lever.lua")
dofile(root .. "lib/quests/feaster_of_souls.lua")
KV = {}
function KV.scoped()
	return KV
end
dofile(root .. "lib/quests/seacrest_grounds.lua")
dofile(root .. "lib/quests/ferumbras_ascension.lua")
dofile(root .. "scripts/quests/ferumbras_ascension/actions_sacrifice.lua")
dofile(root .. "scripts/creaturescripts/customs/freequests.lua")
local brainEncounter = { startOnEnter = noop, register = noop, removeMonsters = noop }
for _, method in ipairs({ "addRemoveMonsters", "addBroadcast", "addSpawnMonsters", "addStage", "autoAdvance", "addRemovePlayers" }) do
	brainEncounter[method] = function(self)
		return self
	end
end
function Encounter()
	return brainEncounter
end
function SimpleTeleport(pos)
	MoveEvent():position(pos)
end
for _, script in ipairs({ "actions_portal_brain_head", "actions_portal_minis_feaster", "actions_rock_entrance", "actions_slab", "creaturescripts_greed_worm_death" }) do
	dofile(scripts .. script .. ".lua")
end
for _, script in ipairs({ "actions_bosses_killed", "actions_missions", "actions_entrances", "actions_portal_pale_worm", "actions_the_dread_maiden_lever", "actions_the_fear_feaster_lever", "actions_the_unwelcome_lever", "actions_the_pale_worm_lever", "pale_worm_mechanics", "creaturescripts_pale_worm_death", "creaturescripts_brother_worm_death", "actions_soulforged_lantern", "actions_thaian" }) do
	dofile(scripts .. script .. ".lua")
end
local definitions = {}
function Game.createMonsterType(name)
	return {
		register = function(_, def)
			assert(not definitions[name], name)
			definitions[name] = def
			for _, event in ipairs(def.events or {}) do
				assert(events[event], name .. " has no handler for " .. event)
			end
		end,
	}
end
dofile(root .. "monster/bosses/brain_head.lua")
for _, monster in ipairs({ "a_weak_spot", "brother_worm", "encounter_creatures", "greed_worm", "hunger_worm", "irgix_the_flimsy", "thaian", "the_dread_maiden", "the_fear_feaster", "the_pale_worm", "the_unwelcome", "unaz_the_mean", "vok_the_freakish", "wormling" }) do
	dofile(root .. "monster/quests/feaster_of_souls/" .. monster .. ".lua")
end
local quest = FeasterOfSouls
local s = quest.storage
local p, second = character(), character()
local login = events.FreeQuests.onLogin
local function step(who, pos)
	local from = who.pos
	who.pos = pos
	return assert(moves[pos:toString()], pos:toString()).onStepIn(who, nil, pos, from)
end
local entrance = Position(32962, 31497, 7)
assert(login(p) and quest.stage(p) == -1)
assert(SeacrestGrounds.progress(p) == -1)
assert(not step(p, entrance))
enabled = true
p:setStorageValue(Storage.FreeQuests, 1)
assert(login(p) and quest.stage(p) == 17 and #timers == 0)
assert(SeacrestGrounds.progress(p) == SeacrestGrounds.stage.north)
SeacrestGrounds.advance(p, SeacrestGrounds.stage.complete)
assert(login(p) and SeacrestGrounds.progress(p) == SeacrestGrounds.stage.complete)
assert(p:getStorageValue(Storage.Quest.U8_4.BloodBrothers.VengothAccess) == 1)
assert(login(second) and quest.stage(second) == 17)
assert(SeacrestGrounds.progress(second) == SeacrestGrounds.stage.north)
local staleGrant = nextTimer(500)
login(second)
second.session = 2
staleGrant()
assert(second:getStorageValue(Storage.Quest.U9_60.BigfootsBurden.QuestLine) == -1)
nextTimer(500)()
assert(second:getStorageValue(Storage.Quest.U9_60.BigfootsBurden.QuestLine) == 12)
assert(#quest.missingBosses(p) == 3 and not next(p.cooldowns) and not next(p.outfits))
p.level = 249
assert(not step(p, entrance))
p.level = 250
p.premium = false
assert(not step(p, entrance))
p.premium = true
assert(step(p, entrance) and p.pos == Position(33647, 31438, 10))
local portal = Position(33570, 31444, 10)
step(p, portal)
assert(p.pos == Position(33570, 31445, 10))

local function pull(name, party)
	local lever = BossLever[name:lower()]
	for i, player in ipairs(party) do
		player.pos = lever.playerPositions[i].pos
	end
	actions[lever._position:toString()].onUse(party[1])
	return quest.run(name)
end
local function defeat(run)
	local boss = assert(Monster(run.boss))
	boss.hp = 0
	local death = events.FeasterOfSoulsBossDeath.onDeath
	death(boss)
	death(boss)
	assert(not quest.run(run.name))
end
local party = { p, second }
local first = "The Unwelcome"
failSpawn = first
assert(not pull(first, party) and not next(p.cooldowns))
failSpawn = nil
second.storage[s.Questline] = 1
assert(not pull(first, party) and not next(p.cooldowns))
login(second)
local run = assert(pull(first, party))
local stale = nextTimer(20000)
run:abort()
assert(#quest.missingBosses(p) == 3)
p.cooldowns, second.cooldowns = {}, {}
run = assert(pull(first, party))
stale()
assert(not run.proxy)
nextTimer(20000)()
local boss = Monster(run.boss)
local hp = boss.hp
local proxy = Monster(run.proxy)
events.FeasterProxy.onHealthChange(proxy, p, -500, 2, -300, 3)
assert(boss.hp == hp - 800)
ORIGIN_NONE, COMBAT_NEUTRALDAMAGE = 0, 7
local reflected = { origin = ORIGIN_NONE, primary = { type = COMBAT_NEUTRALDAMAGE, value = -500 }, secondary = { type = COMBAT_DEATHDAMAGE, value = -140 } }
events.FeasterProxyReflections.creatureOnCombat(p, proxy, reflected)
assert(reflected.primary.value == 0 and reflected.secondary.value == 0)
defeat(run)
reflected.secondary.value = -80
events.FeasterProxyReflections.creatureOnCombat(p, proxy, reflected)
assert(reflected.secondary.value == -80)
assert(p.cooldowns[first:lower()] >= os.time() + 71999)
assert(not pull(first, party))
run = assert(pull("The Dread Maiden", party))
local a, _, b = events.FeasterMaidenShield.onHealthChange(Monster(run.boss), p, -400, 2, -160, 3)
assert(a == -40 and b == -16)
local vortex = Position(33710, 31498, 14)
Tile(vortex).items[32414] = true
for id, color in pairs(run.souls) do
	if color == 32414 then
		step(Monster(id), vortex)
		break
	end
end
assert(run.percent == 20)
defeat(run)
run = assert(pull("The Fear Feaster", party))
nextTimer(30000)()
assert(p.pos.x == 33780 and run.symbol)
events.FeasterSymbolDeath.onDeath(Monster(run.symbol))
assert(p.pos.x == 33711)
defeat(run)
assert(#quest.missingBosses(p) == 0 and #quest.missingBosses(second) == 0)
local final = "The Pale Worm"
assert(not pull(final, party))
local toll = Position(33772, 31502, 13)
Tile(toll).items[23726] = true
for _, player in ipairs(party) do
	step(player, portal)
	step(player, toll)
	assert(player.pos.x == 33769 and player.storage[s.PaleWormEntrance] == -1)
	player.bag[32703] = 4
	step(player, toll)
	assert(player.bag[32703] == 2)
	local web = Position(33784, 31502, 13)
	Tile(web).items[2699] = true
	step(player, web)
	assert(player.pos.x == 33769)
	step(player, toll)
	step(player, Position(33822, 31506, 13))
	assert(player.bag[32703] == 0 and player.storage[s.PaleWormEntrance] == 1)
end
failSpawn = final
assert(not pull(final, party) and not p.hex and not p.cooldowns[final:lower()])
failSpawn = "A Weak Spot"
assert(not pull(final, party) and not p.hex and not p.cooldowns[final:lower()])
failSpawn = nil
run = assert(pull(final, party))
assert(p.hex[5] == 40 and second.hex and p.storage[s.PaleWormEntrance] == -1)
actions[32591].onUse(p, { itemid = 32591, remove = noop })
assert(not p.hex and second.hex)
second.pos = Position(33805, 31506, 15)
defeat(run)
for _, player in ipairs(party) do
	assert(not player.hex and player.outfits[1270] == 1 and player.outfits[1271] == 1 and not player.achievement)
	assert(login(player) and quest.stage(player) == 18 and player.storage[s.PaleWormKilled] == 1)
end
local log = dofile(root .. "lib/core/quests/catalog/053_feaster_of_souls.lua")
assert(log.missions[4].states[17](p):find("labyrinth"))
-- The next rotation still requires a crossing. Timeout cleans both floors
-- without awarding anything, and an expired room cannot credit its old boss.
for _, player in ipairs(party) do
	player.cooldowns[final:lower()] = 0
end
assert(not pull(final, party))
for _, player in ipairs(party) do
	player.storage[s.PaleWormEntrance] = 1
end
run = assert(pull(final, party))
second.pos = Position(33805, 31506, 15)
local oldBoss = Monster(run.boss)
nextTimer(1500000)()
assert(not p.hex and not second.hex and not quest.run(final))
assert(p.pos.z == 10 and second.pos.z == 10)
events.FeasterOfSoulsBossDeath.onDeath(oldBoss)
assert(p.outfits[1270] == 1 and not p.achievement)
local natural = character()
enabled = false
quest.advance(natural, 1)
do
	local ferumbras = Storage.Quest.U10_90.FerumbrasAscension
	local function reagent(id)
		return {
			getId = function()
				return id
			end,
			getName = function()
				return tostring(id)
			end,
			remove = function(self, count)
				assert(count == 1 and not self.removed)
				self.removed = true
			end,
		}
	end
	local flower = reagent(3661)
	local useFlower = assert(actions[3661]).onUse
	local distiller = { itemid = 5468 }
	assert(not useFlower(p, flower, nil, distiller, natural.pos) and not flower.removed)
	assert(useFlower(natural, flower, nil, distiller, natural.pos) and flower.removed)
	assert(natural:getItemCount(32603) == 1 and natural:getStorageValue(ferumbras.Fount) == -1)

	local wellPosition = Position(33421, 32383, 12)
	local decoration = { itemid = 20374 }
	flower = reagent(3661)
	assert(not useFlower(natural, flower, nil, decoration, wellPosition) and not flower.removed)
	local wells = {
		wellPosition,
		Position(33422, 32383, 12),
		Position(33421, 32384, 12),
		Position(33422, 32384, 12),
	}
	for index, pos in ipairs(wells) do
		Tile(pos).items[2093 + index] = {
			getActionId = function(self)
				return self.aid
			end,
			setActionId = function(self, aid)
				self.aid = aid
			end,
			transform = function(self, id)
				self.transformedId = id
			end,
			aid = 53805,
		}
	end
	local statue = Tile(Position(33415, 32379, 12))
	statue.items[22163] = true
	assert(not useFlower(natural, flower, nil, decoration, wellPosition) and not flower.removed)
	statue.items[22163] = nil
	assert(not useFlower(natural, flower, nil, decoration, natural.pos) and not flower.removed)
	assert(useFlower(natural, flower, nil, decoration, wellPosition) and flower.removed)
	assert(natural:getStorageValue(ferumbras.Flower) == 1 and natural:getStorageValue(ferumbras.Fount) == 1)
	flower = reagent(3661)
	assert(useFlower(natural, flower, nil, decoration, wellPosition) and not flower.removed)
	assert(natural:getStorageValue(ferumbras.Fount) == 1)
	for _, id in ipairs({ 9685, 22158 }) do
		local item = reagent(id)
		assert(actions[id].onUse(natural, item, nil, decoration, wellPosition) and item.removed)
	end
	local ringItem = reagent(22170)
	local lastTile = Tile(wells[4])
	local lastWell = lastTile.items[2097]
	lastTile.items[2097] = nil
	assert(not actions[22170].onUse(natural, ringItem, nil, decoration, wellPosition) and not ringItem.removed)
	assert(natural:getStorageValue(ferumbras.Fount) == 3 and natural:getStorageValue(ferumbras.Ring2) == -1)
	lastTile.items[2097] = lastWell
	assert(actions[22170].onUse(natural, ringItem, nil, decoration, wellPosition) and ringItem.removed)
	assert(natural:getStorageValue(ferumbras.Fount) == 4)
	for index, pos in ipairs(wells) do
		local well = Tile(pos).items[2093 + index]
		assert(well.transformedId == 22165 + index and well.aid == 100)
	end
	assert(not useFlower(character(), flower, nil, decoration, wellPosition) and not flower.removed)
end
local function ring(x, y, z)
	natural.pos = Position(x, y, z)
	actions[32582].onUse(natural, {
		getId = function()
			return 32582
		end,
	})
end
ring(32408, 31788, 7)
ring(32408, 31788, 7)
assert(natural.storage[s.Bells] == 1)
ring(32177, 31836, 8)
ring(32629, 32417, 9)
assert(quest.stage(natural) == 1)
actions[32584].onUse(natural, {
	getId = function()
		return 32584
	end,
	remove = noop,
})
assert(quest.stage(natural) == 2)
quest.advance(natural, 8)
assert(not quest.knellComplete(natural, 8))
ring(33000, 31611, 11)
ring(32802, 31068, 7)
ring(33296, 32861, 13)
assert(quest.knellComplete(natural, 8))
quest.advance(natural, 12)
assert(not quest.knellComplete(natural, 12))

-- Run the real dialogue callbacks for an ordinary player and a returning FreeQuests character.
local handlers = {}
CALLBACK_MESSAGE_DEFAULT, CALLBACK_GREET = 1, 2
KeywordHandler = {
	new = function()
		return { addKeyword = noop }
	end,
}
NpcHandler = {
	new = function()
		local handler = { setMessage = noop, addModule = noop, checkInteraction = yes, say = noop, topics = {} }
		function handler:setTopic(id, topic)
			self.topics[id] = topic
		end
		function handler:getTopic(id)
			return self.topics[id]
		end
		function handler:setCallback(k, cb)
			self[k] = cb
		end
		handlers[#handlers + 1] = handler
		return handler
	end,
}
FocusModule = { new = noop }
StdModule = { say = noop }
function Game.createNpcType()
	return { register = noop }
end
function MsgContains(message, word)
	return message:find(word, 1, true) ~= nil
end
function Player(value)
	return type(value) == "table" and value or players[value]
end
function actor:canFightBoss(name)
	return self:getBossCooldown(name:lower()) <= os.time()
end
for _, file in ipairs({ "para_norbert", "the_thaian", "spectulus" }) do
	dofile(root .. "npc/" .. file .. ".lua")
end
local function report(player)
	handlers[1][1](nil, player, nil, "report")
end
report(p)
assert(quest.stage(p) == 19 and p.achievement == "Beyonder")
enabled = true
login(p)
assert(quest.stage(p) == 19 and p:getBossCooldown(final:lower()) > os.time())
enabled = false
local story = character()
report(story)
assert(quest.stage(story) == 1 and story:getItemCount(32582) == 1)
quest.advance(story, 3)
report(story)
assert(quest.stage(story) == 4 and story:getItemCount(32225) == 1)
story.storage[s.Samples] = 20
story.bag[32197] = 20
report(story)
assert(quest.stage(story) == 5 and story:getItemCount(32226) == 1)
story.bag[32228] = 20
report(story)
assert(quest.stage(story) == 5)
story.storage[s.Purified] = 20
report(story)
assert(quest.stage(story) == 6)
story.pos = Position(31954, 32325, 10)
Zone("boss.brain-head"):addArea(story.pos, story.pos)
local brain = Game.createMonster("Brain Head", story.pos)
brainEncounter:onMonsterSpawn(brain)
brainEncounter:onReset()
events.FeasterBrainDeath.onDeath(brain)
assert(quest.stage(story) == 6)
brainEncounter:onMonsterSpawn(brain)
events.FeasterBrainDeath.onDeath(Game.createMonster("Brain Head", story.pos))
assert(quest.stage(story) == 6)
events.FeasterBrainDeath.onDeath(brain)
assert(quest.stage(story) == 7)
report(story)
assert(quest.stage(story) == 8)
function story:getSlotItem()
	return {
		getId = function()
			return 32585
		end,
	}
end
local banuta = Position(32883, 32518, 7)
assert(not step(story, banuta))
story.storage[s.Bells] = 7
assert(step(story, banuta) and quest.stage(story) == 9)
report(story)
assert(quest.stage(story) == 9)
story.storage[s.IrgixKilled], story.storage[s.UnazKilled], story.storage[s.VokKilled] = 1, 1, 1
report(story)
local function spectulus()
	handlers[3][1](nil, story, nil, "thaian")
end
spectulus()
assert(quest.stage(story) == 10)
story.storage[Storage.Quest.U8_54.SeaOfLight.Mission3] = 4
spectulus()
assert(quest.stage(story) == 11)
local function bargain()
	for _, msg in ipairs({ "need", "yes", "yes" }) do
		handlers[2][1](nil, story, nil, msg)
	end
end
bargain()
assert(quest.stage(story) == 12)
story.storage[s.Bells] = 7
story.bag[32583] = 3
bargain()
assert(quest.stage(story) == 13 and story.bag[32583] == 0)
story.bag[32567] = 100
bargain()
assert(quest.stage(story) == 14 and story.bag[32567] == 0)
local deposit = Position(33850, 31812, 8)
Tile(deposit).items[32634] = true
assert(actions[deposit:toString()].onUse(story, nil, deposit))
assert(quest.stage(story) == 15 and handlers[2][2](nil, story) == false)
local fight = assert(pull("Thaian", { story }))
local function clearWave()
	for id in pairs(fight.wave) do
		events.FeasterProspectorDeath.onDeath(Monster(id), nil, story)
	end
end
clearWave()
nextTimer(1000)()
clearWave()
assert(Monster(fight.boss).hp == 295000)
defeat(fight)
assert(quest.stage(story) == 16 and story.achievement == "Prospectre")
spectulus()
assert(quest.stage(story) == 17)
print("Feaster of Souls quest and rotation tests passed")
