-- From the repo root: nvim --headless -u NONE -i NONE -l tests/nvim/bridge.lua
vim.opt.rtp:prepend("home/.config/nvim")
vim.g.mapleader = " "
package.loaded["lazy.core.handler"] = { handlers = { keys = {} } }
require("kriscard.keymaps")

local function keys(input)
	vim.api.nvim_feedkeys(vim.keycode(input), "mx", false)
	assert(vim.v.errmsg == "", vim.v.errmsg)
end

local root = vim.fn.tempname()
vim.fn.mkdir(root .. "/.git", "p")
root = assert(vim.uv.fs_realpath(root))
local path = root .. "/a b.lua"
local code = "print('``` $(date); |')"
vim.fn.writefile({ "first", code, "last" }, path)
vim.cmd.edit(vim.fn.fnameescape(path))
vim.bo.filetype = "lua"
local buf = vim.api.nvim_get_current_buf()
local copied
vim.fn.setreg = function(reg, value)
	assert(reg == "+")
	copied = value
end
keys("2G<leader>vr")
assert(copied == "a b.lua:2", tostring(copied))
keys("Vj<leader>va")
assert(copied == path .. ":2-3", tostring(copied))
keys("2G0v4l<leader>vf")
assert(copied == "a b.lua:2\n```lua\nprint\n```", tostring(copied))

local focused, target = "block:1111", "block:2222"
local blocks = { { label = "shell", block_id = focused }, { label = "Pi", block_id = target } }
local window = { label = "agents", focused_block_id = focused, layers = { { blocks = blocks } } }
local session = { windows = { window } }
local sends, choose, confirm = 0, false, false
local preview = "a b.lua:2-3\n````lua\n" .. code .. "\nlast\n````"
vim.system = function(argv, opts)
	if vim.deep_equal(argv, { "rex", "session", "inspect", "--json" }) then
		return {
			wait = function()
				return { code = 0, stdout = vim.json.encode(session) }
			end,
		}
	end
	assert(vim.deep_equal(argv, { "rex", "send", "-b", target }), vim.inspect(argv))
	assert(opts.stdin == "\027[200~" .. preview .. "\027[201~")
	sends = sends + 1
	return {
		wait = function()
			return { code = 0 }
		end,
	}
end
vim.ui.select = function(items, opts, callback)
	assert(opts.format_item(items[2]):find(target, 1, true))
	callback(choose and items[2] or nil)
end
vim.fn.confirm = function(message, _, default)
	assert(default == 1 and message:find(target, 1, true) and message:find(preview, 1, true))
	return confirm and 2 or 1
end
keys("2GVj<leader>vs")
choose = true
keys("2GVj<leader>vs")
assert(sends == 0)
confirm = true
keys("2GVj<leader>vs")
assert(sends == 1)
local notify = vim.notify
local warned = false
vim.notify = function(msg)
	warned = msg:find("control characters", 1, true)
end
vim.api.nvim_buf_set_lines(buf, 1, 2, false, { "\027[201~\r" })
keys("2GV<leader>vs")
assert(warned and sends == 1)
vim.notify = notify
vim.cmd.edit({ bang = true })

local findings = root .. "/findings.txt"
vim.fn.writefile({ "ignore", "../bad:1:1: escape", "a b.lua:2:4: fix: this" }, findings)
vim.ui.input = function(_, callback)
	callback(findings)
end
keys("<leader>vq")
local qf = vim.fn.getqflist()
assert(#qf == 1 and qf[1].bufnr == buf and qf[1].lnum == 2 and qf[1].col == 4 and qf[1].text == "fix: this")
vim.cmd.cclose()
vim.fn.writefile({ "external" }, path)
keys("<leader>vc")
assert(vim.api.nvim_get_current_line() == "external")
vim.api.nvim_set_current_line("unsaved")
vim.fn.writefile({ "another change" }, path)
keys("<leader>vc")
assert(vim.bo.modified and vim.api.nvim_get_current_line() == "unsaved")
vim.fn.delete(root .. "/.git", "d")
keys("<leader>vr")
assert(copied == path .. ":1")
vim.fn.delete(root, "rf")
print("PASS: Neovim bridge")
