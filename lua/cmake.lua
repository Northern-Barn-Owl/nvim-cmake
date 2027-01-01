local cmake = {}

local session = require("session")
local runner = require("runner")
local output = require("output")

---Parse args to preserve quoted arguments
---@param args string
local function parseArgs(args)
	local parsed = {}
	local argument = {}
	local quoted = false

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

---Move the file compile_commands.json at the root.
---@param build string Folder containing compile_commands.json
---@param root string Folder where compile_commands.json shoul be placed
local function moveCompileCommands(build, root)
	local source = build .. "/compile_commands.json"
	local dest = root .. "/compile_commands.json"

	vim.uv.fs_rename(source, dest)

end


local function commonError()
	vim.notify("Root folder not found. The root must contain a CMakeLists.txt to be recognised", vim.log.levels.ERROR)
end

---Run the generation for CMake
---@param opts table options given with command
function cmake.configure(opts)
	local root = session.root()
	local build = session.getBuildDir()

	if not root or not build then
		commonError()
		return
	end

	local type = opts.bang and "Release" or "Debug"

	local command = {
		"cmake",
		"-S", root,
		"-B", build,
		"-DCMAKE_BUILD_TYPE=" .. type,
		"-DCMAKE_EXPORT_COMPILE_COMMANDS=ON",
	}

	if opts.args and opts.args ~= "" then
		vim.list_extend(command, parseArgs(opts.args))
	end

	runner.simple(command)

	if vim.v.shell_error == 0 then
		moveCompileCommands(build, root)
	end

end

---Clean the build folder
function cmake.clean()
	local build = session.getBuildDir()

	if not build then
		commonError()
		return
	end

	local command = {
		"cmake",
		"--build" , build,
		"--target", "clean"
	}

	runner.simple(command)
end

---Build the cmake project
---@param opts table options
function cmake.build(opts)
	local build = session.getBuildDir()

	if not build then
		commonError()
		return
	end

	if opts.bang then
		cmake.clean()
	end

	local command = {
		"cmake",
		"--build", build
	}

	runner.simple(command, output.notify)
end


---Retrieve the first executable from the build folder
---@return string|nil
local function findExecutable()
	local build = session.getBuildDir()

	if not build then
		commonError()
		return
	end

	local files = vim.fn.glob(build .. "/*", false, true)

	for _, file in ipairs(files) do
		if vim.fn.isdirectory(file) == 0 and vim.fn.executable(file) == 1 then
			return file
		end
	end
	return nil
end

---Run the first executable found on the build folder
---@param opts table options
function cmake.run(opts)
	local build = session.getBuildDir()

	if not build then
		commonError()
		return
	end

	if opts.bang then
		cmake.build(opts)
	end

	local command = {findExecutable()}

	runner.terminal(command, build)
end

function cmake.close()
	runner.close()
end

return cmake
