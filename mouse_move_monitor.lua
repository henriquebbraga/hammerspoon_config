local size = 50
local textHeight = 16

local hotkeyManager = require("hotkey_mode")
local hotkeyMode = hotkeyManager.new("Monitor Select") -- dont display
hotkeyMode.show = false

local keys = { "T", "S", "R", "A", "N", "E", "I", "O" }

local backgroundCanvasArray = {}
local textCanvasArray = {}

local function paintScreens()
  local screens = hs.screen.allScreens()
  if screens == nil then
    return
  end

  for i = 1, #screens, 1 do
    local screen = screens[i]
    if screen == nil then
      goto skip
    end
    local mainRes = screen:fullFrame()
    local width = mainRes.w
    local height = mainRes.h
    local offsetY = mainRes.y
    local offsetX = mainRes.x

    if backgroundCanvasArray[i] == nil then
      table.insert(backgroundCanvasArray, hs.canvas.new({ x = offsetX, y = offsetY, w = width, h = height }))
    end
    if textCanvasArray[i] == nil then
      table.insert(textCanvasArray, hs.canvas.new({ x = offsetX, y = offsetY, w = width, h = height }))
    end

    local backgroundSize = {
      x = (width - size) / 2,
      y = (height - size) / 2,
      w = size,
      h = size
    }

    local textSize = {
      x = (width - textHeight) / 2,
      y = (height - textHeight) / 2,
      w = textHeight,
      h = textHeight,
    }

    local bgObject = {
      type = "rectangle",
      fillColor = {},
      strokeColor = {},
      frame = backgroundSize,
    }
    backgroundCanvasArray[i][1] = bgObject

    local canvaObj = {
      type = "text",
      text = keys[i],
      textSize = textHeight,
      textAlignment = "center",
      textColor = { green = 1 },
      frame = textSize,
    }
    textCanvasArray[i][1] = canvaObj
    ::skip::
  end

  for i, bgCanvas in ipairs(backgroundCanvasArray) do -- for each canvas
    bgCanvas:show()
    bgCanvas:alpha(0.5)
  end
  for i, bgCanvas in ipairs(textCanvasArray) do -- for each canvas
    bgCanvas:show()
  end
end

local function clearScreen()
  for _, bgCanvas in ipairs(backgroundCanvasArray) do -- for each canvas
    bgCanvas:hide()
  end
  for _, bgCanvas in ipairs(textCanvasArray) do -- for each canvas
    bgCanvas:hide()
  end
end

hs.hotkey.bind(HYPER, "I", function()
  hotkeyMode.enable()
  paintScreens()
end)

hotkeyMode.hotkey.bind({}, "Escape", function()
  hotkeyMode.disable()
  clearScreen()
end)

local function hotkeyHandler(letter, index)
  return function()
    local canva = textCanvasArray[index]
    if canva == nil then
      print(letter .. " not available to move mouse to.")
      clearScreen()
      return
    end
    local allScreens = hs.screen.allScreens()
    local frame = canva[1].frame
    hs.mouse.absolutePosition(allScreens[index]:localToAbsolute({ x = frame.x, y = frame.y }))
    hs.eventtap.leftClick(hs.mouse.absolutePosition())
    clearScreen()
    hotkeyMode.disable()
    SavedScreen = allScreens[index]
  end
end

for i, key in ipairs(keys) do
  hotkeyMode.hotkey.bind({}, key, hotkeyHandler(key, i))
end
