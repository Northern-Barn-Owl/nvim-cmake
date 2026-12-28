local parser = {}

---Parse CMake Error to return file, row, col of the error
---@param stderr string
---@return table|nil
function parser.cmakeError(stderr)
	local lines = {}
	for line in stderr:gmatch("[^\r\n]+") do
		table.insert(lines, line)
	end

	for index, line in ipairs(lines) do
		local file, row, col = line:match(
			"^%s*CMake Error at (.+):(%d+):(%d+)%s*$"
		)

		if not file then
			file, row = line:match(
				"^%s*CMake Error at (.+):(%d+):?%s*$"
			)
		end

		if file then
			local messages = {lines[index]}
			for j = index + 1, #lines do
				local next = lines[j]

				if next:match("^%S") then
					break
				end

				local msg = next:match("^%s+(.+)")

				if msg then
					table.insert(messages, msg)
				end

			end

			return {
				file = file,
				row = tonumber(row),
				col = tonumber(col) or 0,
				message = table.concat(messages, "\n   "),
			}

		else
			return nil
		end
	end
end

return parser
