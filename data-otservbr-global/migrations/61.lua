function onUpdateDatabase()
	logger.info("Updating database to version 61 (Tibiadrome scores and rotations)")
	local column = db.storeQuery("SHOW COLUMNS FROM `players` LIKE 'drome_score'")
	if column then
		Result.free(column)
	else
		assert(db.query("ALTER TABLE `players` ADD COLUMN `drome_score` int unsigned NOT NULL DEFAULT 0"))
	end
	assert(db.query([[
CREATE TABLE IF NOT EXISTS `tibiadrome_results` (
    `rotation` int NOT NULL,
    `player_id` int(11) NOT NULL,
    `best` smallint unsigned NOT NULL,
    `experience` bigint unsigned NOT NULL,
    `place` int unsigned DEFAULT NULL,
    `potions` tinyint unsigned DEFAULT NULL,
    PRIMARY KEY (`rotation`, `player_id`),
    INDEX `drome_player` (`player_id`, `rotation`),
    CONSTRAINT `drome_player_fk` FOREIGN KEY (`player_id`) REFERENCES `players` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
	]]))
	return true
end
