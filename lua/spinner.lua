local spinner = {}

local frames = {
    "◜",
    "◠",
    "◝",
    "◞",
    "◡",
    "◟",
}


vim.api.nvim_set_hl(0, "Spinner", {bold = true})

local timer = nil
local frame = 1
local running = false


---Render the spinner
local function render()
	vim.api.nvim_echo({{frames[frame] .. " CMake: Building...", "Spinner"},}, false, {})
	frame = (frame % #frames) + 1
end

---Start the spinner
function spinner.startSpinner()
	running = true
	frame = 1

	timer = vim.uv.new_timer()

	timer:start(0, 100, vim.schedule_wrap(
		function()
			if running then
				render()
			end
		end
	))
end

---Stop the spinner
function spinner.stopSpinner()
	running = false

	if timer then
		timer:stop()
		timer:close()
		timer = nil
	end
end

return spinner
