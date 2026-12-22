local quest = SeacrestGrounds
local stage = quest.stage

local function searchHoard(player)
	if quest.progress(player) == stage.salvage then
		if player:getItemCount(quest.ringId) == 0 and not player:addItem(quest.ringId, 1, false) then
			player:sendCancelMessage("Make room in your pack for the ring, then search again.")
			return
		end
		quest.advance(player, stage.ringFound)
		quest.markRoute(player)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You free a battered wedding band from the salvage heap. Take it back to Brandon.")
	else
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Old coins lie wedged in the rock.")
	end
end

local function searchShelf(player)
	if quest.progress(player) == stage.ringFound and player:getItemCount(quest.ringId) == 0 then
		-- A lost band can be identified in the salvage records without issuing another.
		player:setStorageValue(quest.storage.RingTracing, 1)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You copy the inscription from an old salvage record. Brandon can identify the ring from this tracing.")
	else
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "There are deep scratches in the stone.")
	end
end

local function record(player, storage, flag, nextStage, message, finished)
	local old = math.max(0, player:getStorageValue(storage))
	if bit.band(old, flag) ~= 0 then
		player:sendCancelMessage("You have already recorded this one.")
		return
	end
	local mask = bit.bor(old, flag)
	player:setStorageValue(storage, mask)
	if mask == 7 then
		quest.advance(player, nextStage)
		quest.markRoute(player)
		message = message .. " " .. finished
	end
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, message)
end

local function currentOpen(player)
	if quest.renegadesActive() then
		return true
	end
	player:sendCancelMessage("The water is quiet. Your work can resume during the next quara occupation.")
	return false
end

local function useStation(player, station)
	local progress = quest.progress(player)
	if (progress == stage.west and station == quest.stations[1]) or (progress == stage.east and station == quest.stations[2]) then
		quest.advance(player, progress == stage.west and stage.westSurveyed or stage.eastSurveyed)
		quest.markRoute(player)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, station.reading .. " Report this to the Guardian.")
	elseif progress == stage.listening and currentOpen(player) then
		station.pos:sendMagicEffect(CONST_ME_BUBBLES)
		record(player, quest.storage.Soundings, station.flag, stage.crossing, station.reading, "All three rhythms meet at the chamber current. Its entrance is marked on your map.")
	elseif progress ~= stage.listening then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The water stirs around the " .. station.label:lower() .. ".")
	end
end

local function tuneAnchor(player, station)
	if quest.progress(player) ~= stage.chamber then
		player:sendCancelMessage("The anchor is still.")
	elseif currentOpen(player) then
		station.anchor.pos:sendMagicEffect(CONST_ME_MAGIC_BLUE)
		record(player, quest.storage.Anchors, station.flag, stage.balanced, "You tune the anchor to the rhythm of the " .. station.label:lower() .. ".", "Use the earth anchor to settle the current.")
	end
end

local function settleCurrent(player)
	if quest.progress(player) ~= stage.balanced then
		player:sendCancelMessage("All three anchors must be in balance.")
	elseif currentOpen(player) then
		quest.advance(player, stage.settled)
		quest.markRoute(player)
		quest.heart.pos:sendMagicEffect(CONST_ME_MAGIC_GREEN)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The three notes fall silent together. Report to the Guardian to collect your reward.")
	end
end

local function registerSite(site, use)
	local action = Action()
	function action.onUse(player, item, fromPosition, target, toPosition)
		if fromPosition ~= site.pos or toPosition ~= site.pos or not site.pos:hasItem(site.id) then
			return false
		end
		use(player)
		return true
	end
	action:position(site.pos)
	action:register()
end

registerSite(quest.shelf, searchShelf)
for x = 33421, 33424 do
	registerSite({ pos = Position(x, quest.hoard.pos.y, quest.hoard.pos.z), id = quest.hoard.id }, searchHoard)
end
for _, station in ipairs(quest.stations) do
	registerSite(station, function(player)
		useStation(player, station)
	end)
	registerSite(station.anchor, function(player)
		tuneAnchor(player, station)
	end)
end
registerSite(quest.heart, settleCurrent)

local seaEar = Action()
function seaEar.onUse(player, item)
	if item:getTopParent() ~= player then
		return false
	end
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, quest.worldStatus())
	quest.markRoute(player)
	return true
end
seaEar:id(quest.seaEarId)
seaEar:register()
