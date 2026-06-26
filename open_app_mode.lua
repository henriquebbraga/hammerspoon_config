local hotkeyModeManager = require("hotkey_mode")
local applicationHelper = require("application_helper")

-- Prefered apps
local terminal = "kitty"

local openAppMode = hotkeyModeManager.new("Open App Mode")

local function openAppModeHotkey(key, appName, customDescription)
	openAppMode.hotkey.addDescription(key, customDescription or appName)

	openAppMode.hotkey.bind({}, key, function()
		applicationHelper.getOrOpen(appName)
		openAppMode.disable()
	end)
end

-- enter mode
hs.hotkey.bind(HYPER, "O", openAppMode.enable)

-- main hotkeys
openAppModeHotkey("T", terminal, "Prefered terminal")
openAppModeHotkey("F", "Firefox")
openAppModeHotkey("G", "Google Chrome")
openAppModeHotkey("S", "Slack")
openAppModeHotkey("D", "DBeaver")

-- intentional leave mode options
openAppMode.hotkey.addDescription("Esc", "Leave Open App Mode")
openAppMode.hotkey.bind({}, "Escape", function()
	openAppMode.disable()
end)

-- temp disabled hotkeys, to avoid typing stuff while the overlay is on
local tempDisabled = { "A", "R", "L", "C", "N", "E", "I", "O", "H", "U", "M" }
for _, key in ipairs(tempDisabled) do
	openAppMode.hotkey.bind({}, key, openAppMode.disable)
end
