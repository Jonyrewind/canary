/**
 * Canary - A free and open-source MMORPG server emulator
 * Copyright (©) 2019–present OpenTibiaBR <opentibiabr@outlook.com>
 * Repository: https://github.com/opentibiabr/canary
 * License: https://github.com/opentibiabr/canary/blob/main/LICENSE
 * Contributors: https://github.com/opentibiabr/canary/graphs/contributors
 * Website: https://docs.opentibiabr.com/
 */

#pragma once

#include "map/map.hpp"

class DBInsert;

class IOMapSerialize {
public:
	static void loadHouseItems(Map* map);
	static bool saveHouseItems();
	static bool loadHouseInfo();
	static bool saveHouseInfo();
	static bool updateHouseOwner(uint32_t houseId, uint32_t owner);
	static bool saveHouseEviction(const House &house, const std::vector<std::shared_ptr<Player>> &recipients, bool emptied);

private:
	friend class WorldRuntimeItemsTest;

	static bool SaveHouseInfoGuard();
	static bool SaveHouseItemsGuard();
	static bool addHouseItems(DBInsert &stmt, const House &house);
	static bool saveItem(PropWriteStream &stream, const std::shared_ptr<Item> &item);
	static bool saveTile(PropWriteStream &stream, const std::shared_ptr<Tile> &tile);

	static bool loadContainer(PropStream &propStream, const std::shared_ptr<Container> &container);
	static bool loadItem(PropStream &propStream, const std::shared_ptr<Cylinder> &parent, bool isHouseItem = false);

	static thread_local inline std::vector<std::shared_ptr<BedItem>> bedsToCheck;
};
