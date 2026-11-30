local settings = require("kriscard.settings")

-- Run once from the local Mac's palette, not when a remote client connects.
rex.action{
  name = "apply_mac_preferences",
  title = "Apply Mac Terminal Preferences",
  run = function()
    local set = function(action, value)
      rex.client.queue("client.setting." .. action, { value = value })
    end
    set("interface.toolbar.layout", "left")
    set("terminal.typography.font", settings.font)
    set("terminal.typography.size", settings.font_size)
    set("terminal.typography.line_height", settings.line_height)
    set("terminal.advanced_fonts.smoothing", true)
    set("terminal.advanced_fonts.fallback_fonts", settings.fallback_font)
    set("terminal.advanced_fonts.ligatures", true)
    set("interface.pane_padding.horizontal", 8)
    set("interface.pane_padding.vertical", 6)
    set("notifications.activity.tab_activity", true)
    set("notifications.activity.dock_badge", true)
    set("notifications.activity.sounds", false)
  end,
}

-- Separate because client.theme.import adds a new copy on every run.
rex.action{
  name = "import_mac_theme",
  title = "Import Mac Terminal Theme",
  run = function()
    rex.client.queue("client.theme.import", {
      path = (os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config"))
        .. "/rex/themes/" .. settings.theme .. ".conf",
    })
  end,
}
