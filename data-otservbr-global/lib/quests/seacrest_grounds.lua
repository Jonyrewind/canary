SeacrestGrounds = {
	storage = Storage.Quest.U10_70.TwentyMilesBeneathTheSea,
	world = KV.scoped("worldchanges"):scoped("seacrest-grounds"),
	killsPerPhase = 2000,
	fromPosition = Position(33362, 31611, 13),
	toPosition = Position(33595, 31912, 15),
	ringId = 21745,
	seaEarId = 21754,
	stage = {
		commissioned = 1,
		salvage = 2,
		ringFound = 3,
		west = 4,
		westSurveyed = 5,
		east = 6,
		eastSurveyed = 7,
		north = 8,
		listening = 9,
		crossing = 10,
		chamber = 11,
		balanced = 12,
		settled = 13,
		complete = 14,
	},
	brandon = Position(33548, 31864, 7),
	guardian = Position(33547, 31632, 14),
	shelf = { pos = Position(33545, 31624, 14), id = 7255, label = "Salvage records" },
	hoard = { pos = Position(33422, 31894, 15), id = 21750, label = "Southern salvage cache" },
	vaultEntrance = Position(33406, 31862, 14),
	crossing = Position(33476, 31711, 15),
	chamberLanding = Position(33476, 31707, 15),
	hubLanding = Position(33542, 31632, 14),
	currents = {
		{ landing = Position(33395, 31803, 15), passage = Position(33393, 31803, 15), undertow = Position(33391, 31801, 15), hint = "Two streams pull at the ledge. Follow the eastern one." },
		{ landing = Position(33387, 31791, 15), passage = Position(33387, 31790, 15), undertow = Position(33387, 31794, 15), hint = "The two streams line up from north to south. Take the northern one." },
		{ landing = Position(33397, 31793, 15), passage = Position(33399, 31794, 15), undertow = Position(33397, 31792, 15), hint = "You can hear the anchors below you. Follow the southern stream." },
	},
	heart = { pos = Position(33474, 31704, 15), id = 21811, label = "Earth anchor" },
	stations = {
		{
			pos = Position(33404, 31806, 13),
			id = 5449,
			label = "West wreck",
			flag = 1,
			anchor = { pos = Position(33476, 31702, 15), id = 21810, label = "Dark anchor" },
			reading = "A loose nail in the cabin wall strikes twice with every surge.",
		},
		{
			pos = Position(33555, 31776, 13),
			id = 21791,
			label = "East statue",
			flag = 2,
			anchor = { pos = Position(33476, 31706, 15), id = 21809, label = "Light anchor" },
			reading = "The statue whistles a single clear note as the water draws back.",
		},
		{
			pos = Position(33419, 31652, 14),
			id = 13678,
			label = "North coral",
			flag = 4,
			anchor = { pos = Position(33478, 31704, 15), id = 21808, label = "Life anchor" },
			reading = "Three streams of bubbles rise from the coral, then stop together.",
		},
	},
}

local quest = SeacrestGrounds
local stage = quest.stage

function quest.progress(player)
	return player:getStorageValue(quest.storage.Questline)
end

function quest.advance(player, nextStage)
	player:setStorageValue(quest.storage.Questline, nextStage)
end

function quest.nextCurrent(player)
	return math.max(0, math.min(#quest.currents - 1, player:getStorageValue(quest.storage.Current))) + 1
end

function quest.renegadesActive()
	local state = quest.world:get("state")
	return state and state.renegades == true or false
end

function quest.worldStatus()
	local state = quest.world:get("state")
	if state and state.renegades then
		return "Renegade quaras hold the grounds. The Guardian is taking soundings from divers."
	elseif state and state.kills >= math.floor(quest.killsPerPhase / 2) then
		return "The current under Oramond is warming. The serpents still hold the grounds."
	end
	return "The current is quiet. Divers report sea serpents in the grounds."
end

function quest.addGuideKeyword(keywordHandler, npcHandler)
	keywordHandler:addKeyword({ "sea serpent" }, function(npc, player, message, keywords)
		return StdModule.say(npc, player, message, keywords, { npcHandler = npcHandler, text = quest.worldStatus() })
	end)
end

local function mark(player, position, label)
	player:addMapMark(position, MAPMARK_FLAG, label)
end

function quest.markRoute(player)
	local progress = quest.progress(player)
	if progress < stage.commissioned or progress == stage.ringFound then
		mark(player, quest.brandon, "Mr Brandon")
		if progress == stage.ringFound and player:getItemCount(quest.ringId) == 0 then
			mark(player, quest.shelf.pos, quest.shelf.label)
		end
	elseif progress == stage.commissioned or progress == stage.westSurveyed or progress == stage.eastSurveyed or progress == stage.north or progress == stage.settled then
		mark(player, quest.guardian, "Guardian of the Deep Seas")
	elseif progress == stage.salvage then
		mark(player, quest.vaultEntrance, "Salvage vault entrance")
		mark(player, quest.hoard.pos, quest.hoard.label)
	elseif progress == stage.west or progress == stage.east then
		local station = quest.stations[progress == stage.west and 1 or 2]
		mark(player, station.pos, station.label)
	elseif progress == stage.listening or progress == stage.chamber then
		local recording = progress == stage.listening
		if not recording then
			mark(player, quest.crossing, "Chamber current")
		end
		local mask = math.max(0, player:getStorageValue(recording and quest.storage.Soundings or quest.storage.Anchors))
		for _, station in ipairs(quest.stations) do
			if bit.band(mask, station.flag) == 0 then
				local site = recording and station or station.anchor
				mark(player, site.pos, site.label)
			end
		end
	elseif progress == stage.crossing then
		mark(player, quest.crossing, "Chamber current")
	elseif progress == stage.balanced then
		mark(player, quest.crossing, "Chamber current")
		mark(player, quest.heart.pos, quest.heart.label)
	end
end

-- Only change these mapped fixtures. Custom replacements stay under map ownership.
function quest.updateAltars(renegades)
	local fromId, toId = 21787, 21796
	if renegades then
		fromId, toId = toId, fromId
	end
	for _, x in ipairs({ 33538, 33542, 33546 }) do
		local tile = Tile(Position(x, 31636, 15))
		local altar = tile and tile:getItemById(fromId)
		if altar then
			altar:transform(toId)
		end
	end
end
