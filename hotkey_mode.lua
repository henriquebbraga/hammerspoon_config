local infoDisplay = require("info_display")

local lineLength = 40
local function formatDescription(hotkey, description)
	for i = 1, lineLength - hotkey:len() - description:len(), 1 do
		hotkey = hotkey .. "_"
	end
	return hotkey .. description
end

local function new(name)
	local hm = {
		show = true,
		name = name,
		hotkey = {},
		hotkey_table = {},
		description = "",
	}

	hm.hotkey.bind = function(mod, key, func)
		local newKey = hs.hotkey.bind(mod, key, func)
		newKey:disable()
		table.insert(hm.hotkey_table, newKey)
	end

	hm.hotkey.addDescription = function(hotkey, description)
		if hm.description:len() < 1 then
			hm.description = formatDescription(hotkey, description)
			return
		end

		hm.description = hm.description .. "\n" .. formatDescription(hotkey, description)
	end

	hm.enable = function()
		if hm.show then
			infoDisplay.updateText(hm.name)
			if hm.description:len() > 0 then
				infoDisplay.addInfo(hm.description)
			end
		end
		infoDisplay.updateBackground({ red = 0.5 })
		for _, hotkey in pairs(hm.hotkey_table) do
			hotkey:enable()
		end
	end

	hm.disable = function()
		infoDisplay.updateText("Default Mode")
		infoDisplay.updateBackground({ red = 0 })
		for _, hotkey in pairs(hm.hotkey_table) do
			hotkey:disable()
		end
	end

	return hm
end

return {
	new = new,
}
