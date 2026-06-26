local mainScreen = hs.screen.primaryScreen()
local mainRes = mainScreen:fullFrame()
local width = mainRes.w
local height = mainRes.h

local backgroundSize = { x = 100, y = 100, w = width - 200, h = height - 200 }
local mainTextSize = { x = 0, y = (height / 2) - 20, w = width, h = 40 }
local infoTitleSize = { x = 0, y = 200, w = width, h = 40 }
local infoContentSize = { x = 150, y = 400, w = width - 300, h = height - 600 }

local backgroundCanvas = hs.canvas.new(backgroundSize)
local mainTitleCanvas = hs.canvas.new(mainTextSize)
local infoTitleCanvas = hs.canvas.new(infoTitleSize)
local infoContentCanvas = hs.canvas.new(infoContentSize)

local active = true
local showDefault = false
local defaultText = "Default Mode"
local showInfo = true

backgroundCanvas[1] = {
	type = "rectangle",
	fillColor = {},
	strokeColor = {},
}

mainTitleCanvas[1] = {
	type = "text",
	text = defaultText,
	textSize = 30,
	textAlignment = "center",
}

infoTitleCanvas[1] = {
	type = "text",
	text = defaultText,
	textSize = 30,
	textAlignment = "center",
}

infoContentCanvas[1] = {
	type = "text",
	text = "",
	textSize = 20,
	textAlignment = "center",
}

local function activate()
	if not active then
		return
	end
	if showDefault or mainTitleCanvas[1].text ~= defaultText then
		backgroundCanvas:show()

		if showInfo then
			infoTitleCanvas:show()
			infoContentCanvas:show()
		else
			mainTitleCanvas:show()
		end
	end
end

local function hide()
	if backgroundCanvas:isShowing() then
		backgroundCanvas:hide()
	end
	if mainTitleCanvas:isShowing() then
		mainTitleCanvas:hide()
	end
	if infoTitleCanvas:isShowing() then
		infoTitleCanvas:hide()
		infoContentCanvas:hide()
	end
end

backgroundCanvas:alpha(0.7)
activate()

local spaceWatcher = hs.spaces.watcher.new(function()
	hide()
	activate()
end)

if active then
	spaceWatcher:start()
end

return {
	updateText = function(text)
		mainTitleCanvas[1].text = text
		infoTitleCanvas[1].text = text
		hide()
		activate()
	end,
	addInfo = function(text)
		if text == nil then
			showInfo = false
			infoContentCanvas[1].text = ""
			return
		end

		showInfo = true
		infoContentCanvas[1].text = text
		hide()
		activate()
	end,
	updateBackground = function(colorObj)
		backgroundCanvas[1].fillColor = colorObj
		backgroundCanvas[1].strokeColor = colorObj
		hide()
		activate()
	end,
}
