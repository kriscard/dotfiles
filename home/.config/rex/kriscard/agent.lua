local M = {}

function M.preferred()
  local config_home = os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")
  local file, err, code = io.open(config_home .. "/rex/project-agent", "r")
  if not file then
    if code == 2 or (err and err:find("no such file", 1, true)) then return nil end
    error(err)
  end
  local agent = file:read("*l")
  file:close()
  assert(agent == "pi" or agent == "claude", "project-agent must contain pi or claude")
  return agent
end

function M.tab_command()
  -- Probe PATH in the interactive project shell, not the Rex server process.
  return M.preferred() or "if command -v pi >/dev/null; then pi; elif command -v claude >/dev/null; then claude; else echo 'Neither pi nor claude is on PATH.'; fi"
end

return M
