local Controls = {}

-- Right-angle corners of the cross, in clockwise order. Each quarter-circle
-- is sampled once when the script loads, including the four inside corners.
local function makePad()
  local a, b = 10, 29.5
  local vertices = {{-a,-b},{a,-b},{a,-a},{b,-a},{b,a},{a,a},
                    {a,b},{-a,b},{-a,a},{-b,a},{-b,-a},{-a,-a}}
  local path = {}
  for i, v in ipairs(vertices) do
    local prev, next = vertices[(i-2)%12+1], vertices[i%12+1]
    local r = i%3 == 0 and 3.8 or 3.7
    local function step(delta)
      if delta == 0 then return 0 end
      return delta < 0 and -r or r
    end
    for j = 0, 8 do
      local angle = j * math.pi/16
      for axis = 1, 2 do
        path[#path+1] = v[axis] + step(prev[axis]-v[axis]) * (1-math.sin(angle))
                               + step(next[axis]-v[axis]) * (1-math.cos(angle))
      end
    end
  end
  return {path}
end

local pad = makePad()
local wedges = {
  up = {0,0, -10,-10, -10,-26, -6,-29.5, 6,-29.5, 10,-26, 10,-10},
  right = {0,0, 10,-10, 26,-10, 29.5,-6, 29.5,6, 26,10, 10,10},
  down = {0,0, 10,10, 10,26, 6,29.5, -6,29.5, -10,26, -10,10},
  left = {0,0, -10,10, -26,10, -29.5,6, -29.5,-6, -26,-10, -10,-10}
}

local function pressed(value)
  return value == true or value == 1
end

function Controls.buttons(d, keys, colors)
  local function button(name, x, y, w, h)
    local fill = pressed(keys[name]) and colors.button_pressed or colors.button_unpressed
    local function shape(color, stroke, width)
      if w == h then d:ellipse(x, y, w, h, color, stroke, width)
      else d:rect(x, y, w, h, color, 4.3, stroke, width) end
    end
    shape(fill)
    shape(nil, colors.layout_border, 7)
    shape(nil, colors.layout_fill, 3)
  end

  button("L", 5.5, 4.5, 58, 10)
  button("R", 92.5, 4.5, 59, 10)
  button("X", 111.5, 30.5, 20, 20)
  button("B", 111.5, 78.5, 20, 20)
  button("Y", 87.5, 54.5, 20, 20)
  button("A", 135.5, 54.5, 20, 20)

  local cross = d:at(34.25, 64.5)
  cross:path(pad, colors.button_unpressed)
  local active = {}
  for _, name in ipairs({"up", "right", "down", "left"}) do
    if pressed(keys[name]) then active[#active+1] = wedges[name] end
  end
  if #active > 0 then cross:path(active, colors.button_pressed) end
  cross:path(pad, nil, colors.layout_border, 7)
  cross:path(pad, nil, colors.layout_fill, 3)
end

local bezel = {
  {1,9.5, 9.5,1, 210,1, 212,3, 212,11.5, 203.5,20, 3,20, 1,18},
  {6.5,11.3, 11.8,6, 206.5,6, 206.5,9.7, 201.2,15, 6.5,15}
}

function Controls.boost(d, frames, prb, colors)
  local border = colors.empty_border
  d:rect(6, 5, 201, 11, colors.background_fill)
  if frames > 0 then
    border = prb and colors.prb_border or colors.normal_border
    d:rect(6, 5, 1 + 2*math.min(frames, 100), 11, prb and colors.prb_fill or colors.normal_fill)
  end
  d:path(bezel, border)
end

return Controls
