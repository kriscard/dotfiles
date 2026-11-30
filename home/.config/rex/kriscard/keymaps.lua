local leader = require("kriscard.settings").prefix
local prefix = leader .. ">"

rex.bind(prefix .. leader, "pane.send_key", { key = leader })
rex.bind(prefix .. "shift+\\", "pane.split", { direction = "right" }) -- US layout: |
rex.bind(prefix .. "\\", "pane.split", { direction = "down" })
rex.bind(prefix .. "c", "client.tab.new")
rex.bind(prefix .. "t", "client.tab.new")
rex.bind(prefix .. "p", "client.tab.previous")
rex.bind(prefix .. ",", "client.tab.rename")
rex.bind(prefix .. "b", "client.sidebar.toggle")
for index = 1, 9 do
  rex.bind(prefix .. index, "client.tab.goto", { index = index })
end
rex.bind(prefix .. "0", "client.tab.goto", { index = 10 })
rex.bind(prefix .. "n", "client.tab.next")
rex.bind(prefix .. "ctrl+l", "client.tab.next")
rex.bind(prefix .. "[", "pane.copy_mode.enter")
rex.bind(prefix .. "escape", "pane.copy_mode.enter")
rex.bind(prefix .. "z", "pane.zoom")
rex.bind(prefix .. "ctrl+h", "client.tab.previous")
rex.bind(prefix .. "e", "session.switch")
rex.bind(prefix .. "d", "session.close")
rex.bind("cmd+k", "open_project")
rex.bind(prefix .. "shift+a", "open_project_agent")
rex.bind(prefix .. "a", "annotate_last")
rex.bind(prefix .. "ctrl+o", "annotate_newest")
rex.bind(prefix .. "o", "annotate_open")
rex.bind(prefix .. "shift+t", "annotate_terminal")

rex.mode("resize", { exclusive = true })
rex.bind(prefix .. "shift+r", "client.mode.enter", { name = "resize" })
for key, direction in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
  rex.bind("ctrl+" .. key, function(ctx)
    local ok, process = pcall(rex.block.call, "com.superlogical.terminal", "process", { block_id = ctx.block_id })
    local fg = ok and process and process.foreground
    if fg and (fg.name == "nvim" or (fg.argv0 or ""):match("([^/]+)$") == "nvim") then
      return false -- Let Neovim try its own splits before it moves to a Rex pane.
    end
    rex.call("session.focus_direction", { session_id = ctx.session_id, direction = direction })
    return true
  end)
  rex.bind(prefix .. key, "pane.focus." .. direction)
  rex.bind(prefix .. "shift+" .. key, "pane.resize", { direction = direction, amount = 10 })
  rex.bind("resize/" .. key, "pane.resize", { direction = direction, amount = 10 })
end
