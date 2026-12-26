local quest = WinterQuests
local stag, roost = quest.stag, quest.roost

local function kesar(player, stage, data, word)
	if getTibiaTimerDayOrNight() == "night" then
		return "Come back by daylight."
	end
	if stage < 1 then
		-- The Lion storyline has access flags but no completion writer here.
		if not player:isPremium() or player:getLevel() < 250 or (player:getBosstiaryKills("Drume") or 0) < 1 then
			return "I need a premium adventurer of level 250 who has defeated Drume."
		end
		quest.advance(player, stag, 1)
		return "Recover our family certificate. Put frozen starlight on the cathedral stand, then use a pick on the carved tile two steps south."
	elseif stage == 2 and player:getItemCount(52586) > 0 then
		quest.advance(player, stag, 3)
		return "Take the certificate to the expedition. Use the rope on the fishing boat south of Bounac."
	elseif stage == 12 then
		player:addOutfit(1436)
		player:addOutfit(1437)
		player:addOutfitAddon(1436, 2)
		player:addOutfitAddon(1437, 2)
		player:addAchievement("King's Council")
		quest.advance(player, stag, 13)
		return "Ada is safe. Wear this insignia as a royal advisor."
	end
	return "Consult your journal. I need word of Captain Banner and the Stags."
end

local function demeron(player, stage, data, word)
	if word == "return" or word == "bounac" then
		quest.travel(player, Position(32397, 32512, 7))
		return "Keep low on the crossing."
	end
	if stage == 3 and player:getItemCount(52586) > 0 then
		quest.advance(player, stag, 4)
		return "Make your way through the mines. Reach the camp on the ridge and find Lieutenant Harlan."
	end
	if stage >= 4 and (word == "repair" or word == "parts") and not data:get("repaired") then
		if quest.exchange(player, { { 52635, 30 }, { 52758, 20 }, { 52743, 10 } }, 52759) then
			data:set("repaired", true)
			return "That will keep our ship afloat. Take this compass."
		end
		return "We need 30 iron, 20 bronze and 10 silver parts salvaged from the three knights."
	end
	return "I can arrange your {return} to Bounac. Ask about {parts} to help with repairs."
end

local function harlan(player, stage, data, word)
	if stage >= 4 and word == "food" and not data:get("fed") then
		if player:removeItem(52636, 20) then
			data:set("fed", true)
			player:addExperience(10000, true)
			return "Twenty portions of venison! The camp will eat tonight."
		end
		return "Can you find twenty pieces of tender venison?"
	end
	if word == "herald" then
		if data:get("herald-found") then
			data:set("herald-reported", true)
			return "I will pass the news on to his family."
		end
		return "Our messenger vanished northwest of the camp."
	end
	if stage == 4 and data:get("mines") then
		quest.advance(player, stag, 5)
		return "The stairs by the landing are open to you. Find Hartford at the bastion."
	end
	return "Climb the ramp from the mines. We also need {food} and news of the {herald}."
end

local function hartford(player, stage, data, word)
	if stage == 5 then
		quest.advance(player, stag, 6)
		return "When the night harpies descend, cut off twenty fresh beaks with an obsidian knife. Report back with the {beaks}."
	elseif stage == 6 then
		local count = data:get("beaks") or 0
		if count < 20 or (word ~= "news" and word ~= "beaks" and word ~= "report") then
			return "You have skinned " .. count .. " of twenty night harpy beaks. Report your {news} when you are ready."
		end
		quest.advance(player, stag, 7)
	end
	return "Eldoran's court lies two floors above. Beyond the tapestry you will need a weapon."
end

local function eldoran(player, stage, data)
	if stage == 7 then
		quest.advance(player, stag, 8)
		return "Burn the three piles of corpses near the fires three floors below me. Bring me {news}."
	elseif stage == 8 then
		return "There are still bodies to burn."
	elseif stage == 9 then
		quest.advance(player, stag, 10)
		return "Seek Captain Banner beyond the frazzlemaw pens. Stop the Court Warlock."
	elseif stage == 11 then
		if not data:get("sword") then
			if not quest.give(player, 52824) then
				return "Make room for my ancestor's sword."
			end
			data:set("sword", true)
		end
		if not quest.give(player, 52828) then
			return "Make room for the brass-shod chest."
		end
		player:addAchievement("Bastard")
		quest.advance(player, stag, 12)
		return "The spell is broken. Take word to Kesar."
	end
	return "Our order remembers its allies."
end

local function banner(player, stage, data)
	if stage >= 10 then
		data:set("banner", true)
		return "The panel by the west wall opens the passage. The first person on the stones must hold off the knights."
	end
	return "I need orders from Eldoran."
end

local function zallar(player, _, data, word)
	local stage = player:getStorageValue(roost)
	if not player:isPremium() or player:getLevel() < 450 then
		return "I need a premium adventurer of level 450 to investigate Draconia."
	end
	if stage < 1 and (word == "unrest" or word == "mission") then
		if player:getItemCount(51976) == 0 and not quest.give(player, 51976) then
			return "Make room for a jade dragon head."
		end
		quest.advance(player, roost, 1)
		return "Take the Hellgate route to Draconia. Use the jade dragon head on the surface, then visit the dragon cemetery."
	elseif stage > 0 and word == "lost" and not quest.hasHead(player) then
		if quest.give(player, 51976) then
			return "Take better care of this talisman."
		end
	elseif stage >= 3 and (word == "passage" or word == "draconia") then
		quest.travel(player, Position(32785, 31606, 7))
		return "The canoe is yours."
	elseif stage == 3 then
		quest.advance(player, roost, 4)
		return "Seek the four hoards in order. Take the jade head to every battle. Recover the relics behind the green portals."
	elseif stage == 8 then
		quest.advance(player, roost, 9)
		return "The spirits are free. Take the left gate in the cemetery and confront the Bone Overlord in the southeast."
	elseif stage == 10 and word == "reward" then
		if not quest.give(player, math.random(52657, 52661)) then
			return "Make room for the rune."
		end
		quest.advance(player, roost, 11)
		return "The guardian can exchange all five distinct runes for a Crypt weapon."
	end
	return "Ask about the {unrest}, your {mission}, {passage} to Draconia, a {lost} talisman or your {reward}."
end

local function ancestor(player, _, data, word)
	local stage = player:getStorageValue(roost)
	if stage == 2 and quest.hasHead(player) then
		quest.advance(player, roost, 3)
		return "Four stolen treasures bind the dead. Tell S'Zallar the dragons need your help."
	elseif stage >= 11 and word == "trade" then
		if quest.exchange(player, { { 52657, 1 }, { 52658, 1 }, { 52659, 1 }, { 52660, 1 }, { 52661, 1 } }, math.random(52332, 52338)) then
			return "Your five runes have released a weapon."
		end
		return "Bring one of each crypt rune and room for a weapon."
	end
	return "The left arch leads to the Forgotten Crypt, the right to the Unhallowed Crypt. I can {trade} a complete set of runes."
end

local function register(name, look, respond, greeting)
	local npcType = Game.createNpcType(name)
	local config = {
		name = name,
		description = name,
		health = 100,
		maxHealth = 100,
		walkInterval = 0,
		walkRadius = 0,
		outfit = type(look) == "table" and look or { lookType = look, lookHead = 57, lookBody = 94, lookLegs = 19, lookFeet = 38 },
		flags = { floorchange = false },
	}
	local handler = NpcHandler:new(KeywordHandler:new())
	npcType.onThink = function(npc, interval)
		handler:onThink(npc, interval)
	end
	npcType.onAppear = function(npc, creature)
		handler:onAppear(npc, creature)
	end
	npcType.onDisappear = function(npc, creature)
		handler:onDisappear(npc, creature)
	end
	npcType.onMove = function(npc, creature, from, to)
		handler:onMove(npc, creature, from, to)
	end
	npcType.onSay = function(npc, creature, kind, message)
		handler:onSay(npc, creature, kind, message)
	end
	npcType.onCloseChannel = function(npc, creature)
		handler:onCloseChannel(npc, creature)
	end
	handler:setMessage(MESSAGE_GREET, greeting or "Greetings. Do you have a {mission} to discuss?")
	handler:setCallback(CALLBACK_MESSAGE_DEFAULT, function(npc, creature, kind, message)
		local player = Player(creature)
		if not player or not handler:checkInteraction(npc, creature) then
			return false
		end
		local word = message:lower()
		local reply = greeting
		if respond then
			if word == "yes" then
				word = "mission"
			end
			if not table.contains({ "help", "mission", "news", "word", "business", "beaks", "report", "passage", "draconia", "trade", "return", "bounac", "repair", "parts", "food", "herald", "unrest", "reward", "lost", "tell", "explain", "wall", "spirit", "problem" }, word) then
				return false
			end
			reply = respond(player, player:getStorageValue(stag), quest.data(player), word)
		end
		if reply then
			handler:say(reply, npc, creature)
		end
		return true
	end)
	handler:addModule(FocusModule:new(), name, true, true, respond ~= ancestor)
	npcType:register(config)
end

register("Kesar the Younger", { lookType = 1371, lookHead = 76, lookBody = 79, lookLegs = 95, lookFeet = 97, lookAddons = 2 }, kesar, "Bounac needs your {help}.")
register("Second in Command Demeron", { lookType = 1317, lookHead = 0, lookBody = 78, lookLegs = 101, lookFeet = 101, lookAddons = 2 }, demeron, "Tell me about your {mission}, {parts} or your {return}.")
register("Lieutenant Harlan", { lookType = 1371, lookHead = 95, lookBody = 97, lookLegs = 95, lookFeet = 97, lookAddons = 3 }, harlan)
register("Guard Captain Hartford", { lookType = 1900, lookHead = 114, lookBody = 76, lookLegs = 94, lookFeet = 19, lookAddons = 2 }, hartford, "State your {business}.")
register("Eldoran the Ambitious", { lookType = 1900, lookHead = 114, lookBody = 76, lookLegs = 94, lookFeet = 19, lookAddons = 2 }, eldoran, "What {news} do you bring?")
register("Captain Marie-Denise Banner", { lookType = 1723, lookHead = 114, lookBody = 100, lookLegs = 94, lookFeet = 114, lookAddons = 2 }, banner)
register("S'Zallar M'Andar", 130, zallar, "The dead stir. Ask about the {unrest}, your {mission}, {passage} or a {reward}.")
register("Dragon Ancestor Spirit", { lookType = 1883 }, ancestor, "Speak of your {mission} or {trade} the five runes.")
register("The Silent Oarsman", { lookType = 18 }, function(player, _, _, word)
	if word == "return" or word == "passage" then
		quest.travel(player, Position(32702, 31593, 7))
	end
	return "..."
end, "He gestures towards the {return} passage.")
register("Oblivis", { lookType = 153, lookHead = 0, lookBody = 95, lookLegs = 114, lookFeet = 114, lookAddons = 2 }, nil, "The graveyard lies inland. Listen closely when the ground grows still.")
register("Drunken Sailor", { lookType = 129, lookHead = 114, lookBody = 114, lookLegs = 0, lookFeet = 114, lookAddons = 2 }, nil, "Mind the marks on the ice! Stand by a blockade when the cannons fire.")
register("Brewmaster Bhaan", { lookType = 1816, lookHead = 19, lookBody = 78, lookLegs = 97, lookFeet = 97, lookAddons = 1 }, nil, "Grind a night harpy beak and stir the meal into our lager.")
register("Steward Volkmar", { lookType = 1900, lookHead = 114, lookBody = 114, lookLegs = 95, lookFeet = 95 }, nil, "The key to the forge could be in one of the chests on Ada.")

for _, name in ipairs({ "stranded lion knight", "exhausted lion knight", "weary lion knight", "hardened lion archer", "persevering lion archer", "swashbuckling lion archer" }) do
	register(name, name:find("archer") and 1316 or 1317, nil, "Demeron is leading the expedition. The path through the mines is dangerous.")
end
for _, name in ipairs({ "Guard Post", "Raubritter Post", "Raubritter Guard", "Raubritter Thug", "Raubritter Sentry", "Raubritter Sentinel" }) do
	register(name, 1900, nil, "Report to Lieutenant Harlan in the camp.")
end
for _, name in ipairs({ "Raubritter Patrol", "Raubritter Battler", "Raubritter Chastener", "Raubritter Honour Guard", "Raubritter Guardsman", "Raubritter Chastigator", "Raubritter Purifier" }) do
	register(name, name:find("Chast") and 1902 or 1900, nil, "Hartford commands the guard. Watch the skies at night.")
end
