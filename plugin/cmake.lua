local cmd = vim.api.nvim_create_user_command

local cmake = require("cmake")

-- CMake Generate
cmd(
	"CMakeConfigure",
	function (opts)
		cmake.configure(opts)
	end,
	{	--opts
		nargs = "*",
		bang = true,
		desc = "Cmake Configure"
	}
)
