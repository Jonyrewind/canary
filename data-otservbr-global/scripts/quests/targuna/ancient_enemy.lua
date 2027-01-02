local commanderDeath = CreatureEvent("TargunaCommanderDeath")
local missionKey = "targuna.an-ancient-enemy"

function commanderDeath.onDeath(creature)
	onDeathForDamagingPlayers(creature, function(_, player)
		if player:getQuestProgress(missionKey) == 1 then
			player:kv():set(missionKey, 2)
			player:updateStorage(missionKey, 2, 1, systemTime())
		end
	end)
	return true
end

commanderDeath:register()

local statues = {
	{ Position(31955, 31911, 8), 2069 },
	{ Position(31929, 31915, 8), 53069 },
	{ Position(31911, 31898, 8), 53068 },
	{ Position(31917, 31876, 8), 53068 },
	{ Position(31962, 31876, 8), 53070 },
	{ Position(31951, 31909, 9), 2068 },
	{ Position(31920, 31906, 9), 2067 },
	{ Position(31924, 31918, 9), 53067 },
	{ Position(31948, 31918, 9), 53067 },
	{ Position(31941, 31942, 9), 53067 },
	{ Position(31917, 31950, 9), 53068 },
	{ Position(31958, 31950, 9), 53068 },
	{ Position(31937, 31961, 9), 53069 },
	{ Position(31945, 31961, 9), 2069 },
}

for _, entry in ipairs(statues) do
	local position, statueId = entry[1], entry[2]
	local statue = Action()
	function statue.onUse(player, item, fromPosition)
		local tile = Tile(position)
		if fromPosition ~= position or not tile or not tile:getItemById(statueId) then
			return false
		end
		if player:hasCondition(CONDITION_POISON) then
			player:removeCondition(CONDITION_POISON)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The divine statue cures the poison.")
			position:sendSingleSoundEffect(SOUND_EFFECT_TYPE_SPELL_CURE_POISON)
			position:sendMagicEffect(CONST_ME_MAGIC_BLUE)
		end
		return true
	end
	statue:position(position)
	statue:register()
end
