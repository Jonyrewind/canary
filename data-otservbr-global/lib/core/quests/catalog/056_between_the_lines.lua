local storage = Storage.Quest.U15_10.BetweenTheLines
local pages = {
	{ id = 50979, source = "A - dead tree", destination = "A - south tower" },
	{ id = 50980, source = "B - stump", destination = "B - central tower" },
	{ id = 50981, source = "C - mushroom cluster", destination = "C - Edron castle library" },
}

local function missingPages(player)
	local missing = {}
	for _, page in ipairs(pages) do
		if player:getItemCount(page.id) == 0 then
			table.insert(missing, page.source)
		end
	end
	if #missing == 0 then
		return "You have all three pages. Bring them to Wyrdin at the Ivory Towers in Edron before putting them back."
	end
	return "Search the Crumbling Caverns. Use Open on each hiding place.\nStill missing (" .. #missing .. "/3):\n" .. table.concat(missing, "\n")
end

local function restorePages(player)
	local data = SummerQuests.data(player)
	local remaining = {}
	for _, page in ipairs(pages) do
		if not data:get("placed-page-" .. page.id) then
			table.insert(remaining, page.destination)
		end
	end
	if #remaining == 1 then
		return "Both Ivory Towers books are complete. Use page C on the book in the Edron castle library."
	end
	return "Use the pages on their books. Finish both Ivory Towers before the castle.\nStill to place:\n" .. table.concat(remaining, "\n")
end

local function preparation(player)
	local voc = VOCATION.BASE_ID
	local hints = {
		[voc.KNIGHT] = "Use an inkwell on a sword in your backpack.",
		[voc.PALADIN] = "Ask Quentin in the Thais temple for the writings of Getema.",
		[voc.SORCERER] = "Collect a phoenix feather quill below Pydar's bridge in Kazordoon.",
		[voc.DRUID] = "Leave room for two pigments and a bookmark.",
		[voc.MONK] = "Leave room for a dip pen and a bookmark.",
	}
	return hints[player:getVocation():getBaseId()] or "Prepare for the journey."
end

local function bookWorld(player)
	local voc = VOCATION.BASE_ID
	local data = SummerQuests.data(player)
	local vocation = player:getVocation():getBaseId()
	if not data:get("met-quill") then
		return "Your familiar is trapped in the story. Carry Wyrdin's bookmark and open the book in the Edron castle library. Find Quill and ask about your familiar."
	elseif player:getItemCount(51377) == 0 then
		return "Chapter 1 - Get a dip pen from Quill if needed. Use it on an ink stain in the first chapter to fill it."
	elseif not data:get("flower-1") then
		return "Chapter 1 - Use your inked pen on the parchment to draw a torch. Use the painted torch on the first fire flower to descend."
	elseif not data:get("flower-2") then
		local hint = "Use the painted torch on the second fire flower to descend."
		if vocation == voc.PALADIN then
			hint = "Draw a bow and arrows with your pen. Stand on each firing mark and use the bow on its target. " .. hint
		elseif vocation == voc.DRUID then
			hint = "Draw bandages near the deer. Use three painted healing herbs on them, then use the soaked bandages on the deer. " .. hint
		end
		return "Chapter 2 - " .. hint
	elseif not data:get("chapter-four") then
		return "Chapter 3 - Use your inked pen near the paper boat to draw a ticket, then use the boat. Keep your vocation's tool with you."
	end

	if vocation == voc.KNIGHT and (data:get("lion-hydras") or 0) < 30 then
		return "Quill's trial - Hunt Lion Hydras on the paper boat level. Defeated: " .. (data:get("lion-hydras") or 0) .. "/30. Keep your ink-coated sword."
	elseif vocation == voc.PALADIN then
		local hits = 0
		for i = 1, 3 do
			if data:get("target-" .. i) then
				hits = hits + 1
			end
		end
		if hits < 3 or player:getItemCount(51381) == 0 then
			return "Quill's trial - Return to chapter 2 for the painted bow and arrows. Shoot from each matching mark. Targets hit: " .. hits .. "/3."
		end
	elseif vocation == voc.DRUID and player:getItemCount(51623) == 0 then
		return "Quill's trial - Return to chapter 2. Draw bandages near the deer, soak them with three painted healing herbs and treat the deer for a deer fur brush."
	elseif vocation == voc.SORCERER and not data:get("book-seals") then
		return "Quill's trial - Read the book about unsealing painted doors in chapter 4. Keep your phoenix feather quill."
	elseif vocation == voc.MONK and not data:get("book-meditation") then
		return data:get("book-loss") and "Quill's trial - Speak to Death about acceptance." or "Quill's trial - Speak to Death about loss, then acceptance."
	end
	return "Chapter 4 - Carry your trial tool through the portal to begin the fight with Sir Leonard. Defeat him, then use the portal inside his room to reach your familiar."
end

local function rescue(player)
	local data = SummerQuests.data(player)
	if data:get("familiar-freed") then
		return "Your familiar is free! Ask Quill about your familiar. Leave room for your familiar's figurine."
	elseif data:get("familiar-seal") then
		return "The seal is broken. Speak to your familiar before returning to Quill."
	end
	local arrows = player:getVocation():getBaseId() == VOCATION.BASE_ID.PALADIN and " Bring at least three painted arrows." or ""
	return "Sir Leonard has fallen. Return through the chapter 4 portal with your trial tool and open the seal in his chamber." .. arrows .. " Speak to your familiar inside."
end

return {
	name = "Between the Lines",
	startStorageId = storage,
	startStorageValue = 1,
	missions = {
		{
			name = "The Illustrated Book",
			missionId = 11204,
			storageId = storage,
			startValue = 1,
			endValue = 10,
			ignoreendvalue = true,
			states = {
				[1] = "Something escaped from Phillip's illustrated book. Follow the ink trail into the cellar in northern Carlin. Step into the large ink stain and defeat Inkwing.",
				[2] = "Inkwing is dead, but the book is still open. Return to Phillip in Carlin and tell him what happened in the cellar.",
				[3] = "Phillip needs a scholar's help. Travel to the Ivory Towers in Edron and ask Wyrdin about the book before searching the caverns.",
				[4] = missingPages,
				[5] = restorePages,
				[6] = function(player)
					return "The last page swallowed your familiar! " .. preparation(player) .. " Visit Wyrdin at the Ivory Towers for your bookmark."
				end,
				[7] = bookWorld,
				[8] = rescue,
				[9] = "Quill gave you a figurine of your familiar. Return to Wyrdin at the Ivory Towers in Edron with room for a painting.",
				[10] = "Your familiar is home and you earned the Illuminator outfit. Ask Wyrdin about paintings. Defeat their occupants in Liberty Bay, Venore and Yalahar, then ask him about accessories.",
			},
		},
	},
}
