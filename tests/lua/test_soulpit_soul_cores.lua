
-- Soulpit item catalogue reload regression tests.
-- Adapted for the custom Soulpit implementation.
-- Run: luajit tests/lua/test_soulpit_soul_cores.lua

local passed, failed, errors = 0, 0, {}

local function test(name, fn)
	local ok, err = pcall(fn)
	if ok then
		passed = passed + 1
	else
		failed = failed + 1
		table.insert(errors, { name = name, err = err })
	end
end

local function assert_equal(actual, expected, msg)
	if actual ~= expected then
		error(string.format(
			"%s (expected %s, got %s)",
			msg or "values differ",
			tostring(expected),
			tostring(actual)
		), 2)
	end
end

Position = function(x, y, z)
	return { x = x, y = y, z = z }
end

local zone = {
	addArea = function() end,
	setRemoveDestination = function() end,
}

Zone = function()
	return zone
end

CONST_ME_MAGIC_BLUE = 1
MESSAGE_EVENT_ADVANCE = 2

local function catalogueItemType(id, name)
	return {
		getId = function()
			return id
		end,
		getName = function()
			return name
		end,
	}
end

local function monsterType(name, raceId)
	return {
		name = function()
			return name
		end,
		raceId = function()
			return raceId
		end,
		Bestiaryrace = function()
			return 1
		end,
		isRewardBoss = function()
			return false
		end,
	}
end

local monsters = {
	rat = monsterType("Rat", 1),
	bat = monsterType("Bat", 2),
}

MonsterType = function(name)
	return monsters[name:lower()]
end

local catalogue = {}
local queries = 0

Game = {
	getSoulCoreItems = function()
		queries = queries + 1
		return catalogue
	end,
	getBestiaryList = function()
		return { "Rat", "Bat" }
	end,
	getMonstersByBestiaryStars = function()
		return { monsters.rat, monsters.bat }
	end,
}

ItemType = function(id)
	for _, itemType in ipairs(catalogue) do
		if itemType:getId() == id then
			return itemType
		end
	end
end

dofile("data-otservbr-global/lib/others/soulpit.lua")

test("does not cache item type objects", function()
	assert_equal(rawget(SoulPit, "soulCores"), nil)
end)

test("queries the current item catalogue on every call", function()
	local before = queries

	catalogue = {
		catalogueItemType(100, "rat soul core"),
	}

	assert_equal(SoulPit.getSoulCores(), catalogue)

	catalogue = {
		catalogueItemType(200, "bat soul core"),
	}

	assert_equal(SoulPit.getSoulCores(), catalogue)
	assert_equal(queries, before + 2)
end)

test("monster lookup follows catalogue reloads", function()
	catalogue = {
		catalogueItemType(100, "rat soul core"),
	}

	assert_equal(SoulPit.getMonsterForCore(100), monsters.rat)

	catalogue = {
		catalogueItemType(200, "rat soul core"),
	}

	assert_equal(SoulPit.getMonsterForCore(100), nil)
	assert_equal(SoulPit.getMonsterForCore(200), monsters.rat)
end)

test("core lookup follows catalogue reloads", function()
	catalogue = {
		catalogueItemType(100, "rat soul core"),
	}

	assert_equal(SoulPit.getCoreForMonster(monsters.rat), 100)

	catalogue = {
		catalogueItemType(200, "rat soul core"),
	}

	assert_equal(SoulPit.getCoreForMonster(monsters.rat), 200)
end)

test("random core uses the current catalogue", function()
	catalogue = {
		catalogueItemType(100, "rat soul core"),
	}

	assert_equal(SoulPit.randomCore(), 100)

	catalogue = {
		catalogueItemType(200, "bat soul core"),
	}

	assert_equal(SoulPit.randomCore(), 200)
end)

test("empty catalogue does not produce a reward", function()
	catalogue = {}

	assert_equal(SoulPit.randomCore(), nil)
end)

test("soul prism is excluded from monster lookup", function()
	catalogue = {
		catalogueItemType(SoulPit.soulPrismId, "rat soul core"),
	}

	assert_equal(SoulPit.getMonsterForCore(SoulPit.soulPrismId), nil)
	assert_equal(SoulPit.getCoreForMonster(monsters.rat), nil)
end)

test("fusion uses the current catalogue", function()
	catalogue = {
		catalogueItemType(100, "rat soul core"),
		catalogueItemType(200, "bat soul core"),
	}

	local reward
	local removed = 0

	local player = {
		addItem = function(_, id, count)
			reward = { id = id, count = count }
			return true
		end,
		getPosition = function()
			return { sendMagicEffect = function() end }
		end,
		sendTextMessage = function() end,
	}

	local function makeItem(id)
		return {
			getId = function()
				return id
			end,
			getCount = function()
				return 2
			end,
			remove = function()
				removed = removed + 1
				return true
			end,
		}
	end

	assert_equal(
		SoulPit.onFuseSoulCores(player, makeItem(100), makeItem(200)),
		true
	)

	assert_equal(reward.id == 100 or reward.id == 200, true)
	assert_equal(reward.count, 1)
	assert_equal(removed, 2)
end)

test("fusion rejects obsolete core IDs", function()
	catalogue = {
		catalogueItemType(200, "bat soul core"),
	}

	local obsoleteItem = {
		getId = function()
			return 100
		end,
	}

	local currentItem = {
		getId = function()
			return 200
		end,
	}

	assert_equal(
		SoulPit.onFuseSoulCores({}, obsoleteItem, currentItem),
		false
	)
end)

print(string.format("\n%d passed, %d failed", passed, failed))

if #errors > 0 then
	print("\nFailed tests:")
	for _, e in ipairs(errors) do
		print(string.format("  FAIL: %s\n        %s", e.name, e.err))
	end
	os.exit(1)
end
