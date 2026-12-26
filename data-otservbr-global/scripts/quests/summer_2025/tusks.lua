local quest = SummerQuests
local stage = quest.tusks
local fortress = Position(32915, 31444, 6)
local ritualRoom = Position(32897, 31423, 12)
local belly = Position(32949, 31512, 14)
local depths = Position(32954, 31464, 15)

quest.fixed(Position(33270, 31788, 7), 30007, function(player)
	quest.travel(player, Position(33270, 31788, 8))
end)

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

function quest.hasSpiritAccess(player)
	local progress = player:getStorageValue(stage)
	return progress >= 2 or (progress == 1 and quest.data(player):get("sent-to-spirit") == true)
end

function quest.ancestor(player)
	local progress = player:getStorageValue(stage)
	if progress == 1 and quest.hasSpiritAccess(player) then
		quest.advance(player, stage, 2)
		return {
			"Long have our bones rested beneath crimson soil, our spirits watching as bloodlines thinned, purpose faded, our legacy defiled and our bloodline corrupted. ...",
			"But now, the red full moon shall rises once more. and with it, the call of the old ways. If you seek our favor, outsiders, you must honor the rites of our kin. ....",
			"Dance for us! Not with feet alone, but with fire in your blood and rhythm in your soul. Step into the circle, feel the pulse of the earth, and sway with the echo of ages past. ...",
			"Only through the Ritual Dance of the Red Moon shall you earn our blessing. Gain our approval! Dance for us!",
		}
	elseif progress == 2 then
		return string.format("You have earned %d of 50 charges in the Ritual Dance of the Red Moon.", quest.data(player):get("dance") or 0)
	elseif progress >= 3 then
		return "The ritual is complete. Break the totem upstairs and face what lurks in the blood."
	end
	return "Speak to Anaztassja before seeking our help."
end

function quest.intoTheGraveCompleted(player)
	return quest.data(player):get("into-the-grave") == true
end

function quest.canEnterBloodbath(player)
	local progress = player:getStorageValue(stage)
	return progress >= 4 or (progress == 3 and quest.data(player):get("bloodbath") == true)
end

local function canEnterBelly(player)
	local progress = player:getStorageValue(stage)
	return progress >= 9 or (progress == 8 and quest.data(player):get("shaman"))
end

function quest.canEnterLair(player)
	local progress = player:getStorageValue(stage)
	return progress >= 10 or (progress == 9 and quest.data(player):get("father-of-vampires") == true)
end

function quest.reportVladrukh(player)
	if player:getStorageValue(stage) ~= 10 then
		return "I can guide you back to the {fortress} or the lower {dungeon} entrance."
	end
	if not player:addMount("Gloom Maw") then
		return "I cannot grant you your mount yet. Please speak to me again."
	end
	if not player:hasAchievement("Bat Person") and not player:addAchievement("Bat Person") then
		return "I cannot record your achievement yet. Please speak to me again."
	end
	quest.advance(player, stage, 11)
	return {
		"The vile pretender is dead. I have to admit, I am .. slightly impressed and though nothing was promised for your assistance, I am even inclined to grant you a reward. ...",
		"As it happens, as you were doing your thing, slaying and rummaging through dead enemies' pockets and remains for scraps, I managed to study the assortment of creatures Vladrukh had assembled here. ...",
	}
end

function quest.anaztassja(player, pos, word)
	local progress = player:getStorageValue(stage)
	if pos.z == 6 and word == "business" and progress == 1 then
		quest.tusksConversation(player, "sent-to-spirit")
		return {
			"The fortress is protected by several powerful wards, some are even dating back to a time where the Norcferatu were common orcs. ...",
			"And that's our inroad to break them. The ancestor spirits of the Norcferatu will not be happy of what has become of their tribe. By gaining their support, we will be able to breach the protective magic. ...",
			"Find the ancestral cave and find a way to communicate the ancestor spirits! I will put a spell on you that will enable you to see them and interact with them. ...",
			"Then convince them to assist us in stopping Vladrukh.",
		}
	end
	if progress == 1 then
		return "Seek the orchish ancestor east of here and ask about the ritual."
	elseif progress == 2 then
		return "The ancestor can tell you how to appease the spirits."
	elseif progress == 3 then
		if pos.z ~= 6 or word ~= "business" then
			return "Return to me outside the fortress and ask about {business}."
		end
		quest.tusksConversation(player, "bloodbath")
		return {
			"You have indeed appeased the spirits of the orcish ancestors. ...",
			"The deeper dungeons of blood tusk keep are warded against unwanted intruders. Only those marked as Vladrukhs kin are allowed to enter. To fool the wards you will have to undergo the baptism of blood. ...",
			"Find Vladruks bloodbath and endure the gruesome bath for long enough, to receive the mark of the vampire. ...",
			"Be warned though, a blind monstrosity will guard the bath. You will either have to be extremely quick or better trick the monster somehow, to enter the chamber.",
		}
	elseif progress == 4 then
		if pos.z ~= 6 or word ~= "business" then
			return "Ask me about {business} outside the fortress."
		end
		quest.tusksConversation(player, "breaking-in")
		return {
			"Ah, good! I can smell the vile orcish blood on you. That primitive, wild smell suits you oddly well. Alas, we have to prepare our next step. ...",
			"You now carry the Norcferatu' mark and the wards are weakened, yet there is still one problem ahead. ...",
			"The shaman summoned some abomination from a realm of blood and gore, to serve as Vladruks guardian. But I devised a plan, how to disable it for a while in a quick, yet somewhat messy way. ...",
			"Acquire some orcish talismans. When you throw them at the ancient summoning portal that the orcish ancestors used in the past, they will summon forth a behemoth that is under their control. ...",
			"Yet they only control its movements but can not see through its eyes. They will sense the magic of orcish talismans though and will be able to follow their trail. ...",
			"Use this to lure the behemoth towards the gate and watch mayhem to break loose. ...",
			"Once done though, you'll have to act quickly and use the unguarded gate to slip to Vladrukhs dungeons. ...",
			"Easy enough, I'd say. So venture forth, brave heroes.",
		}
	elseif progress == 5 then
		return "Follow the green portal down from the fortress. The sealed door is on the tenth floor."
	elseif progress == 6 then
		if pos.z == 10 and word == "step" then
			quest.advance(player, stage, 7)
			return {
				"I will break the final seals that protect the heads of this despicable, orcish cabal. I need you to protect me while I concentrate on the incantation. ...",
				"They will for sure send their minions to destroy us and have them protected with magic of their own. But I have prepared weaponry and powerful magic to help you protecting me. ...",
				"Get the weapons from the chests and step on the magic symbols I prepared to receive the power of the spells that I prepared. ...",
				"Look out for the leaders amongst their ranks. If you kill them you can use my enchantments to empower my spells even more. Use that power to smite our enemies. ...",
				"Ah, and occasionally I might be able to summon a bat to assist you a little.",
			}
		end
		return "Ask me about the next {step} before you enter the portal to the south."
	elseif progress == 7 then
		return "Enter the portal to the south. Line up behind the lever with up to four allies. Protect me until the Monstrosity falls."
	elseif progress == 8 then
		if pos.z == 10 and word == "passage" then
			quest.travel(player, ritualRoom)
			return "Meet me at the blood pool and ask for {passage}."
		end
		if pos.z == 12 and word == "shaman" then
			quest.tusksConversation(player, "shaman")
			return {
				"The shaman is now a monstrosity of mutated flesh. You will have to kill him from the inside! ...",
				"Yes, that means you must be swallowed by him and somehow reach his vile heart and destroy it.",
			}
		end
		return "Ask me about the {shaman} before entering the blood pool to the east."
	elseif progress == 9 then
		if pos.z == 10 and word == "passage" then
			quest.travel(player, ritualRoom)
			return "Speak to me by the blood pool about {Vladrukh}."
		end
		if pos.z == 12 and word == "vladrukh" then
			quest.tusksConversation(player, "father-of-vampires")
			return {
				"Now the time has come, to face Vladrukh. You have proven surprisingly effective. I commend you for your efforts. Now it's time to face the usurper vampire and destroy him once and for all! ...",
				"Enter Vladrukhs blood lair and find a way to defeat him. Be warned that you have to hit quick and hard. Don't give him the time to regenerate or all is lost. Good luck, mortal.",
			}
		end
		return "Ask me about {Vladrukh} at the blood pool, then enter the western chamber."
	elseif progress == 10 then
		return "Report your victory to me at the blood pool."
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

local function machine(player)
	if player:getStorageValue(stage) < 11 then
		quest.warn(player, "Report your victory over Vladrukh to Anaztassja first.")
		return
	end
	quest.travel(player, Position(32914, 31439, 6))
end
quest.fixed(Position(32921, 31413, 1), 842, machine)
quest.fixed(Position(32922, 31413, 1), 843, machine)

quest.step(Position(32882, 31439, 10), 36973, function(player, previous)
	if player:getPosition() ~= Position(32882, 31439, 10) then
		return
	end
	if player:getStorageValue(stage) >= 7 then
		quest.travel(player, Position(32954, 31429, 15))
	else
		quest.warn(player, "Ask Anaztassja about the next step.")
		quest.travel(player, previous)
	end
end)
quest.step(Position(32956, 31430, 15), 36973, function(player)
	if player:getPosition() == Position(32956, 31430, 15) then
		quest.travel(player, Position(32881, 31437, 10))
	end
end)
quest.step(Position(32886, 31424, 12), 36973, function(player, previous)
	if player:getPosition() ~= Position(32886, 31424, 12) then
		return
	end
	if not quest.canEnterLair(player) or not quest.travel(player, depths) then
		quest.travel(player, previous)
	end
end)
quest.step(Position(32955, 31399, 15), 36973, function(player)
	if player:getPosition() == Position(32955, 31399, 15) then
		quest.leave(player, "defense")
	end
end)
quest.step(Position(32911, 31423, 12), 49426, function(player, previous)
	if player:getPosition() ~= Position(32911, 31423, 12) then
		return
	end
	if canEnterBelly(player) then
		if not quest.travel(player, belly) then
			quest.travel(player, previous)
		end
	else
		quest.warn(player, "Ask Anaztassja about the shaman first.")
		quest.travel(player, previous)
	end
end)
quest.step(Position(32951, 31510, 14), 36973, function(player)
	if player:getPosition() == Position(32951, 31510, 14) then
		quest.travel(player, Position(32908, 31422, 12))
	end
end)
quest.step(Position(32940, 31532, 15), 36973, function(player)
	if player:getPosition() == Position(32940, 31532, 15) then
		quest.leave(player, "heart")
	end
end)
quest.step(Position(32956, 31465, 15), 36973, function(player)
	if player:getPosition() == Position(32956, 31465, 15) then
		quest.travel(player, Position(32889, 31423, 12))
	end
end)

local doors = {
	{
		pos = Position(32882, 31424, 10),
		id = 51285,
		dx = 0,
		dy = 1,
		canEnter = function(player)
			return player:getStorageValue(stage) >= 5 or quest.data(player):get("passed-guardian")
		end,
		advance = 6,
	},
	{ pos = Position(32904, 31424, 12), id = 51287, canEnter = canEnterBelly, dx = 1, dy = 0 },
	{ pos = Position(32894, 31416, 11), id = 51285, minimum = 8, dx = 0, dy = -1 },
	{ pos = Position(32892, 31424, 12), id = 51287, canEnter = quest.canEnterLair, dx = -1, dy = 0 },
	{ pos = Position(32913, 31442, 6), id = 51285, minimum = 1, dx = 0, dy = 1 },
	{ pos = Position(32952, 31417, 6), id = 51287, canEnter = quest.hasSpiritAccess, dx = 1, dy = 0 },
	{
		pos = Position(32909, 31430, 5),
		id = 51285,
		canEnter = function(player)
			return quest.canEnterBloodbath(player)
		end,
		dx = 0,
		dy = -1,
	},
}
for _, door in ipairs(doors) do
	local openId = door.id + 1
	local function inside(pos)
		return (pos.x - door.pos.x) * door.dx + (pos.y - door.pos.y) * door.dy > 0
	end

	local function allowed(player, from)
		return inside(from) or (door.minimum and player:getStorageValue(stage) >= door.minimum) or (door.canEnter and door.canEnter(player))
	end

	local function close()
		local tile = Tile(door.pos)
		local opened = quest.at(door.pos, openId)
		if opened and tile:getCreatureCount() == 0 then
			opened:transform(door.id)
		end
	end

	local action = Action()
	function action.onUse(player, item, from)
		if from ~= door.pos then
			return false
		end
		local closed = quest.at(door.pos, door.id)
		if not closed and not quest.at(door.pos, openId) then
			return false
		end
		if not allowed(player, player:getPosition()) then
			quest.warn(player, "The door is sealed.")
		elseif closed then
			if closed:transform(openId) then
				door.pos:sendSingleSoundEffect(SOUND_EFFECT_TYPE_ACTION_OPEN_DOOR)
				if not player:teleportTo(door.pos, true) then
					close()
					quest.warn(player, RETURNVALUE_NOTPOSSIBLE)
				end
			end
		else
			close()
		end
		return true
	end
	action:position(door.pos)
	action:register()

	local enter = MoveEvent()
	function enter.onStepIn(creature, item, pos, previous)
		if not creature:isPlayer() or creature:getPosition() ~= door.pos or not quest.at(door.pos, openId) then
			return true
		end
		if not allowed(creature, previous) then
			creature:teleportTo(previous, true)
			quest.warn(creature, "The door is sealed.")
			return false
		end
		if door.advance and not inside(previous) then
			quest.advance(creature, stage, door.advance)
		end
		return true
	end
	enter:type("stepin")
	enter:position(door.pos)
	enter:register()

	local leave = MoveEvent()
	function leave.onStepOut()
		close()
		return true
	end
	leave:type("stepout")
	leave:position(door.pos)
	leave:register()
end
