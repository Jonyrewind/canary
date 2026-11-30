/**
 * Canary - A free and open-source MMORPG server emulator
 * Copyright (©) 2019–present OpenTibiaBR <opentibiabr@outlook.com>
 * Repository: https://github.com/opentibiabr/canary
 * License: https://github.com/opentibiabr/canary/blob/main/LICENSE
 * Contributors: https://github.com/opentibiabr/canary/graphs/contributors
 * Website: https://docs.opentibiabr.com/
 */

// Player.hpp already includes the animus mastery
#include "creatures/players/player.hpp"

#include "config/configmanager.hpp"
#include "creatures/monsters/monsters.hpp"
#include "game/game.hpp"
#include "io/fileloader.hpp"
#include "utils/tools.hpp"

namespace {
	std::string bestiaryName(const std::string &name) {
		if (const auto &monsterType = g_monsters().getMonsterType(name, true)) {
			const auto &bestiary = g_game().getBestiaryList();
			if (auto entry = bestiary.find(monsterType->info.raceid); entry != bestiary.end()) {
				return asLowerCaseString(entry->second);
			}
		}
		return asLowerCaseString(name);
	}
}

AnimusMastery::AnimusMastery(Player &player) :
	m_player(player) { }

void AnimusMastery::init() {
	maxMonsterXpMultiplier = g_configManager().getFloat(ANIMUS_MASTERY_MAX_MONSTER_XP_MULTIPLIER);
	monsterXpMultiplier = g_configManager().getFloat(ANIMUS_MASTERY_MONSTER_XP_MULTIPLIER);
	monstersXpMultiplier = g_configManager().getFloat(ANIMUS_MASTERY_MONSTERS_XP_MULTIPLIER);
	monstersAmountToMultiply = std::clamp<uint16_t>(g_configManager().getNumber(ANIMUS_MASTERY_MONSTERS_TO_INCREASE_XP_MULTIPLIER), 1, std::numeric_limits<uint16_t>::max());
}

void AnimusMastery::add(const std::string &addMonsterType) {
	const auto name = bestiaryName(addMonsterType);
	if (std::ranges::find(animusMasteries, name) == animusMasteries.end()) {
		animusMasteries.emplace_back(name);
	}
}

void AnimusMastery::remove(const std::string &removeMonsterType) {
	std::erase(animusMasteries, bestiaryName(removeMonsterType));
}

bool AnimusMastery::has(const std::string &searchMonsterType) const {
	return !animusMasteries.empty() && std::ranges::find(animusMasteries, bestiaryName(searchMonsterType)) != animusMasteries.end();
}

float AnimusMastery::getExperienceMultiplier() const {
	const auto masterySteps = animusMasteries.size() / monstersAmountToMultiply;
	const auto bonusPercent = std::min(maxMonsterXpMultiplier, monsterXpMultiplier + (masterySteps * monstersXpMultiplier));
	return 1 + bonusPercent / 100;
}

uint16_t AnimusMastery::getPoints() const {
	return animusMasteries.size();
}

const std::vector<std::string> &AnimusMastery::getAnimusMasteries() const {
	return animusMasteries;
}

void AnimusMastery::serialize(PropWriteStream &propWriteStream) const {
	std::ranges::for_each(animusMasteries, [&propWriteStream](const std::string &monsterName) {
		propWriteStream.writeString(monsterName);
	});
}

bool AnimusMastery::unserialize(PropStream &propStream) {
	std::string monsterName;
	while (propStream.readString(monsterName)) {
		add(monsterName);
	}
	return true;
}
