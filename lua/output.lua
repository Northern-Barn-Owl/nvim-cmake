local output = {}

local parser = require("parser")

vim.api.nvim_set_hl(0, "CustomSuccess", {fg = "#198754"})

---Open the file on error
---@param stderr table
local function open(stderr)
	local path = vim.fn.fnamemodify(stderr.file, ":p")

	vim.cmd("edit" .. vim.fn.fnameescape(path))

	local row = stderr.row or 1
	local col = stderr.col

	vim.api.nvim_win_set_cursor(0, {row, col})

	vim.cmd("normal! zz")

end

---Notify the result command
---@param result table
function output.notify(result)
	if result.code == 0 then
		vim.api.nvim_echo({{"CMake command successfull", "CustomSuccess"}}, true, {})
	else
		local stderr = parser.cmakeError(result.stderr)
		if stderr ~= nil then
			open(stderr)
			vim.notify(stderr.message, vim.log.levels.ERROR)
		else
			vim.notify("Unknown CMake error:\n" .. result.stderr, vim.log.levels.ERROR)
		end
	end
end

return output
