local cmd = vim.api.nvim_create_user_command

local cmake = require("cmake")


-- CMake Clean
cmd(
	"CMakeClean",
	function ()
		cmake.clean()
	end,
	{
		desc = "CMake Clean"
	}
)

-- CMake Configure
cmd(
	"CMakeConfigure",
	function (opts)
		cmake.configure(opts)
	end,
	{	--opts
		nargs = "*",
		bang = true,
		desc = "CMake Configure"
	}
)

-- CMake Build
cmd(
	"CMakeBuild",
	function (opts)
		cmake.build(opts)
	end,
	{  --opts
		nargs = "*",
		bang = true,
		desc = "CMake Build"
	}
)

-- CMake Run
cmd(
	"CMakeRun",
	function (opts)
		cmake.run(opts)
	end,
	{  --opts
		nargs = "*",
		bang = true,
		desc = "CMake Build"
	}
)

-- CMake Close
cmd(
	"CMakeClose",
	function ()
		cmake.close()
	end,
	{
		desc = "CMake Close"
	}
)
