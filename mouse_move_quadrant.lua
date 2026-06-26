local gutter = 4
local typedText = ""
local typedTextLength = 3
local lastMouseScript = 'none'

local hotkeyManager = require("hotkey_mode")
local hotkeyMode = hotkeyManager.new("Mouse Movement Grid") -- dont display
hotkeyMode.show = false

local keys = { "A", "R", "S", "T", "N", "E", "I", "O", "D", "H", "C", "U", "L", "M" }
-- local leftHandKeys = { "A", "R", "S", "T", "L", "C", "D" }
-- local rightHandKeys = { "N", "E", "I", "O", "H", "U", "M" }

local keysComb = {}
local function populateThreeKeyComb(max)
  keysComb = {}
  for i, fLetter in ipairs(keys) do
    if i ~= nil then
      for j, sLetter in ipairs(keys) do
        if j ~= nil and i ~= j then
          for l, tLetter in ipairs(keys) do
            if l ~= j and l ~= i and l ~= nil then
              table.insert(keysComb, fLetter .. sLetter .. tLetter)
              if #keysComb == max then
                return
              end
            end
          end
        end
      end
    end
  end
end

local function populateTwoKeyComb(max)
  keysComb = {}
  for i, fLetter in ipairs(keys) do
    if i ~= nil then
      for j, sLetter in ipairs(keys) do
        if j ~= nil and i ~= j then
          table.insert(keysComb, fLetter .. sLetter)
          if #keysComb == max then
            return
          end
        end
      end
    end
  end
end

local function getRow(index, rowSize)
  assert(index > 0, "lua index must be larger than 0")
  return math.floor((index - 1) / rowSize)
end

local function getColumn(index, rowSize)
  assert(index > 0, "lua index must be larger than 0")
  return ((index - 1) % rowSize)
end

local backgroundCanvas
local textCanvas

local function paintScreen(horDiv, verDiv, keysCount)
  if SavedScreen == nil then
    return
  end
  local mainRes = SavedScreen:fullFrame()
  local width = mainRes.w
  local height = mainRes.h
  local offsetY = mainRes.y
  local offsetX = mainRes.x

  if keysCount == 2 then
    populateTwoKeyComb(horDiv * verDiv)
    typedTextLength = 2
  else
    populateThreeKeyComb(horDiv * verDiv)
    typedTextLength = 3
  end

  if backgroundCanvas == nil then
    backgroundCanvas = hs.canvas.new({ x = offsetX, y = offsetY, w = width, h = height })
    textCanvas = hs.canvas.new({ x = offsetX, y = offsetY, w = width, h = height })
  end

  for i = 1, horDiv * verDiv, 1 do
    local x_step = width / horDiv
    local y_step = height / verDiv

    local vert_step = getRow(i, horDiv)
    local hor_step = getColumn(i, horDiv)

    local size = {
      x = (hor_step * x_step) + gutter,
      y = (vert_step * y_step) + gutter,
      w = x_step - gutter,
      h = y_step - gutter,
    }

    local sizeText = {
      x = (hor_step * x_step) + gutter,
      y = ((vert_step + 0.5) * y_step) + gutter - 8,
      w = x_step - gutter,
      h = 16,
    }

    local bgObject = {
      type = "rectangle",
      fillColor = {},
      strokeColor = {},
      frame = size,
    }
    backgroundCanvas[i] = bgObject

    local canvaObj = {
      type = "text",
      text = keysComb[i],
      textSize = 16,
      textAlignment = "center",
      textColor = { green = 1 },
      frame = sizeText,
    }
    textCanvas[i] = canvaObj
  end

  removedElements = 0
  backgroundCanvas:show()
  backgroundCanvas:alpha(0.5)
  textCanvas:show()
end

local function clearScreen()
  backgroundCanvas:hide()
  textCanvas:hide()
  typedText = ""
end

hs.hotkey.bind(HYPER, "N", function()
  if lastMouseScript ~= 'large_screen' then
    lastMouseScript = 'large_screen'
    backgroundCanvas = nil
    textCanvas = nil
  end
  hotkeyMode.enable()
  paintScreen(50, 22, 3)
end)

hs.hotkey.bind(HYPER, "E", function()
  if lastMouseScript ~= 'small_screen' then
    lastMouseScript = 'small_screen'
    backgroundCanvas = nil
    textCanvas = nil
  end
  hotkeyMode.enable()
  paintScreen(18, 10, 2)
end)

hotkeyMode.hotkey.bind({}, "Escape", function()
  hotkeyMode.disable()
  typedText = ""
  clearScreen()
end)

local function endScript(early)
  if early then
    hs.alert.show("no match found")
  end
  clearScreen()
  hotkeyMode.disable()
end

local function hotkeyHandler(letter)
  return function()
    typedText = typedText .. letter -- append new letter

    if typedText:len() > typedTextLength then
      endScript(true)
      return
    end

    if typedText:len() == typedTextLength then
      for i, text in ipairs(keysComb) do -- for each canvas
        if typedText == text then
          endScript(false)
          local frame = textCanvas[i].frame
          hs.mouse.absolutePosition(SavedScreen:localToAbsolute({ x = frame.x + frame.w / 2, y = frame.y + frame.h / 2 }))
          return
        end
      end
    end
    -- for i, text in ipairs(threeKeyComb) do -- for each canvas
    -- 	if typedText:sub(1, typedText:len()) ~= text:sub(1, typedText:len()) then -- check if letter match
    -- 		print("should not show: " .. text)
    -- 		backgroundCanvas[i] = { type = "rectangle", action = "skip" }
    -- 		textCanvas[i] = { type = "text", action = "skip" }
    -- 		-- backgroundCanvas:removeElement(hotkeyI - removedElements)
    -- 		-- textCanvas:removeElement(hotkeyI - removedElements)
    -- 	end
    -- end
    -- if #textCanvas:canvasElements() == 0 then
    -- 	endScrip(true)
    -- end
  end
end

for _, key in ipairs(keys) do
  hotkeyMode.hotkey.bind({}, key, hotkeyHandler(key))
end
