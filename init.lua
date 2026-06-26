-- Spoons
hs.loadSpoon("EmmyLua")
hs.loadSpoon("ReloadConfiguration")
spoon.ReloadConfiguration:start()

-- Global stuff
HYPER = { "cmd", "alt", "ctrl", "shift" }
SavedScreen = hs.screen.primaryScreen()

-- Requires
require("mouse_move_quadrant")
require("mouse_move_monitor")
require("open_app_mode")

hs.alert.show("config reloaded")
