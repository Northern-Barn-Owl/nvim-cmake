local runner = {}
local output = require("output")

---Run command in another thread
---@param command table command to execute
---@return nil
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

return runner
