local M = {}

local function warn(message)
	vim.notify(message, vim.log.levels.WARN)
end

local function context(absolute, fenced)
	local path = vim.api.nvim_buf_get_name(0)
	if path == "" or vim.bo.buftype ~= "" then
		return warn("Select a file buffer first")
	end
	local root = not absolute and vim.fs.root(0, ".git")
	local ref = root and vim.fs.relpath(root, path) or path
	local mode = vim.fn.mode()
	if mode == "n" then
		return ref .. ":" .. vim.fn.line(".")
	end

	local start, finish = vim.fn.getpos("v"), vim.fn.getpos(".")
	local opts = { type = mode, exclusive = vim.o.selection == "exclusive" }
	local lines = vim.fn.getregion(start, finish, opts)
	vim.cmd.normal({ "\027", bang = true })
	local first = math.min(start[2], finish[2])
	ref = ref .. ":" .. first .. (#lines > 1 and "-" .. (first + #lines - 1) or "")
	if not fenced then
		return ref
	end
	local body = table.concat(lines, "\n")
	local fence = "```"
	for ticks in body:gmatch("```+") do
		if #ticks >= #fence then
			fence = ticks .. "`"
		end
	end
	return table.concat({ ref, fence .. vim.bo.filetype, body, fence }, "\n")
end

function M.copy(absolute, fenced)
	local text = context(absolute, fenced)
	if text then
		vim.fn.setreg("+", text)
	end
end

local function rex(args, stdin)
	local ok, job = pcall(vim.system, args, { stdin = stdin })
	if not ok then
		return warn("Rex is unavailable")
	end
	local result = job:wait(3000)
	if result.code ~= 0 then
		return warn(result.stderr or "Rex request failed")
	end
	return result.stdout
end

function M.send()
	local text = context(false, true)
	if not text then
		return
	end
	-- Don't let file content terminate bracketed paste or inject terminal keys.
	if text:find("[%z\1-\8\11-\31\127]") then
		return warn("Cannot send terminal control characters")
	end
	local json = rex({ "rex", "session", "inspect", "--json" })
	if not json then
		return
	end
	local ok, session = pcall(vim.json.decode, json)
	if not ok or type(session) ~= "table" or not vim.islist(session.windows) then
		return warn("Invalid Rex session response")
	end
	-- Rex reports terminal labels, not foreground processes. Require a human Pi check.
	local targets = {}
	for _, window in ipairs(session.windows) do
		for _, layer in ipairs(window.layers or {}) do
			for _, block in ipairs(layer.blocks or {}) do
				local id = block.block_id
				local terminal = not block.flavor or block.flavor:match("^com%.superlogical%.terminal%.")
				if terminal and type(id) == "string" and id:match("^block:[%w%-]+$") and id ~= vim.env.REX_BLOCK then
					table.insert(targets, { id = id, label = ("%s / %s (%s)"):format(window.label, block.label, id) })
				end
			end
		end
	end
	if #targets == 0 then
		return warn("No Rex blocks available")
	end
	vim.ui.select(targets, {
		prompt = "Select a Rex block running Pi",
		format_item = function(target)
			return target.label
		end,
	}, function(target)
		if not target then
			return
		end
		local preview = "Confirm Pi is running in " .. target.label .. ". Paste without submitting?\n\n" .. text
		if vim.fn.confirm(preview, "&Cancel\n&Paste", 1) == 2 then
			rex({ "rex", "send", "-b", target.id }, "\027[200~" .. text .. "\027[201~")
		end
	end)
end

function M.findings()
	local root = vim.fs.root(0, ".git") or vim.fs.root(vim.fn.getcwd(), ".git") or vim.fn.getcwd()
	vim.ui.input({ prompt = "Findings file: ", completion = "file" }, function(file)
		if not file or file == "" then
			return
		end
		local ok, lines = pcall(vim.fn.readfile, vim.fs.normalize(file))
		if not ok then
			return warn("Cannot read findings file")
		end
		local items = {}
		for _, line in ipairs(lines) do
			local path, row, col, message = line:match("^(.-):([1-9]%d*):([1-9]%d*):%s*(.+)$")
			if path and path ~= "" and not path:match("^/") and not ("/" .. path .. "/"):find("/../", 1, true) then
				items[#items + 1] = {
					filename = vim.fs.joinpath(root, path),
					lnum = tonumber(row),
					col = tonumber(col),
					text = message,
				}
			end
		end
		if #items == 0 then
			return warn("No valid findings")
		end
		vim.fn.setqflist({}, " ", { title = file, items = items })
		vim.cmd.copen()
	end)
end

function M.refresh()
	for _, buf in ipairs(vim.api.nvim_list_bufs()) do
		if
			vim.api.nvim_buf_is_loaded(buf)
			and vim.bo[buf].buftype == ""
			and not vim.bo[buf].modified
			and vim.api.nvim_buf_get_name(buf) ~= ""
		then
			vim.cmd.checktime(tostring(buf))
		end
	end
end

return M
