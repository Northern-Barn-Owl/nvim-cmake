local session = {}

--- Get the root where the most upward CMakeLists.txt is present
--- @return string|nil  
function session.root()
	local current = vim.fn.getcwd()

	local result = vim.fs.find("CMakeLists.txt", {
		path = current,
		upward = true,
		limit = math.huge --Unlimited
	})

	return result[#result] and vim.fs.dirname(result[#result])
end

--- Return the build directory or created it if necessary
--- @return string|nil 
function session.getBuildDir()
	local path = session.root()

	if path == nil then
		return nil
	end

	path = path .. "/build"

	if vim.fn.isdirectory(path) == 0 then
		vim.fn.mkdir(path, "p")
	end

	return path
end

return session
