local Util = require("kriscard.util")

local map = Util.safe_keymap_set

-- ══════════════════════════════════════════════════════════════════════════════
-- BASIC KEYMAPS
-- ══════════════════════════════════════════════════════════════════════════════

-- Disable Space bar since it'll be used as the leader key
map("n", "<space>", "<nop>")

-- Save file
map({ "i", "x", "n", "s" }, "<C-s>", "<cmd>w<cr><esc>", { desc = "Save file" })

-- Quit
map("n", "<leader>qq", "<cmd>qa<cr>", { desc = "Quit all" })

-- ══════════════════════════════════════════════════════════════════════════════
-- BUFFER NAVIGATION
-- ══════════════════════════════════════════════════════════════════════════════

-- Buffer close (navigation handled by bufferline plugin)
map("n", "<C-x>", ":bd<CR>", { desc = "Close current buffer" })

-- ══════════════════════════════════════════════════════════════════════════════
-- MOVEMENT & NAVIGATION
-- ══════════════════════════════════════════════════════════════════════════════

-- Move lines in visual mode
map("v", "J", ":m '>+1<CR>gv=gv", { desc = "Move lines down" })
map("v", "K", ":m '<-2<CR>gv=gv", { desc = "Move lines up" })

-- Center buffer while navigating
map("n", "<C-u>", "<C-u>zz", { desc = "Half page up (centered)" })
map("n", "<C-d>", "<C-d>zz", { desc = "Half page down (centered)" })
map("n", "{", "{zz", { desc = "Previous paragraph (centered)" })
map("n", "}", "}zz", { desc = "Next paragraph (centered)" })
map("n", "N", "Nzz", { desc = "Previous search (centered)" })
map("n", "n", "nzz", { desc = "Next search (centered)" })
map("n", "G", "Gzz", { desc = "Go to end (centered)" })
map("n", "gg", "ggzz", { desc = "Go to start (centered)" })
map("n", "<C-i>", "<C-i>zz", { desc = "Jump forward (centered)" })
map("n", "<C-o>", "<C-o>zz", { desc = "Jump backward (centered)" })
map("n", "%", "%zz", { desc = "Match bracket (centered)" })
map("n", "*", "*zz", { desc = "Search word forward (centered)" })
map("n", "#", "#zz", { desc = "Search word backward (centered)" })

-- Exit terminal mode
map("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })

-- ══════════════════════════════════════════════════════════════════════════════
-- SEARCH & REPLACE
-- ══════════════════════════════════════════════════════════════════════════════

-- Clear search highlights
map("n", "<leader>nh", ":nohl<CR>", { desc = "Clear search highlights" })

-- Replace the highlighted word
map("n", "<leader>sr", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]], { desc = "Search & Replace word" })

-- ══════════════════════════════════════════════════════════════════════════════
-- LSP & DIAGNOSTICS (Global mappings)
-- ══════════════════════════════════════════════════════════════════════════════

-- Diagnostic navigation (global)
local diagnostic_goto = function(next, severity)
	severity = severity and vim.diagnostic.severity[severity] or nil
	return function()
		vim.diagnostic.jump({
			count = next and 1 or -1,
			severity = severity,
			on_jump = function(_, bufnr)
				vim.diagnostic.open_float({
					bufnr = bufnr,
					scope = "cursor",
					focus = false,
					source = true,
					border = "rounded",
				})
			end,
		})
	end
end

map("n", "]d", diagnostic_goto(true), { desc = "Next Diagnostic" })
map("n", "[d", diagnostic_goto(false), { desc = "Prev Diagnostic" })
map("n", "]e", diagnostic_goto(true, "ERROR"), { desc = "Next Error" })
map("n", "[e", diagnostic_goto(false, "ERROR"), { desc = "Prev Error" })
map("n", "]w", diagnostic_goto(true, "WARN"), { desc = "Next Warning" })
map("n", "[w", diagnostic_goto(false, "WARN"), { desc = "Prev Warning" })

-- Diagnostic lists
map("n", "<leader>xq", vim.diagnostic.setloclist, { desc = "Open diagnostic [Q]uickfix list" })

-- Code action (kriscard.util.code_action) — async fan-out, skips slow servers.
map({ "n", "v" }, "<leader>ca", function()
	require("kriscard.util.code_action").run()
end, { desc = "Code action" })

-- ══════════════════════════════════════════════════════════════════════════════
-- LSP DOCUMENTATION & REFACTORING (Global)
-- Note: gd/gD/gr/gI/gy navigation handled by Snacks picker (snacks.lua)
-- ══════════════════════════════════════════════════════════════════════════════

-- Documentation
map("n", "K", vim.lsp.buf.hover, { desc = "Hover documentation" })
map("n", "<C-k>", vim.lsp.buf.signature_help, { desc = "Signature help" })

-- Renaming
map("n", "<leader>rn", vim.lsp.buf.rename, { desc = "[R]e[n]ame" })

-- ══════════════════════════════════════════════════════════════════════════════
-- PLUGIN MANAGERS & TOOLS
-- ══════════════════════════════════════════════════════════════════════════════

-- Lazy package manager
map("n", "<leader>L", "<cmd>Lazy<cr>", { desc = "Lazy" })

-- Mason LSP installer
map("n", "<leader>cm", "<cmd>Mason<cr>", { desc = "Mason" })

-- ══════════════════════════════════════════════════════════════════════════════
-- FILE MANAGEMENT
-- ══════════════════════════════════════════════════════════════════════════════

-- Oil file explorer (changed from <leader>e to avoid conflict with diagnostics)
map("n", "<leader>fe", function()
	require("oil").toggle_float()
end, { desc = "[F]ile [E]xplorer (Oil)" })

-- Alternative oil mapping
map("n", "<leader>-", function()
	require("oil").toggle_float()
end, { desc = "Open Oil" })

-- ══════════════════════════════════════════════════════════════════════════════
-- WINDOW MANAGEMENT
-- ══════════════════════════════════════════════════════════════════════════════

map("n", "<leader>wd", "<C-W>c", { desc = "Delete window", remap = true })
map("n", "<leader>w-", "<C-W>s", { desc = "Split window below", remap = true })
map("n", "<leader>w|", "<C-W>v", { desc = "Split window right", remap = true })

-- Window navigation is integrated across Neovim, Herdr, and tmux by
-- plugins/vim_tmux_navigator.lua (normal and terminal modes).

-- Window resizing
map("n", "<C-Up>", "<cmd>resize +2<cr>", { desc = "Increase window height" })
map("n", "<C-Down>", "<cmd>resize -2<cr>", { desc = "Decrease window height" })
map("n", "<C-Left>", "<cmd>vertical resize -2<cr>", { desc = "Decrease window width" })
map("n", "<C-Right>", "<cmd>vertical resize +2<cr>", { desc = "Increase window width" })

-- ══════════════════════════════════════════════════════════════════════════════
-- EDUCATIONAL / HELPFUL REMINDERS
-- ══════════════════════════════════════════════════════════════════════════════

-- Disable arrow keys in normal mode (encourage hjkl usage)
map("n", "<left>", '<cmd>echo "Use h to move!!"<CR>', { desc = "Disabled - use h" })
map("n", "<right>", '<cmd>echo "Use l to move!!"<CR>', { desc = "Disabled - use l" })
map("n", "<up>", '<cmd>echo "Use k to move!!"<CR>', { desc = "Disabled - use k" })
map("n", "<down>", '<cmd>echo "Use j to move!!"<CR>', { desc = "Disabled - use j" })

-- ══════════════════════════════════════════════════════════════════════════════
-- ADDITIONAL USEFUL MAPPINGS
-- ══════════════════════════════════════════════════════════════════════════════

-- Better indenting
map("v", "<", "<gv", { desc = "Indent left and reselect" })
map("v", ">", ">gv", { desc = "Indent right and reselect" })

-- Stay in indent mode
map("v", "<Tab>", ">gv", { desc = "Indent right" })
map("v", "<S-Tab>", "<gv", { desc = "Indent left" })

-- Paste without yanking in visual mode
map("v", "p", '"_dP', { desc = "Paste without yanking" })

-- Delete without yanking
map({ "n", "v" }, "<leader>d", '"_d', { desc = "Delete without yanking" })

-- Select all
map("n", "<C-a>", "gg<S-v>G", { desc = "Select all" })

-- Better join lines
map("n", "J", "mzJ`z", { desc = "Join lines (keep cursor position)" })

-- Quick fix list navigation
map("n", "<leader>co", "<cmd>copen<cr>", { desc = "Open quickfix list" })
map("n", "<leader>cc", "<cmd>cclose<cr>", { desc = "Close quickfix list" })
map("n", "]q", "<cmd>cnext<cr>", { desc = "Next quickfix item" })
map("n", "[q", "<cmd>cprev<cr>", { desc = "Previous quickfix item" })

-- Location list navigation
map("n", "<leader>lo", "<cmd>lopen<cr>", { desc = "Open location list" })
map("n", "<leader>lc", "<cmd>lclose<cr>", { desc = "Close location list" })
map("n", "]l", "<cmd>lnext<cr>", { desc = "Next location item" })
map("n", "[l", "<cmd>lprev<cr>", { desc = "Previous location item" })

-- Project references and optional Rex/Pi handoff
local bridge = require("kriscard.bridge")
map({ "n", "x" }, "<leader>vr", bridge.copy, { desc = "Copy Git-relative reference" })
map({ "n", "x" }, "<leader>va", function()
	bridge.copy(true)
end, { desc = "Copy absolute reference" })
map("x", "<leader>vf", function()
	bridge.copy(false, true)
end, { desc = "Copy fenced selection with reference" })
map({ "n", "x" }, "<leader>vs", bridge.send, { desc = "Paste into a selected Rex Pi block" })
map("n", "<leader>vq", bridge.findings, { desc = "Load findings into quickfix" })
map("n", "<leader>vc", bridge.refresh, { desc = "Check clean buffers for external changes" })
