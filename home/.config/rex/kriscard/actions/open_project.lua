local projects = require("kriscard.projects")

local function open(project)
  local session_id
  for _, session in ipairs(rex.call("session.list").sessions) do
    if session.label == project.name then
      assert(not session_id, "Multiple sessions named " .. project.name .. "; use Change Session")
      session_id = session.session_id
    end
  end
  if session_id then return session_id end
  local cwd = project.cwd:gsub("^~/", function() return os.getenv("HOME") .. "/" end)
  local directory = assert(io.open(cwd .. "/.", "r"), "Cannot open project directory: " .. cwd)
  directory:close()
  local windows = {}
  for _, tab in ipairs(project.tabs) do
    local options = { cwd = cwd }
    local command = type(tab.command) == "function" and tab.command() or tab.command
    if command then options.initial_input = command .. "\n" end
    windows[#windows + 1] = {
      window_label = tab.name,
      layout = rex.layout.block{ flavor = "com.superlogical.terminal.shell", options = options },
    }
  end
  return rex.call("session.create", { label = project.name, initial_windows = windows }).session_id
end

rex.action{
  name = "open_project", title = "Open Project",
  run = function()
    local items = {}
    for index, p in ipairs(projects) do
      local tabs = {}
      for _, tab in ipairs(p.tabs) do tabs[#tabs + 1] = tab.name end
      items[index] = { id = tostring(index), title = p.name, subtitle = p.group .. " · " .. table.concat(tabs, ", ") }
    end
    assert(#items > 0, "No saved projects in kriscard/projects.lua")
    local id, why = rex.ui.pick{ title = "Open Project", placeholder = "Filter projects", items = items }
    if not id and why == "cancelled" then return end
    assert(id, why or "No project selected")
    rex.client.queue("session.select", { session_id = open(projects[tonumber(id)]) })
  end,
}
