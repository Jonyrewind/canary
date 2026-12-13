-- Consume a short-lived request written by the MyAAC Server Manager.
return function(eventName, key, run)
	local requestFilter = " WHERE `config` = " .. db.escapeString(key)
	local event = GlobalEvent(eventName)
	local checkingRequest = false

	local function runRequest(resultId)
		if not resultId then
			return
		end

		local request = Result.getString(resultId, "value")
		local worker = Result.getString(resultId, "worker")
		Result.free(resultId)

		local deadline, token, suffix = request:match("^queued:(%d+):([a-f0-9]+)(.*)$")
		if not deadline or tonumber(deadline) <= os.time() or (suffix ~= "" and suffix:sub(1, 1) ~= ":") then
			return
		end

		-- Claim the exact request and verify ownership before running the action.
		local claim = string.format("running:%d:%s:%s%s", os.time() + 300, token, worker, suffix)
		local claimFilter = requestFilter .. " AND `value` = " .. db.escapeString(claim)
		local queuedFilter = requestFilter .. " AND `value` = " .. db.escapeString(request)
		local update = "UPDATE `server_config` SET `value` = "
		if not db.query(update .. db.escapeString(claim) .. queuedFilter .. " AND UNIX_TIMESTAMP() < " .. deadline) then
			return
		end
		local claimed = db.storeQuery("SELECT 1 FROM `server_config`" .. claimFilter)
		if not claimed then
			return
		end
		Result.free(claimed)

		local ok, status = pcall(run, suffix:sub(2))
		if not ok then
			logger.error("[Server Manager] {} failed: {}", key, status)
			status = "failed"
		end
		local result = status .. ":0:" .. token .. suffix
		if not db.query(update .. db.escapeString(result) .. claimFilter) then
			logger.error("[Server Manager] Could not record result for {}", key)
		end
	end

	function event.onThink()
		if not checkingRequest then
			checkingRequest = true
			db.asyncStoreQuery("SELECT `value`, UUID() AS worker FROM `server_config`" .. requestFilter .. " AND `value` LIKE 'queued:%'", function(resultId)
				checkingRequest = false
				runRequest(resultId)
			end)
		end
		return true
	end

	event:interval(5000)
	event:register()
end
