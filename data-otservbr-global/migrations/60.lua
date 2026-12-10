function onUpdateDatabase()
	logger.info("Updating database to version 60 (support system-owned market offers)")

	for _, tableName in ipairs({ "market_offers", "market_history" }) do
		local playerIdColumn = db.storeQuery("SHOW COLUMNS FROM `" .. tableName .. "` LIKE 'player_id'")
		if not playerIdColumn then
			logger.error("Cannot find {}.player_id; apply the current schema before upgrading", tableName)
			return false
		end
		local playerIdIsNullable = Result.getString(playerIdColumn, "Null") == "YES"
		Result.free(playerIdColumn)
		if not playerIdIsNullable and not db.query("ALTER TABLE `" .. tableName .. "` MODIFY COLUMN `player_id` int(11) DEFAULT NULL") then
			logger.error("Failed to make {}.player_id nullable", tableName)
			return false
		end

		local systemOwnedColumn = db.storeQuery("SHOW COLUMNS FROM `" .. tableName .. "` LIKE 'system_owned'")
		if systemOwnedColumn then
			Result.free(systemOwnedColumn)
		else
			if not db.query("ALTER TABLE `" .. tableName .. "` ADD COLUMN `system_owned` tinyint(1) NOT NULL DEFAULT '0' AFTER `player_id`") then
				logger.error("Failed to add {}.system_owned", tableName)
				return false
			end
		end
	end

	return true
end
