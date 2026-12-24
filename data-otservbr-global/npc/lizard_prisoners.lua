local name = "Lizard Prisoners"
local npcType = Game.createNpcType(name)

function npcType.onSay(npc, creature, speech, message)
	local player = creature:getPlayer()
	if not player or speech ~= TALKTYPE_SAY or not MsgContains(message, "hi") then
		return
	end
	local pos = player:getPosition()
	if pos.z ~= 7 or pos:getDistance(npc:getPosition()) > 4 then
		return
	end
	local kv = player:kv()
	if kv:get("revolution-active") and kv:get("revolution-fish") and not kv:get("revolution-fed") then
		kv:set("revolution-greeted", true)
		npc:say("Pleazze, pazz uz zome food through the barzz!", TALKTYPE_SAY)
	end
end

npcType:register({
	name = name,
	description = name,
	health = 100,
	maxHealth = 100,
	walkRadius = 0,
	outfit = { lookType = 338 },
	flags = { floorchange = false },
})
