local monsters = {}
setmetatable(_G, {
	__index = function(_, key)
		if key:match("^[A-Z_0-9]+$") then
			return key
		end
	end,
})
Game = {
	createMonsterType = function(name)
		return {
			register = function(_, monster)
				assert(not monsters[name], name)
				monsters[name] = monster
			end,
		}
	end,
}
for _, script in ipairs({ "book_world_hunters", "summer_hunters", "summer_2025_encounters", "winter_2025" }) do
	dofile("data-otservbr-global/monster/quests/" .. script .. ".lua")
end
for _, script in ipairs({
	"reptiles/lizard_henchman",
	"reptiles/lizard_magician",
	"reptiles/lizard_swordmaster",
	"reptiles/lizard_executioner",
	"reptiles/lizard_commander",
	"humans/pirate_navigator",
	"humans/pirate_gunner",
	"humans/pirate_cook",
	"humans/pirate_quartermaster",
	"humans/sea_captain",
	"elementals/infernoid_blob",
	"mammals/infernoid_hound",
	"elementals/infernoid_soul",
	"elementals/infernoid_spiritual",
	"bosses/herald_of_fire",
}) do
	dofile("data-otservbr-global/monster/" .. script .. ".lua")
end

local expected = {
	["Pirate Quartermaster"] = { 53103, 53116, 53117, 53118 },
	["Lizard Commander"] = { 53090, 53089, 53088, 53087 },
	["Lizard Executioner"] = { 53094, 53091, 53092, 53093 },
	["Lizard Swordmaster"] = { 53086, 53085, 53084, 53083 },
	["Lizard Magician"] = { 53082, 53081, 53080, 53079 },
	["Lizard Henchman"] = { 53078, 53077, 53076, 53075 },
	["Pirate Navigator"] = { 53099, 53098, 53104, 53109 },
	["Pirate Gunner"] = { 53100, 53110, 53111, 53112 },
	["Pirate Cook"] = { 53101, 53113, 53114, 53115 },
	["Sea Captain"] = { 53102, 53119, 53120, 53121 },
	["Infernoid Blob"] = { 8136, 8141 },
	["Infernoid Hound"] = { 53105, 53122, 53123, 53124 },
	["Infernoid Soul"] = { 53106, 53125, 53126, 53127 },
	["Infernoid Spiritual"] = { 53107, 53128, 53129, 53130 },
	["Herald of Fire"] = { 53108, 53131 },
	["Tropical Desolator"] = { 42061, 42060, 42059, 42058 },
	["Blight Mariner"] = { 31599, 31598, 31597, 31596 },
	["Wrathful Archivist"] = { 18041, 18038, 18039, 18040 },
	["Crusader"] = { 51497, 51496, 51495, 51494 },
	["Headwalker"] = { 51552, 51551, 51550, 51549 },
	["Bluebeak"] = { 51505, 51504, 51503, 51502 },
	["Dworc Shadowstalker"] = { 51537, 51540, 51541, 51542 },
	["Lion Hydra"] = { 51564, 51563, 51562, 51561 },
	["Orclops Bloodbreaker"] = { 51538, 51543, 51544, 51545 },
	["Gloom Maw"] = { 51584, 51585, 51586, 51587 },
	["Norcferatu Nightweaver"] = { 51529, 51530, 51531, 51532 },
	["Norcferatu Heartless"] = { 51533, 51534, 51535, 51536 },
	["Varg"] = { 51539, 51546, 51547, 51548 },
	["Cinder Wyrmling"] = { 51509, 51508, 51507, 51506 },
	["Shell Drake"] = { 51556, 51555, 51554, 51553 },
	["Bramble Wyrmling"] = { 51501, 51500, 51499, 51498 },
	["Hawk Hopper"] = { 51560, 51559, 51558, 51557 },
	["Raubritter Skirmisher"] = { 52684, 52683, 52682, 52681 },
	["Raubritter Marksman"] = { 52688, 52687, 52686, 52685 },
	["Raubritter Chastener"] = { 52692, 52691, 52690, 52689 },
	["Cyclursus"] = { 52551, 52550, 52549, 52548 },
	["Crypt Fiend"] = { 52555, 52554, 52553, 52552 },
	["Walking Dread"] = { 52559, 52558, 52557, 52556 },
	["Crypt Construct"] = { 52563, 52562, 52561, 52560 },
	["Bone Bear"] = { 52567, 52566, 52565, 52564 },
	["Haunted Hunter"] = { 52571, 52570, 52569, 52568 },
	["Creepy Crawler"] = { 52575, 52574, 52573, 52572 },
	["Night Harpy"] = { 52680, 52679, 52678, 52677 },
	["Court Warlock"] = { 52696, 52695, 52694, 52693 },
	["The Gravedigger"] = { 52344, 52345, 52346, 52347 },
	["Ice Horror"] = { 52721, 52722, 52723, 52724 },
	["Stag"] = { 52841, 52840, 52839, 52838 },
	["Imperial"] = { 52845, 52844, 52843, 52842 },
	["Michael the Stalwart"] = { 52849, 52848, 52847, 52846 },
	["Adlerauge"] = { 52853, 52852, 52851, 52850 },
	["Clavius"] = { 52857, 52856, 52855, 52854 },
	["Overseer Osverger"] = { 52861, 52860, 52859, 52858 },
}

local file = assert(io.open("data/items/items.xml", "r"))
local xml = file:read("*a"):gsub("<!%-%-.-%-%->", "")
file:close()

local function itemIdAttribute(tag, name)
	local _, id = tag:match("%s" .. name .. "%s*=%s*(['\"])(%d+)%1")
	return tonumber(id)
end

local items = {}
for tag, bodyStart in xml:gmatch("(<item%s+[^>]*>)()") do
	local id = itemIdAttribute(tag, "id")
	local firstId = id or itemIdAttribute(tag, "fromid")
	local lastId = id or itemIdAttribute(tag, "toid")
	assert(firstId and lastId and firstId <= lastId and lastId <= 65535, "invalid item ID or range: " .. tag)

	local body = ""
	if tag:sub(-2) ~= "/>" then
		local bodyEnd = assert(xml:find("</item>", bodyStart, true))
		body = xml:sub(bodyStart, bodyEnd - 1)
	end
	for coveredId = firstId, lastId do
		assert(items[coveredId] == nil, "duplicate items.xml override for item ID " .. coveredId)
		items[coveredId] = body
	end
end

for name, chain in pairs(expected) do
	local monster = assert(monsters[name], name)
	assert(monster.corpse == chain[1], "wrong fresh corpse: " .. name)
	for stage, id in ipairs(chain) do
		local item = assert(items[id], "missing corpse item: " .. id)
		local duration = tonumber(item:match('key="duration" value="(%d+)"'))
		assert(duration and duration > 0, "missing corpse decay duration: " .. id)
		assert(tonumber(item:match('key="decayTo" value="(%d+)"')) == (chain[stage + 1] or 0), "wrong corpse decay target: " .. id)
		if stage == 1 then
			assert(item:lower():find('key="containersize"', 1, true), "corpse cannot hold loot: " .. id)
		end
	end
end

-- Encounter objects and phase actors use scripted deaths.
assert(monsters["Bright Crystal"].corpse == 0)
assert(monsters["Yorik Youngbook"].corpse == 0)
print("Monster corpse catalog passed")
