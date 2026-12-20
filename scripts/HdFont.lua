-- Outlines from the recorder, in logical units. Inner contours use even-odd fill.
local Font = {}
local white, black = 0xffffffff, 0x000000ff
local orange = {2, 23, 0xffed94ff, 0xff963fff, 0xff4116ff}

local function hole(x, y, w, h, r)
  local points = {}
  for corner, center in ipairs({{x+w-r, y+r}, {x+w-r, y+h-r}, {x+r, y+h-r}, {x+r, y+r}}) do
    for i = 0, 4 do
      local angle = (corner - 2 + i/4) * math.pi/2
      points[#points+1] = center[1] + r * math.cos(angle)
      points[#points+1] = center[2] + r * math.sin(angle)
    end
  end
  return points
end

local digits = {
  ["0"] = {
    {6,2, 10,2, 14,6, 14,20, 10,24, 6,24, 2,20, 2,6},
    hole(6.15,7.3,3.7,11.4, .75)
  },
  ["1"] = {
    {3,7, 8,2, 12,2, 12,24, 7.4,24, 7.4,10, 3,11}
  },
  ["2"] = {
    {2,2, 11,2, 14,5, 14,11.2, 6.6,18.3, 14,18.3, 14,24, 4.4,24, 2,21.6, 2,16.3, 9.5,9.3, 9.5,7.4, 2,7.4}
  },
  ["3"] = {
    {2,2, 11,2, 14,5, 14,10.5, 11.4,12.7, 14,15.2, 14,20.2, 10.3,24, 2,24, 2,18.7, 9.4,18.7, 9.4,15.1, 6,15.1, 6,10.7, 9.4,10.7, 9.4,7.3, 2,7.3}
  },
  ["4"] = {
    {3.2,2, 8,2, 6.2,15, 8.5,15, 8.5,9.7, 12.7,9.7, 12.7,15, 14.5,15, 14.5,19.7, 12.7,19.7, 12.7,24, 8.4,24, 8.4,19.7, 1.4,19.7, 1.4,15.1}
  },
  ["5"] = {
    {3,2, 14,2, 14,7.3, 6.8,7.3, 6.6,10.2, 11.4,10.2, 14,12.9, 14,20.1, 10.2,24, 2,24, 2,18.7, 9.4,18.7, 9.4,15, 2,15}
  },
  ["6"] = {
    {7.8,2, 13.6,2, 7.7,10, 11.6,10, 14,12.5, 14,20.2, 10.3,24, 5.6,24, 2,20.2, 2,10.8},
    hole(6.1,14.4,3.8,5.1, .6)
  },
  ["7"] = {
    {2,2, 14,2, 14,10.3, 9.1,24, 4.2,24, 9.5,9.7, 9.5,7.1, 6.3,7.1, 6.3,10.3, 2,10.3}
  },
  ["8"] = {
    {5.5,2, 10.5,2, 14,5.4, 14,10.5, 11.6,13, 14,15.3, 14,20.4, 10.4,24, 5.6,24, 2,20.4, 2,15.3, 4.4,13, 2,10.5, 2,5.4},
    hole(6.1,6.1,3.8,4.6, .75),
    hole(6.1,15.2,3.8,4.6, .75)
  },
  ["9"] = {
    {5.6,2, 10.4,2, 14,5.7, 14,15.2, 8.6,24, 2.8,24, 8.6,15.8, 4.6,15.8, 2,13.2, 2,5.7},
    hole(6.1,6.5,3.8,5.1, .6)
  },
  [":"] = {
    hole(5.8,5.9,4.4,4.4, .65),
    hole(5.8,15.9,4.4,4.4, .65)
  },
  ["."] = {
    hole(5.8,19.6,4.4,4.4, .65)
  },
}

local labels = {
  time = {
    {2,2, 18,2, 18,8, 13,8, 13,24, 7,24, 7,8, 2,8},
    {21,2, 27,2, 27,24, 21,24},
    {30,24, 30,2, 35,2, 40,11.3, 45,2, 50,2, 50,24, 44.5,24, 44.5,13.3, 40,20.2, 35.5,13.3, 35.5,24},
    {53,2, 68,2, 68,7.5, 58.6,7.5, 58.6,10.7, 66.5,10.7, 66.5,15.4, 58.6,15.4, 58.6,18.6, 68,18.6, 68,24, 53,24}
  },
  lap = {
    {2,2, 8,2, 8,18.3, 16,18.3, 16,24, 2,24},
    {19,24, 19,11, 25,2, 30,2, 36,11, 36,24, 30.8,24, 30.8,21, 24.2,21, 24.2,24},
    {24.2,15.8, 24.2,11.9, 27.5,7.3, 30.8,11.9, 30.8,15.8},
    {39,2, 51,2, 55,6, 55,13, 51,17, 44.7,17, 44.7,24, 39,24},
    {44.7,7, 49.6,7, 49.6,12.1, 44.7,12.1}
  },
  speed = {
    {2,6, 6,6, 6,15.3, 10.5,11.7, 15.9,11.7, 9.9,17.4, 15.9,24, 10.2,24, 6,19.2, 6,24, 2,24},
    {18.5,11.7, 34,11.7, 36,13.7, 36,24, 32,24, 32,16, 29.2,16, 29.2,24, 25.3,24, 25.3,16, 22.5,16, 22.5,24, 18.5,24},
    {39,24, 44.5,6, 48.7,6, 43.2,24},
    {51,6, 55,6, 55,11.7, 61.8,11.7, 64,13.9, 64,24, 59.8,24, 59.8,16, 55,16, 55,24, 51,24}
  }
}

local laps = {
  {
    {2,8, 9,2, 14,2, 14,24, 8,24, 8,10.2, 2,13}
  },
  {
    {1,7, 6,2, 13,2, 17,6, 17,11, 8,19, 17,19, 17,24, 1,24, 1,19, 11.2,9.5, 11.2,7.2, 8.5,7.2, 5,10.6}
  },
  {
    {1,6, 5,2, 13,2, 17,6, 17,10, 14,13, 17,16, 17,20, 13,24, 4.5,24, 1,20.5, 4.4,17.1, 7,19, 11.4,19, 11.4,15.5, 7,15.5, 7,10.5, 11.4,10.5, 11.4,7.1, 7,7.1, 4.5,9.1}
  },
}

function Font.numbers(d, text, x, y, color)
  for i = 1, #text do
    local glyph = digits[text:sub(i, i)]
    if glyph then
      d:at(x+1+18*(i-1), y+1):path(glyph, color or white, black, 4)
    end
  end
end

function Font.timer(d, value, isLap, color, label)
  if label then d:at(1, 1):path(isLap and labels.lap or labels.time, color, black, 4) end
  Font.numbers(d, value, 77, 0, color)
end

function Font.resultsRow(d, i, value, label)
  if label then
    d:at(-17, 1):path(labels.lap, white, black, 4)
    Font.numbers(d, tostring(i), 41, 0)
  end
  Font.numbers(d, value, 77, 0)
end

function Font.counter(d, lap, total, blink)
  d:at(4, 1, .97, .93, -.15):path(labels.lap, orange, black, 4)
  if not blink then
    local current = laps[lap] or digits[tostring(lap)]
    d:at(71, 1, 1.4, 1.2, -.2):path(current, orange, black, 3.8)
  end
  d:at(101, 8):path({{0,22, 9,2, 14,2, 5,22}}, white, black, 4)
  Font.numbers(d:at(101, 8, .88, .90), tostring(total), 19, 0)
end

function Font.speed(d, distance, options)
  local speed = math.floor(distance / 360 * 100 + .5) / 100
  local value = options.show_kmh_decimals and string.format("%6.2f", speed)
                                         or string.format("%6d", math.floor(speed))
  if options.show_slash_on_kmh then
    Font.numbers(d, value, 0, 0)
    d:at(113, 1):path(labels.speed, white, black, 4)
  else
    local k, m, h = labels.speed[1], labels.speed[2], labels.speed[4]
    Font.numbers(d, value, 12, 0)
    d:at(125, 1):path({k,m}, white, black, 4)
    d:at(113, 1):path({h}, white, black, 4)
  end
end

return Font
