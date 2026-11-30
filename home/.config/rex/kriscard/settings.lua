local settings = {
  prefix = "ctrl+a",
  theme = "catppuccin-macchiato",
  font = "MonoLisaCode",
  fallback_font = "Symbols Nerd Font",
  font_size = 14,
  -- Percent added to the default cell height; approximates Ghostty's adjust-cell-height = 2.
  line_height = 10,
}

-- Machine-local overrides (gitignored); a missing file is fine, a broken one should error.
local ok, overrides = pcall(require, "kriscard.local")
if ok then
  for key, value in pairs(overrides) do
    settings[key] = value
  end
elseif not tostring(overrides):find("module kriscard.local not found", 1, true) then
  error(overrides)
end

return settings
