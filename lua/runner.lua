local runner = {}
local output = require("output")
local spinner = require("spinner")

---Run command in another thread
---@param command table command to execute
---@param callback function|nil callback after action
function runner.simple(command, callback)
	vim.system(
		command,
		{text = true},
		function(result)
			vim.schedule(
				function()
					if callback then
						callback(result)
					else
						output.notify(result)
					end
				end
			)
		end
	)
end

---Run command and display a spinner
---@param command table command to execute
---@param callback function callback after action
function runner.long(command, callback)
	spinner.startSpinner()

	vim.system(
		command,
		{text = true},
		function(result)
			vim.schedule(
				function()
					spinner.stopSpinner()
					if callback then
						callback(result)
					else
						output.notify(result)
					end
				end
			)
		end
	)
end

local buffer = nil

---Run command in a separated terminal
---@param command table command to execute
---@param folder string|nil folder to execute
function runner.terminal(command, folder)
	local window = nil

	-- Find existing terminal window
	if buffer and vim.api.nvim_buf_is_valid(buffer) then
		for _,win in ipairs(vim.api.nvim_list_wins()) do
			if vim.api.nvim_win_get_buf(win) == buffer then
				window = win
				break
			end
		end
	end

	-- Retrieve or create window
	if not window then
		vim.cmd("botright 15split")
		window = vim.api.nvim_get_current_win()
	end

	-- Stop terminal job if still running
	if buffer and vim.api.nvim_buf_is_valid(buffer) then
		local old = vim.b[buffer].terminal_job_id
		if old then
			pcall(vim.fn.jobstop, old)
		end
	end

	-- Create fresh buffer
	buffer = vim.api.nvim_create_buf(false, true)
	vim.api.nvim_win_set_buf(window, buffer)

	-- Start new command in the buffer
	local id = vim.api.nvim_buf_call(
		buffer,
		function()
			return vim.fn.termopen(
				command,
				{cwd = folder}
			)
		end
	)

	vim.b[buffer].terminal_job_id = id
	vim.cmd("startinsert")
end

---Close the terminal
function runner.close()
	if not buffer or not vim.api.nvim_buf_is_valid(buffer) then
		return
	end

	-- Delete Window
	for _, win in ipairs(vim.api.nvim_list_wins()) do
		if vim.api.nvim_win_get_buf(win) == buffer then
			vim.api.nvim_win_close(win, true)
		end
	end

	-- Delete Terminal buffer
	if vim.api.nvim_buf_is_valid(buffer) then
		vim.api.nvim_buf_delete(buffer, {force = true})
	end

	buffer = nil
end

return runner
