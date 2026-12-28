local cmake = {}

local session = require("session")
local runner = require("runner")
local output = require("output")

---Parse args to preserve quoted arguments
---@param args string
local function parseArgs(args)
	local parsed = {}
	local argument = {}
	local quoted = true

	for char in args:gmatch(".") do
		if char == '"' then
			quoted = not quoted
		elseif char:match("%s") and not quoted then
			if #argument > 0 then
				parsed[#parsed + 1] = table.concat(argument)
				argument = {}
			end
		else
			argument[#argument + 1] = char
		end
	end

	if #argument > 0 then
		parsed[#parsed + 1] = table.concat(argument)
	end

	return parsed
end

--- Run the generation for CMake
--- @param opts table  options given with command
function cmake.configure(opts)
	local root = session.root()
	local build = session.getBuildDir()

	local type = opts.bang and "Release" or "Debug"

	local command = {
		"cmake",
		"-S", root,
		"-B", build,
		"-DCMAKE_BUILD_TYPE=" .. type,
	}

	if opts.args and opts.args ~= "" then
		vim.list_extend(command, parseArgs(opts.args))
	end

	runner.simple(command, output.notify)
end


return cmake
