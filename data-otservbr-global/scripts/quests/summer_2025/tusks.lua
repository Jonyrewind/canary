local quest = SummerQuests
local stage = quest.tusks
local fortress = Position(32915, 31444, 6)
local ritualRoom = Position(32897, 31423, 12)
local belly = Position(32950, 31510, 14)
local depths = Position(32950, 31463, 15)

function quest.bat(player)
	if player:getStorageValue(stage) >= 1 then
		return "Anaztassja is waiting in the Norcferatu Fortress on Vengoth."
	end
	if not player:isPremium() or player:getLevel() < 250 or player:getStorageValue(Storage.Quest.U8_4.BloodBrothers.VengothAccess) < 1 then
		return "You need a premium adventurer of level 250 with passage to Vengoth."
	end
	quest.advance(player, stage, 1)
	return "Something has roused the vampires of Vengoth. Go to the Norcferatu Fortress and find Anaztassja Moroia. She will tell you who to speak to."
end

function quest.ancestor(player)
	local progress = player:getStorageValue(stage)
	if progress == 1 and quest.data(player):get("sent-to-spirit") then
		quest.advance(player, stage, 2)
		return "Stand on our marked stones. Turn from one direction to another fifty times to perform the ritual."
	elseif progress == 2 then
		return string.format("You have taken %d of fifty turns on the marked stones.", quest.data(player):get("dance") or 0)
	elseif progress >= 3 then
		return "The ritual is complete. Break the totem upstairs and face what lurks in the blood."
	end
	return "Speak to Anaztassja before seeking our help."
end

function quest.anaztassja(player, pos, word)
	local progress = player:getStorageValue(stage)
	if progress == 1 then
		quest.data(player):set("sent-to-spirit", true)
		return "Seek the orchish ancestor east of here and ask about the ritual."
	elseif progress == 2 then
		return "The ancestor can tell you how to appease the spirits."
	elseif progress == 3 then
		return "Look for the blood totem on the upper floor. Disturb it to draw the Blind Monstrosity out."
	elseif progress == 4 or (progress == 5 and not quest.data(player):get("passed-guardian") and (quest.data(player):get("guardian-until") or 0) <= os.time()) then
		if word ~= "talismans" and word ~= "yes" then
			return "Bring me 17 norcferatu {talismans}. I can use them to draw the guardian away from the lower passage."
		end
		if not player:removeItem(51487, 17) then
			return "I need 17 norcferatu talismans."
		end
		quest.data(player):set("guardian-until", os.time() + 300)
		quest.advance(player, stage, 5)
		return "You have five minutes to use the green portal below the fortress. Then find the sealed door in the dungeon."
	elseif progress == 5 then
		return "Follow the green portal down from the fortress. The sealed door is on the tenth floor."
	elseif progress == 6 then
		if pos.z == 12 then
			quest.advance(player, stage, 7)
			return "Use the lever in the blood to the east. Gather your party around you if you want to enter together."
		end
		return "Enter the portal south of the sealed door to meet me at the lower ritual chamber."
	elseif progress == 7 then
		return "Use the lever in the blood east of the lower ritual chamber to stop the assault."
	elseif progress == 8 then
		if pos.z == 12 and word == "passage" then
			quest.travel(player, belly)
			return "Follow the pool to the heart."
		elseif pos.z == 14 and (word == "heart" or word == "yes") then
			quest.start(player, "heart", true)
			return "Destroy the heart and get out alive."
		end
		return "I can open a {passage} from the ritual chamber. Meet me by the blood pool and ask about the {heart}."
	elseif progress == 9 then
		if pos.z == 14 and word == "passage" then
			quest.travel(player, depths)
			return "Vladrukh's chamber lies west of my station in the depths."
		elseif pos.z == 15 and (word == "vladrukh" or word == "yes") then
			quest.start(player, "vladrukh", true)
			return "Destroy his essences quickly when he calls them."
		end
		return "Ask for {passage} at the blood pool. In the depths, ask me about {Vladrukh}."
	elseif progress == 10 then
		if not quest.give(player, 51589, "vladrukh-first-kill-catalyst") then
			return "Make room for your catalyst."
		end
		player:addMount("Gloom Maw")
		player:addAchievement("Bat Person")
		quest.advance(player, stage, 11)
		return "The vampire has fallen. I can guide you back to the {fortress} or the lower {dungeon} entrance."
	elseif progress >= 11 then
		if word == "fortress" then
			quest.travel(player, fortress)
		elseif word == "dungeon" then
			quest.travel(player, ritualRoom)
		end
		return "I can guide you back to the {fortress} or the lower {dungeon} entrance."
	end
	return "Seek the ominous bat by the Edron cemetery."
end

quest.fixed(Position(32921, 31413, 1), 842, function(player)
	quest.travel(player, Position(32914, 31439, 6))
end)

quest.step(Position(32912, 31431, 7), 36973, function(player)
	local progress = player:getStorageValue(stage)
	local data = quest.data(player)
	if progress >= 6 or (progress == 5 and (data:get("passed-guardian") or (data:get("guardian-until") or 0) > os.time())) then
		if quest.travel(player, Position(32912, 31430, 8)) then
			data:set("passed-guardian", true)
		end
	else
		player:sendCancelMessage("The blood guardian still patrols below.")
	end
end)

quest.fixed(Position(32882, 31424, 10), 51285, function(player)
	if (player:getStorageValue(stage) >= 6 or quest.data(player):get("passed-guardian")) and quest.travel(player, Position(32882, 31425, 10)) then
		quest.advance(player, stage, 6)
	else
		player:sendCancelMessage("The sealed door holds.")
	end
end)

quest.step(Position(32882, 31439, 10), 36973, function(player)
	if player:getStorageValue(stage) >= 6 then
		quest.travel(player, ritualRoom)
	end
end)
quest.step(Position(32886, 31424, 12), 36973, function(player)
	quest.travel(player, Position(32882, 31438, 10))
end)
quest.step(Position(32955, 31399, 15), 36973, function(player)
	quest.leave(player, "defense")
end)
quest.step(Position(32951, 31510, 14), 36973, function(player)
	if player:getStorageValue(stage) == 8 then
		quest.start(player, "heart", true)
	elseif player:getStorageValue(stage) >= 9 then
		quest.travel(player, depths)
	end
end)
quest.step(Position(32940, 31532, 15), 36973, function(player)
	quest.leave(player, "heart")
end)
quest.step(Position(32956, 31465, 15), 36973, function(player)
	if player:getStorageValue(stage) >= 11 then
		quest.travel(player, ritualRoom)
	else
		quest.travel(player, belly)
	end
end)

local doors = {
	{ pos = Position(32913, 31442, 6), id = 51285, minimum = 1, dx = 0, dy = 1 },
	{ pos = Position(32952, 31417, 6), id = 51287, minimum = 1, dx = 1, dy = 0 },
	{ pos = Position(32909, 31430, 5), id = 51285, minimum = 3, dx = 0, dy = -1 },
}
for _, door in ipairs(doors) do
	quest.fixed(door.pos, door.id, function(player)
		local current = player:getPosition()
		local inside = (current.x - door.pos.x) * door.dx + (current.y - door.pos.y) * door.dy > 0
		if inside or player:getStorageValue(stage) >= door.minimum then
			local direction = inside and -1 or 1
			quest.travel(player, Position(door.pos.x + direction * door.dx, door.pos.y + direction * door.dy, door.pos.z))
		else
			player:sendCancelMessage("The door is sealed.")
		end
	end)
end
