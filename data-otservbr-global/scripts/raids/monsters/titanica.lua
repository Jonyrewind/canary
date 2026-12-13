local zone = Zone("titanica")
local positions = {
	Position(32182, 32937, 9),
	Position(32107, 32787, 12),
	Position(32096, 32738, 12),
	Position(33556, 31788, 14),
	Position(33502, 31629, 15),
}

for _, position in ipairs(positions) do
	zone:addArea(position, position)
end

local raid = Raid("titanica", {
	zone = zone,
	timeToSpawnMonsters = "10s",
})

raid:addSpawnMonsters({ name = "Crustacea Gigantica", amount = 1 }):autoAdvance("24h")
raid:register()
