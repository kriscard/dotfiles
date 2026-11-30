rex.action{
  name = "open_project_agent",
  title = "Open Project Agent",
  run = function(ctx)
    assert(ctx.block_id, "Focus a project terminal first")
    local agent = require("kriscard.agent").preferred()
    if not agent then
      local why
      agent, why = rex.ui.pick{
        title = "Open Project Agent",
        items = { { id = "pi", title = "Pi" }, { id = "claude", title = "Claude Code" } },
      }
      if not agent and why == "cancelled" then return end
      assert(agent, why or "No agent selected")
    end

    local target = { block_id = ctx.block_id }
    local proc = rex.block.call("com.superlogical.terminal", "process", target)
    local cwd = proc.foreground and proc.foreground.cwd
    if not cwd or cwd == "" then
      cwd = rex.block.call("com.superlogical.terminal", "pwd", target).pwd
    end
    assert(cwd and cwd:sub(1, 1) == "/", "Cannot determine this terminal's project directory")
    rex.session.new_split{
      anchor_id = ctx.block_id, direction = "horizontal", side = "after", focus = true,
      layout = rex.layout.block{
        flavor = "com.superlogical.terminal.shell",
        options = { cwd = cwd, command = { agent } },
      },
    }
  end,
}
