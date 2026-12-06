local BESIDE_DISTANCE = 5
local FAR_DISTANCE = 101
local VERY_FAR_DISTANCE = 275
local MIN_TOWN_DISTANCE_GAIN = 50

local nonTravelTowns = {
	["dawnport tutorial"] = true,
	["event room"] = true,
	["tps room"] = true,
}

local function getDirection(dx, dy)
	local tangent = dx ~= 0 and dy / dx or 10
	if math.abs(tangent) < 0.4142 then
		return dx > 0 and "west" or "east"
	end
	if math.abs(tangent) < 2.4142 then
		if tangent > 0 then
			return dy > 0 and "north-west" or "south-east"
		end
		return dx > 0 and "south-west" or "north-east"
	end
	return dy > 0 and "north" or "south"
end

local function getTravelTown(target, casterDistance)
	local maxTownDistance = math.min(FAR_DISTANCE - 1, casterDistance - MIN_TOWN_DISTANCE_GAIN)
	local bestDistance = math.huge
	local bestTown
	for _, town in ipairs(Game.getTowns()) do
		local name = town:getName()
		if name ~= "" and not nonTravelTowns[name:lower()] then
			local temple = town:getTemplePosition()
			local distance = math.max(math.abs(temple.x - target.x), math.abs(temple.y - target.y))
			if distance <= maxTownDistance and distance < bestDistance then
				bestDistance = distance
				bestTown = name
			end
		end
	end
	return bestTown
end

TrackingSpells = {}

function TrackingSpells.describe(caster, target)
	local dx, dy = caster.x - target.x, caster.y - target.y
	local distance = math.max(math.abs(dx), math.abs(dy))
	if distance < BESIDE_DISTANCE then
		if target.z > caster.z then
			return "is below you."
		elseif target.z < caster.z then
			return "is above you."
		end
		return "is standing next to you."
	end

	local direction = getDirection(dx, dy)
	if distance < FAR_DISTANCE then
		if target.z > caster.z then
			return "is on a lower level to the " .. direction .. "."
		elseif target.z < caster.z then
			return "is on a higher level to the " .. direction .. "."
		end
		return "is to the " .. direction .. "."
	end

	local message = (distance < VERY_FAR_DISTANCE and "is far to the " or "is very far to the ") .. direction .. "."
	local town = getTravelTown(target, distance)
	if town then
		message = message .. " Try casting again from the " .. town .. " area."
	end
	return message
end
