/**
 * Canary - A free and open-source MMORPG server emulator
 * Copyright (©) 2019–present OpenTibiaBR <opentibiabr@outlook.com>
 * Repository: https://github.com/opentibiabr/canary
 * License: https://github.com/opentibiabr/canary/blob/main/LICENSE
 * Contributors: https://github.com/opentibiabr/canary/graphs/contributors
 * Website: https://docs.opentibiabr.com/
 */

// Player.hpp already includes the cylopedia
#include "creatures/players/player.hpp"

#include "database/databasetasks.hpp"
#include "enums/player_blessings.hpp"
#include "enums/player_cyclopedia.hpp"
#include "game/game.hpp"
#include "kv/kv.hpp"
#include "database/database.hpp"
#include "game/cyclopedia_storage.hpp"
#include "items/tile.hpp"
#include "server/network/protocol/protocolgame.hpp"
#include "utils/tools.hpp"
#ifndef USE_PRECOMPILED_HEADERS
	#include <charconv>
	#include <nlohmann/json.hpp>
	#include <algorithm>
	#include <chrono>
	#include <deque>
	#include <set>
	#include <fstream>
	#include <ranges>
	#include <unordered_map>
	#include <unordered_set>
#endif

PlayerCyclopedia::PlayerCyclopedia(Player &player) :
	m_player(player) { }

namespace {
	// Only these subareas count towards the quest. The client also lists event and travel zones.
	struct MeasuringArea {
		uint16_t achievement;
		std::vector<uint16_t> subareas;
	};

	const std::map<uint16_t, MeasuringArea> &measuringAreas() {
		static const std::map<uint16_t, MeasuringArea> areas {
			{ 1, { 447, { 53, 54, 55, 273 } } }, // Ab'Dendriel
			{ 2, { 455, { 81, 84, 85, 184, 297, 354 } } }, // Southern Darama
			{ 3, { 448, { 38, 39, 40, 43, 271, 279, 280, 281, 288 } } }, // Carlin
			{ 4, { 456, { 64, 66, 68, 217, 296 } } }, // Northern Darama
			{ 7, { 449, { 57, 58, 59, 60, 61, 63, 242, 243, 274, 275, 286, 504 } } }, // Edron
			{ 8, { 461, { 125, 141, 142, 143, 144, 145, 148, 149, 150, 151, 152, 319 } } }, // Zao
			{ 9, { 454, { 308, 314, 498 } } }, // Feyrist
			{ 11, { 462, { 167, 168, 302 } } }, // Quirefang
			{ 14, { 450, { 45, 46, 47, 49, 50, 106, 192, 272 } } }, // Kazordoon
			{ 16, { 453, { 254, 256, 303, 313 } } }, // Krailos
			{ 17, { 459, { 94, 95, 96, 97, 98, 99, 100, 101, 102, 228, 282, 283, 284, 285, 312, 391 } } }, // Vandura
			{ 19, { 457, { 86, 87, 90, 92, 107, 235, 238, 309, 475 } } }, // Tiquanda
			{ 20, { 463, { 208, 209, 210, 213, 214, 301 } } }, // Oramond
			{ 22, { 464, { 195, 198, 200, 445, 516, 518, 519 } } }, // Roshamuul
			{ 23, { 460, { 109, 110, 111, 112, 113, 114, 116, 117, 287, 289, 290, 298 } } }, // Hrodmir
			{ 24, { 451, { 28, 29, 33, 34, 35, 295, 526, 528 } } }, // Thais
			{ 25, { 452, { 69, 70, 71, 72, 73, 74, 75, 76, 77, 78, 104, 239, 276 } } }, // Venore
			{ 27, { 458, { 127, 128, 129, 130, 131, 132, 133, 134, 135, 136, 138, 299 } } }, // Yalahar
			{ 355, { 494, { 356, 357, 360, 361, 362, 365, 394, 397 } } }, // Kilmaresh
			{ 434, { 537, { 437, 438, 439, 440, 441, 442, 443, 444 } } }, // Marapur
		};
		return areas;
	}

	struct DiscoveryRegion {
		uint16_t id;
		std::string name;
		std::vector<uint16_t> children;
		std::map<uint32_t, std::vector<std::pair<uint16_t, uint16_t>>> rows;
		// Surface masks also describe buildings above ground; underground masks stay floor-specific.
		static uint32_t rowKey(const Position &position) {
			const auto floor = position.z < 7 ? 7 : position.z;
			return (static_cast<uint32_t>(floor) << 16) | position.y;
		}
		bool contains(const Position &position) const {
			const auto row = rows.find(rowKey(position));
			return row != rows.end() && std::ranges::any_of(row->second, [&](const auto &run) { return position.x >= run.first && position.x <= run.second; });
		}
	};
	const std::map<uint16_t, DiscoveryRegion> &discoveryRegions() {
		// Immutable values only, no gameplay owners or lifetime-sensitive handles.
		static const auto regions = [] {
			std::map<uint16_t, DiscoveryRegion> result;
			try {
				std::ifstream input("data/XML/cyclopedia-discovery-areas.json");
				nlohmann::json document;
				input >> document;
				if (document.at("areas").size() > 512) {
					return result;
				}
				for (const auto &area : document.at("areas")) {
					const auto id = area.at("id").get<uint16_t>();
					DiscoveryRegion region { id, area.at("name").get<std::string>(), area.at("children").get<std::vector<uint16_t>>(), {} };
					for (const auto &run : area.at("runs")) {
						const auto z = run.at(0).get<uint32_t>();
						const auto y = run.at(1).get<uint32_t>();
						const auto x1 = run.at(2).get<uint32_t>();
						const auto x2 = run.at(3).get<uint32_t>();
						if (z > 15 || y > UINT16_MAX || x2 > UINT16_MAX || x1 > x2) {
							return std::map<uint16_t, DiscoveryRegion> {};
						}
						region.rows[(z << 16) | y].emplace_back(static_cast<uint16_t>(x1), static_cast<uint16_t>(x2));
					}
					result.emplace(id, std::move(region));
				}
			} catch (const std::exception &error) {
				g_logger().error("[CyclopediaDiscovery] Invalid catalog: {}", error.what());
				result.clear();
			}
			return result;
		}();
		return regions;
	}
	// Runs on every step, so the subareas are indexed by row. The lowest id wins, as in the catalog order.
	uint16_t findDiscoveryRegion(const Position &position) {
		struct Run {
			uint16_t area;
			uint16_t first;
			uint16_t last;
		};
		static const auto index = [] {
			std::unordered_map<uint32_t, std::vector<Run>> result;
			for (const auto &[id, region] : discoveryRegions()) {
				for (const auto &[key, runs] : region.rows) {
					for (const auto &[first, last] : runs) {
						result[key].push_back({ id, first, last });
					}
				}
			}
			return result;
		}();
		const auto row = index.find(DiscoveryRegion::rowKey(position));
		if (row == index.end()) {
			return 0;
		}
		const auto run = std::ranges::find_if(row->second, [&](const Run &entry) { return position.x >= entry.first && position.x <= entry.last; });
		return run == row->second.end() ? 0 : run->area;
	}
	uint64_t discoveryNow() {
		return static_cast<uint64_t>(std::chrono::duration_cast<std::chrono::milliseconds>(std::chrono::steady_clock::now().time_since_epoch()).count());
	}
	uint32_t discoveryDistance(const Position &left, const Position &right) {
		if (left.z != right.z) {
			return UINT32_MAX;
		}
		return static_cast<uint32_t>(std::max(std::abs(static_cast<int>(left.x) - right.x), std::abs(static_cast<int>(left.y) - right.y)));
	}
}

bool PlayerCyclopedia::loadDiscovery() {
	if (discoveryLoaded) {
		return true;
	}
	const auto now = discoveryNow();
	if (now < discoveryRetryAfter || discoveryRegions().empty()) {
		return false;
	}
	discoveryRetryAfter = now + 30000;
	const auto owner = g_database().storeQuery(fmt::format("SELECT `id` FROM `players` WHERE `id`={} AND `account_id`={}", m_player.getGUID(), m_player.getAccountId()));
	const auto key = CyclopediaStorage::discoveryKey(m_player.getGUID());
	if (!owner || !CyclopediaStorage::initialize(key, R"({"version":1,"active":0,"areas":{}})")) {
		return false;
	}
	const auto stored = CyclopediaStorage::read(key);
	const auto doc = stored ? nlohmann::json::parse(*stored, nullptr, false) : nlohmann::json();
	if (!doc.is_object() || !doc.contains("version") || doc["version"] != 1
	    || !doc.contains("active") || !doc["active"].is_number_unsigned() || doc["active"].get<uint64_t>() > UINT16_MAX
	    || !doc.contains("areas") || !doc["areas"].is_object() || doc["areas"].size() > 512) {
		return false;
	}
	std::map<uint16_t, std::vector<DiscoveryPoint>> restored;
	for (const auto &[areaKey, points] : doc["areas"].items()) {
		uint16_t id = 0;
		const auto [end, error] = std::from_chars(areaKey.data(), areaKey.data() + areaKey.size(), id);
		const auto area = discoveryRegions().find(id);
		if (error != std::errc() || end != areaKey.data() + areaKey.size() || std::to_string(id) != areaKey
		    || area == discoveryRegions().end() || !points.is_array() || points.size() != discoveryPointCount) {
			return false;
		}
		std::set<Position> positions;
		for (const auto &value : points) {
			if (!value.is_array() || value.size() != 4 || !std::ranges::all_of(value, [](const auto &field) { return field.is_number_unsigned(); })) {
				return false;
			}
			const auto x = value[0].get<uint64_t>(), y = value[1].get<uint64_t>(), z = value[2].get<uint64_t>(), state = value[3].get<uint64_t>();
			if (x > UINT16_MAX || y > UINT16_MAX || z > 15 || state > 2) {
				return false;
			}
			const Position pos(static_cast<uint16_t>(x), static_cast<uint16_t>(y), static_cast<uint8_t>(z));
			if (!area->second.contains(pos) || !positions.insert(pos).second) {
				return false;
			}
			restored[id].push_back({ pos, static_cast<uint8_t>(state) });
		}
	}
	const auto active = doc["active"].get<uint16_t>();
	if (active != 0 && !restored.contains(active)) {
		return false;
	}
	discoveryState = std::move(restored);
	discoveryActive = active;
	discoverySnapshot = *stored;
	discoveryLoaded = true;
	updateMeasuringTibia(true);
	return true;
}

void PlayerCyclopedia::updateMeasuringTibia(bool restoring) {
	if (discoveryState.empty()) {
		return;
	}
	// Mirror saved discovery into Storage.Quest.U11_80.MeasuringTibia for the quest log and Charos.
	constexpr uint32_t pointStorage = 46101;
	const auto reached = std::ranges::count_if(discoveryPoints(discoveryActive), [](const auto &point) { return point.state == 2; });
	if (m_player.getStorageValue(pointStorage) != reached) {
		m_player.addStorageValue(pointStorage, static_cast<int32_t>(reached));
	}
	if (!restoring && reached != discoveryPointCount && m_player.getStorageValue(discoveredAreasStorage) >= 0) {
		return;
	}

	int32_t completed = 0;
	for (const auto &[id, area] : measuringAreas()) {
		const bool complete = std::ranges::all_of(area.subareas, [this](uint16_t subarea) {
			const auto &points = discoveryPoints(subarea);
			return points.size() == discoveryPointCount && std::ranges::all_of(points, [](const auto &point) { return point.state == 2; });
		});
		if (complete) {
			++completed;
			if (!m_player.achiev().isUnlocked(area.achievement)) {
				m_player.achiev().add(area.achievement);
			}
		}
	}
	const auto previous = m_player.getStorageValue(discoveredAreasStorage);
	if (previous != completed) {
		m_player.addStorageValue(discoveredAreasStorage, completed);
		if (previous < 10 && completed >= 10) {
			m_player.sendTextMessage(MESSAGE_EVENT_ADVANCE, "Awesome! You have already discovered 10 areas completely! Go and find Charos. He might have a little reward for such an ambitious discoverer like you.");
		}
		m_player.title().checkAndUpdateNewTitles();
	}
}

bool PlayerCyclopedia::saveDiscovery(uint16_t area, const std::vector<DiscoveryPoint> &points) {
	auto doc = nlohmann::json::parse(discoverySnapshot, nullptr, false);
	if (!doc.is_object()) {
		return false;
	}
	auto &serialized = doc["areas"][std::to_string(area)];
	serialized = nlohmann::json::array();
	for (const auto &point : points) {
		serialized.push_back({ point.position.x, point.position.y, point.position.z, point.state });
	}
	doc["active"] = area;
	const auto updated = doc.dump();
	const auto key = CyclopediaStorage::discoveryKey(m_player.getGUID());
	auto &db = g_database();
	const bool committed = DBTransaction::executeWithinTransactionRollbackOnFailure([&] {
		const auto owner = db.storeQuery(fmt::format("SELECT `id` FROM `players` WHERE `id`={} AND `account_id`={} FOR UPDATE", m_player.getGUID(), m_player.getAccountId()));
		const auto previous = CyclopediaStorage::read(key, true);
		return owner && previous && *previous == discoverySnapshot && CyclopediaStorage::write(key, updated);
	});
	if (committed) {
		discoverySnapshot = updated;
	}
	return committed;
}

std::string PlayerCyclopedia::startDiscovery(uint16_t subarea) {
	if (!loadDiscovery() || m_player.isRemoved()) {
		return "Discovery is temporarily unavailable.";
	}
	const auto now = discoveryNow();
	if (now < discoveryNextReset) {
		return "Please wait before starting discovery again.";
	}
	discoveryNextReset = now + 2000;
	const auto area = discoveryRegions().find(subarea);
	if (area == discoveryRegions().end() || area->second.rows.empty()) {
		return "This subarea is not available for discovery.";
	}
	if (const auto previous = discoveryState.find(subarea); previous != discoveryState.end()
	    && std::ranges::all_of(previous->second, [](const auto &point) { return point.state == 2; })) {
		return "You have already completed this subarea.";
	}
	const auto origin = m_player.getPosition();
	if (!area->second.contains(origin)) {
		return "Stand inside the selected subarea before starting discovery.";
	}
	return generateDiscovery(subarea);
}

std::string PlayerCyclopedia::generateDiscovery(uint16_t subarea) {
	const auto area = discoveryRegions().find(subarea);
	const auto origin = m_player.getPosition();
	auto &game = g_game();
	size_t remainingVisits = 32768;
	const auto generate = [&](Position floorOrigin) {
		const auto isWalkable = [&](const Position &position) {
			const auto tile = game.map.getTile(position);
			return area->second.contains(position) && tile && tile->getGround() && !tile->getHouse() && !tile->isMovableBlocking() && !tile->hasFlag(TILESTATE_FLOORCHANGE | TILESTATE_TELEPORT);
		};
		if (!isWalkable(floorOrigin)) {
			return std::vector<DiscoveryPoint> {};
		}
		std::deque<Position> queue { floorOrigin };
		std::unordered_set<uint32_t> visited { (static_cast<uint32_t>(floorOrigin.x) << 16) | floorOrigin.y };
		std::vector<Position> candidates;
		while (!queue.empty() && remainingVisits != 0) {
			const auto position = queue.front();
			queue.pop_front();
			// A new point must be outside the one-tile collection radius.
			if (discoveryDistance(position, floorOrigin) > 1) {
				candidates.push_back(position);
			}
			for (const auto &[dx, dy] : { std::pair { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) {
				if (remainingVisits == 0) {
					break;
				}
				const int x = position.x + dx, y = position.y + dy;
				if (x < 0 || y < 0 || x > UINT16_MAX || y > UINT16_MAX) {
					continue;
				}
				const auto key = (static_cast<uint32_t>(x) << 16) | y;
				if (visited.contains(key)) {
					continue;
				}
				visited.insert(key);
				--remainingVisits;
				const Position next(static_cast<uint16_t>(x), static_cast<uint16_t>(y), floorOrigin.z);
				if (!area->second.contains(next)) {
					continue;
				}
				if (isWalkable(next)) {
					queue.push_back(next);
				}
			}
		}
		std::vector<DiscoveryPoint> points;
		std::ranges::shuffle(candidates, getRandomGenerator());
		// Prefer eight tiles of separation. Small subareas such as Moonfall still need five distinct points.
		for (const uint32_t spacing : { 8, 4, 2, 1 }) {
			for (const auto &position : candidates) {
				if (discoveryDistance(position, floorOrigin) >= spacing && std::ranges::all_of(points, [&](const auto &point) { return discoveryDistance(point.position, position) >= spacing; })) {
					points.push_back({ position, 0 });
					if (points.size() == discoveryPointCount) {
						return points;
					}
				}
			}
		}
		return points;
	};
	// Seed only the player's actual connected floor; coordinates on another
	// floor do not prove a walkable connection through stairs or floor changes.
	auto points = generate(origin);
	if (points.size() != discoveryPointCount) {
		return "Not enough reachable points in this subarea on your current floor. No exploration was reset.";
	}
	if (!saveDiscovery(subarea, points)) {
		return "Could not save discovery. Your previous exploration was preserved.";
	}
	removeDiscoveryEffects();
	discoveryState[subarea] = std::move(points);
	discoveryActive = subarea;
	updateMeasuringTibia();
	discoveryNextEffects = 0;
	sendDiscoveryEffects();
	g_logger().info(fmt::format("[CyclopediaDiscovery] player={} subarea={} points=5", m_player.getGUID(), subarea));
	return "";
}

void PlayerCyclopedia::removeDiscoveryEffects() const {
	for (const auto &point : discoveryPoints(discoveryActive)) {
		if (point.state != 2 && discoveryDistance(point.position, m_player.getPosition()) <= 7) {
			m_player.removeMagicEffect(point.position, CONST_ME_PINK_VORTEX);
		}
	}
}

// The 15.32 client has no button to start a discovery: a subarea becomes active when the player walks in.
bool PlayerCyclopedia::activateDiscovery(uint16_t area) {
	if (area == 0 || area == discoveryActive) {
		return false;
	}

	if (const auto points = discoveryState.find(area); points != discoveryState.end()) {
		if (std::ranges::all_of(points->second, [](const auto &point) { return point.state == 2; })) {
			return false;
		}
		removeDiscoveryEffects();
		// The next progress in this subarea stores it as the active one.
		discoveryActive = area;
		updateMeasuringTibia();
		discoveryNextEffects = 0;
		return true;
	}

	// The search for points walks many tiles and saves, so it does not run on every step.
	const auto now = discoveryNow();
	if (now < discoveryNextGeneration) {
		return false;
	}
	const bool generated = generateDiscovery(area).empty();
	discoveryNextGeneration = now + (generated ? 2000 : 10000);
	return generated;
}

void PlayerCyclopedia::onDiscoveryMove(bool teleport) {
	const auto client = m_player.getClient();
	if (!client || !client->supportsCyclopediaMap() || !loadDiscovery() || m_player.isRemoved()) {
		return;
	}
	const auto area = currentDiscoveryArea();
	bool changed = !teleport && activateDiscovery(area);
	if (!teleport && discoveryActive != 0 && discoveryNow() >= discoveryNextWrite) {
		auto points = discoveryState.at(discoveryActive);
		bool progressed = false;
		const auto previousReached = std::ranges::count_if(points, [](const auto &point) { return point.state == 2; });
		for (auto &point : points) {
			const auto distance = discoveryDistance(point.position, m_player.getPosition());
			const uint8_t state = distance <= 1 ? 2 : distance <= 7 ? 1
																	: 0;
			if (state > point.state) {
				point.state = state;
				progressed = true;
			}
		}
		if (progressed) {
			if (saveDiscovery(discoveryActive, points)) {
				const auto &previous = discoveryState.at(discoveryActive);
				for (size_t i = 0; i < points.size(); ++i) {
					if (points[i].state == 2 && previous[i].state != 2) {
						m_player.removeMagicEffect(points[i].position, CONST_ME_PINK_VORTEX);
						m_player.sendMagicEffect(points[i].position, CONST_ME_PINK_BEAM);
					}
				}
				const auto reached = std::ranges::count_if(points, [](const auto &point) { return point.state == 2; });
				if (reached > previousReached) {
					m_player.sendTextMessage(MESSAGE_EVENT_ADVANCE, "Well done! You discovered a point of interest!");
					if (static_cast<size_t>(reached) == points.size()) {
						m_player.sendTextMessage(MESSAGE_EVENT_ADVANCE, fmt::format("Congratulations! You discovered subarea {} completely!", discoveryRegions().at(discoveryActive).name));
					}
				}
				discoveryState[discoveryActive] = std::move(points);
				if (reached > previousReached) {
					updateMeasuringTibia();
				}
				changed = true;
			} else {
				discoveryNextWrite = discoveryNow() + 3000;
			}
		}
	}
	if (area != discoveryLastArea) {
		const auto previous = discoveryRegions().find(discoveryLastArea);
		if (previous != discoveryRegions().end()) {
			const auto points = discoveryState.find(discoveryLastArea);
			if (points == discoveryState.end() || std::ranges::any_of(points->second, [](const auto &point) { return point.state != 2; })) {
				m_player.sendTextMessage(MESSAGE_FAILURE, fmt::format("You have left the subarea {}. Return to discover its remaining secrets!", previous->second.name));
			}
		}
		const auto entered = discoveryRegions().find(area);
		if (entered != discoveryRegions().end()) {
			const auto points = discoveryState.find(area);
			if (points == discoveryState.end() || std::ranges::any_of(points->second, [](const auto &point) { return point.state != 2; })) {
				m_player.sendTextMessage(MESSAGE_FAILURE, fmt::format("You have entered the subarea {}. Find {} points of interest to fully discover it.", entered->second.name, points == discoveryState.end() ? discoveryPointCount : points->second.size()));
			}
		}
	}
	if (changed || area != discoveryLastArea) {
		discoveryLastArea = area;
		m_player.sendCyclopediaDiscovery();
	}
	sendDiscoveryEffects();
}

void PlayerCyclopedia::sendDiscoveryEffects() {
	const auto client = m_player.getClient();
	if (!client || !client->supportsCyclopediaMap()
	    || m_player.isRemoved() || !discoveryLoaded || discoveryActive == 0) {
		return;
	}
	const auto now = discoveryNow();
	if (now < discoveryNextEffects) {
		return;
	}
	discoveryNextEffects = now + 1000;
	for (const auto &point : discoveryPoints(discoveryActive)) {
		if (point.state == 1 && discoveryDistance(point.position, m_player.getPosition()) <= 7) {
			m_player.sendMagicEffect(point.position, CONST_ME_PINK_VORTEX);
		}
	}
}

std::vector<PlayerCyclopedia::DiscoveryProgress> PlayerCyclopedia::discoveryProgress() {
	std::vector<DiscoveryProgress> progress;
	for (const auto &[id, region] : discoveryRegions()) {
		uint32_t reached = 0, total = 0;
		const auto add = [&](uint16_t area) {
			if (!discoveryRegions().contains(area) || discoveryRegions().at(area).rows.empty()) {
				return;
			}
			total += discoveryPointCount;
			if (const auto points = discoveryState.find(area); points != discoveryState.end()) {
				reached += static_cast<uint32_t>(std::ranges::count_if(points->second, [](const auto &point) { return point.state == 2; }));
			}
		};
		if (const auto area = measuringAreas().find(id); area != measuringAreas().end()) {
			for (const auto child : area->second.subareas) {
				add(child);
			}
		} else if (region.children.empty()) {
			add(id);
		} else {
			for (const auto child : region.children) {
				add(child);
			}
		}
		const auto percent = static_cast<uint8_t>(total ? reached * 100 / total : 0);
		progress.push_back({ id, static_cast<uint8_t>(percent == 100 ? 3 : percent >= 66 ? 2
		                                                  : percent >= 33                ? 1
		                                                                                 : 0),
		                     percent });
	}
	return progress;
}

std::vector<uint16_t> PlayerCyclopedia::discoverableAreas() const {
	std::vector<uint16_t> ids;
	for (const auto &[id, region] : discoveryRegions()) {
		const auto points = discoveryState.find(id);
		if (!region.rows.empty() && (points == discoveryState.end() || std::ranges::any_of(points->second, [](const auto &point) { return point.state != 2; }))) {
			ids.push_back(id);
		}
	}
	return ids;
}

std::vector<uint16_t> PlayerCyclopedia::completedDiscoveryAreas() const {
	std::vector<uint16_t> ids;
	for (const auto &[id, points] : discoveryState) {
		if (!points.empty() && std::ranges::all_of(points, [](const auto &point) { return point.state == 2; })) {
			ids.push_back(id);
		}
	}
	return ids;
}

uint16_t PlayerCyclopedia::currentDiscoveryArea() const {
	const auto position = m_player.getPosition();
	if (discoveryActive != 0 && discoveryRegions().at(discoveryActive).contains(position)) {
		return discoveryActive;
	}
	return findDiscoveryRegion(position);
}

bool PlayerCyclopedia::isDiscoveryArea(uint16_t area) {
	const auto region = discoveryRegions().find(area);
	return region != discoveryRegions().end() && !region->second.rows.empty();
}

const std::vector<PlayerCyclopedia::DiscoveryPoint> &PlayerCyclopedia::discoveryPoints(uint16_t area) const {
	static const std::vector<DiscoveryPoint> empty;
	const auto points = discoveryState.find(area);
	return points == discoveryState.end() ? empty : points->second;
}

Summary PlayerCyclopedia::getSummary() const {
	return { getAmount(Summary_t::PREY_CARDS),
		     getAmount(Summary_t::INSTANT_REWARDS),
		     getAmount(Summary_t::HIRELINGS) };
}

void PlayerCyclopedia::loadSummaryData() const {
	const DBResult_ptr result = g_database().storeQuery(fmt::format("SELECT COUNT(*) as `count` FROM `player_hirelings` WHERE `player_id` = {}", m_player.getGUID()));
	const auto kvScoped = m_player.kv()->scoped("summary")->scoped(g_game().getSummaryKeyByType(static_cast<uint8_t>(Summary_t::HIRELINGS)));
	if (result && !kvScoped->get("amount").has_value()) {
		kvScoped->set("amount", result->getNumber<int16_t>("count"));
	}
}

void PlayerCyclopedia::loadDeathHistory(uint16_t page, uint16_t entriesPerPage) const {
	Benchmark bm_check;
	uint32_t offset = static_cast<uint32_t>(page - 1) * entriesPerPage;
	const auto query = fmt::format("SELECT `time`, `level`, `killed_by`, `mostdamage_by`, `participants`, (select count(*) FROM `player_deaths` WHERE `player_id` = {} AND `time` >= UNIX_TIMESTAMP(DATE_SUB(NOW(), INTERVAL 30 DAY))) as `entries` FROM `player_deaths` WHERE `player_id` = {} AND `time` >= UNIX_TIMESTAMP(DATE_SUB(NOW(), INTERVAL 30 DAY)) ORDER BY `time` DESC LIMIT {}, {}", m_player.getGUID(), m_player.getGUID(), offset, entriesPerPage);

	uint32_t playerID = m_player.getID();
	const std::function<void(DBResult_ptr, bool)> callback = [playerID, page, entriesPerPage](const DBResult_ptr &result, bool) {
		const auto &player = g_game().getPlayerByID(playerID);
		if (!player) {
			return;
		}

		player->resetAsyncOngoingTask(PlayerAsyncTask_RecentDeaths);
		if (!result) {
			player->sendCyclopediaCharacterRecentDeaths(0, 0, {});
			return;
		}

		auto pages = result->getNumber<uint32_t>("entries");
		pages += entriesPerPage - 1;
		pages /= entriesPerPage;

		std::vector<RecentDeathEntry> entries;
		entries.reserve(result->countResults());
		do {
			std::string killed_by = result->getString("killed_by");
			std::string mostdamage_by = result->getString("mostdamage_by");
			std::string participants = result->getString("participants");
			// Debug: Log the raw participants string
			g_logger().debug("Participants string: {}", participants);

			std::string cause = fmt::format("Died at level {}", result->getNumber<uint32_t>("level"));
			if (!killed_by.empty()) {
				cause.append(fmt::format(" by {}", killed_by));
			}
			if (!mostdamage_by.empty()) {
				if (killed_by.empty()) {
					cause.append(fmt::format(" by {}", mostdamage_by));
				} else if (mostdamage_by != killed_by) {
					cause.append(fmt::format(" and by {}", mostdamage_by));
				} else {
					cause.append(" <b>(soloed)</b>");
				}
			}

			if (!participants.empty()) {
				std::map<std::string, std::pair<int, std::string>> participantCount;
				std::set<std::string> skipped; // Track skipped names like PHP
				std::istringstream iss(participants);
				std::string line;
				while (std::getline(iss, line)) {
					if (line.find("Name: ") == 0) {
						auto trim_cr = [](std::string &s) {
							if (!s.empty() && s.back() == '\r') {
								s.pop_back();
							}
						};
						std::string name = line.substr(6);
						trim_cr(name);
						const auto pos = iss.tellg();
						std::string typeLine;
						if (std::getline(iss, typeLine) && typeLine.find("Type: ") == 0) {
							std::string type = typeLine.substr(6);
							trim_cr(type);
							// Skip only if not already skipped (mimic PHP logic)
							if ((name == killed_by || name == mostdamage_by) && !skipped.contains(name)) {
								skipped.insert(name);
								continue;
							}
							participantCount[name].first++; // Increment count
							participantCount[name].second = type; // Store type
						} else {
							g_logger().warn("Malformed participant entry for name '{}': expected 'Type: ' line", name);
							if (pos != std::istringstream::pos_type(-1)) {
								iss.seekg(pos);
							}
						}
					}
				}

				std::vector<std::string> players;
				std::vector<std::string> monsters;
				for (const auto &[name, data] : participantCount) {
					int count = data.first;
					std::string type = data.second;
					std::string entry = count > 1 ? fmt::format("{}x {}", count, name) : name;
					if (type == "player") {
						players.push_back(entry);
					} else if (type == "monster") {
						monsters.push_back(entry);
					} else {
						g_logger().warn("Unrecognized participant type '{}' for name '{}'", type, name);
					}
				}

				if (!players.empty() || !monsters.empty()) {
					cause.append(", ");
					std::vector<std::string> allParticipants;
					allParticipants.insert(allParticipants.end(), players.begin(), players.end());
					allParticipants.insert(allParticipants.end(), monsters.begin(), monsters.end());
					cause.append(fmt::format("{}", fmt::join(allParticipants, ", ")));
				}
				// Debug: Log the final cause string
				g_logger().debug("Cause string: {}", cause);
			}

			entries.emplace_back(cause, result->getNumber<uint32_t>("time"));
		} while (result->next());
		player->sendCyclopediaCharacterRecentDeaths(page, static_cast<uint16_t>(pages), entries);
	};
	g_databaseTasks().store(query, callback);
	m_player.addAsyncOngoingTask(PlayerAsyncTask_RecentDeaths);

	g_logger().debug("Loading death history from the player {} took {} milliseconds.", m_player.getName(), bm_check.duration());
}

void PlayerCyclopedia::loadRecentKills(uint16_t page, uint16_t entriesPerPage) const {
	Benchmark bm_check;

	const std::string &escapedName = g_database().escapeString(m_player.getName());
	uint32_t offset = static_cast<uint32_t>(page - 1) * entriesPerPage;
	const auto query = fmt::format("SELECT `d`.`time`, `d`.`killed_by`, `d`.`mostdamage_by`, `d`.`unjustified`, `d`.`mostdamage_unjustified`, `p`.`name`, (select count(*) FROM `player_deaths` WHERE ((`killed_by` = {} AND `is_player` = 1) OR (`mostdamage_by` = {} AND `mostdamage_is_player` = 1))) as `entries` FROM `player_deaths` AS `d` INNER JOIN `players` AS `p` ON `d`.`player_id` = `p`.`id` WHERE ((`d`.`killed_by` = {} AND `d`.`is_player` = 1) OR (`d`.`mostdamage_by` = {} AND `d`.`mostdamage_is_player` = 1)) AND `time` >= UNIX_TIMESTAMP(DATE_SUB(NOW(), INTERVAL 70 DAY)) ORDER BY `time` DESC LIMIT {}, {}", escapedName, escapedName, escapedName, escapedName, offset, entriesPerPage);

	uint32_t playerID = m_player.getID();
	const std::function<void(DBResult_ptr, bool)> callback = [playerID, page, entriesPerPage](const DBResult_ptr &result, bool) {
		const auto &player = g_game().getPlayerByID(playerID);
		if (!player) {
			return;
		}

		player->resetAsyncOngoingTask(PlayerAsyncTask_RecentPvPKills);
		if (!result) {
			player->sendCyclopediaCharacterRecentPvPKills(0, 0, {});
			return;
		}

		auto pages = result->getNumber<uint32_t>("entries");
		pages += entriesPerPage - 1;
		pages /= entriesPerPage;

		std::vector<RecentPvPKillEntry> entries;
		entries.reserve(result->countResults());
		do {
			std::string cause1 = result->getString("killed_by");
			std::string cause2 = result->getString("mostdamage_by");
			std::string name = result->getString("name");

			uint8_t status = CYCLOPEDIA_CHARACTERINFO_RECENTKILLSTATUS_JUSTIFIED;
			if (player->getName() == cause1) {
				if (result->getNumber<uint32_t>("unjustified") == 1) {
					status = CYCLOPEDIA_CHARACTERINFO_RECENTKILLSTATUS_UNJUSTIFIED;
				}
			} else if (player->getName() == cause2) {
				if (result->getNumber<uint32_t>("mostdamage_unjustified") == 1) {
					status = CYCLOPEDIA_CHARACTERINFO_RECENTKILLSTATUS_UNJUSTIFIED;
				}
			}

			entries.emplace_back(fmt::format("Killed {}.", name), result->getNumber<uint32_t>("time"), status);
		} while (result->next());
		player->sendCyclopediaCharacterRecentPvPKills(page, static_cast<uint16_t>(pages), entries);
	};
	g_databaseTasks().store(query, callback);
	m_player.addAsyncOngoingTask(PlayerAsyncTask_RecentPvPKills);

	g_logger().debug("Loading recent kills from the player {} took {} milliseconds.", m_player.getName(), bm_check.duration());
}

void PlayerCyclopedia::updateStoreSummary(uint8_t type, uint16_t amount, const std::string &id) const {
	switch (type) {
		case Summary_t::HOUSE_ITEMS:
		case Summary_t::BLESSINGS:
			insertValue(type, amount, id);
			break;
		case Summary_t::ALL_BLESSINGS:
			for (auto blessIt : magic_enum::enum_values<Blessings>()) {
				insertValue(static_cast<uint8_t>(Summary_t::BLESSINGS), amount, fmt::format("{}", blessIt));
			}
			break;
		default:
			updateAmount(type, amount);
			break;
	}
}

uint16_t PlayerCyclopedia::getAmount(uint8_t type) const {
	const auto kvScope = m_player.kv()->scoped("summary")->scoped(g_game().getSummaryKeyByType(type))->get("amount");
	return static_cast<uint16_t>(kvScope ? kvScope->getNumber() : 0);
}

void PlayerCyclopedia::updateAmount(uint8_t type, uint16_t amount) const {
	const auto oldAmount = getAmount(type);
	m_player.kv()->scoped("summary")->scoped(g_game().getSummaryKeyByType(type))->set("amount", oldAmount + amount);
}

std::map<uint16_t, uint16_t> PlayerCyclopedia::getResult(uint8_t type) const {
	const auto kvScope = m_player.kv()->scoped("summary")->scoped(g_game().getSummaryKeyByType(type));
	std::map<uint16_t, uint16_t> result; // ID, amount
	for (const auto &scope : kvScope->keys()) {
		const size_t &pos = scope.find('.');
		if (pos == std::string::npos) {
			g_logger().error("[{}] Invalid key format: {}", __FUNCTION__, scope);
			continue;
		}
		std::string id = scope.substr(0, pos);
		const auto amount = kvScope->scoped(id)->get("amount");
		result.emplace(std::stoll(id), static_cast<uint16_t>(amount ? amount->getNumber() : 0));
	}
	return result;
}

void PlayerCyclopedia::insertValue(uint8_t type, uint16_t amount, const std::string &id) const {
	auto result = getResult(type);
	const auto it = result.find(std::stoll(id));
	auto oldAmount = (it != result.end() ? it->second : 0);
	auto newAmount = oldAmount + amount;
	m_player.kv()->scoped("summary")->scoped(g_game().getSummaryKeyByType(type))->scoped(id)->set("amount", newAmount);
	g_logger().debug("[{}] type: {}, id: {}, old amount: {}, added amount: {}, new amount: {}", __FUNCTION__, type, id, oldAmount, amount, newAmount);
}
