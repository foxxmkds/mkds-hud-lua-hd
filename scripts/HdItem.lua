-- The original one-item vector shape, with compact layouts for 2 and 3 items.
local function curve(path, cx, cy, dx, dy, x, y)
  local x0, y0 = path[#path-1], path[#path]
  for i = 1, 24 do
    local t, u = i/24, 1-i/24
    path[#path+1] = u^3*x0 + 3*u*u*t*cx + 3*u*t*t*dx + t^3*x
    path[#path+1] = u^3*y0 + 3*u*u*t*cy + 3*u*t*t*dy + t^3*y
  end
end

local cap = {10,37}
curve(cap, 10,25, 23,11, 38,11)
curve(cap, 53,11, 66,25, 66,37)
curve(cap, 66,43.5, 61,45, 56,44)
curve(cap, 44,41.8, 32,41.8, 20,44)
curve(cap, 15,45, 10,43.5, 10,37)

-- Side highlights follow the cap's curved edge.
local left = {10,37}
curve(left, 10,31.8, 12.6,26.2, 16.7,21.6)
curve(left, 20.1,27.3, 17.4,37.7, 10,37)
local right = {}
for i = 1, #left, 2 do right[i], right[i+1] = 76-left[i], left[i+1] end

local spots = {15, 39, 0xffffffff, 0xffffffff, 0xdfd2d7ff}
local function mushroom(d)
  d:ellipse(10, 20, 56, 35, 0x844120ff)
  d:ellipse(19.8, 38, 36.4, 27.8, 0x9f682cff)
  d:ellipse(22, 39, 32, 25, {43, 64, 0xad6524ff, 0xffdc83ff, 0xfff283ff})
  for _, x in ipairs({28, 42.2}) do
    d:ellipse(x, 46.6, 5.5, 11.1, 0x562e20ff)
    d:ellipse(x+2, 48.2, 1.9, 4.2, 0xffffffff)
  end
  d:path({cap}, {11, 44, 0xff5532ff, 0xff280aff, 0xac3800ff})
  d:ellipse(22, 15.7, 32, 23.2, spots)
  d:path({left, right}, spots)
end

return function(d, count)
  if count < 0 or count > 3 then return end
  d = d:at(1, 1)
  d:rect(0, 0, 76, 76, 0x6baadcff, 6.5)
  d:rect(0, 0, 74.5, 74.5, 0xffffffff, 6.5)
  d:rect(2.2, 2.2, 71.5, 71.5, 0xb7e2ffff, 5)
  d:rect(4, 4, 68, 68, 0x030304ff, 4)
  if count == 1 then
    mushroom(d)
  elseif count == 2 then
    mushroom(d:at(1, 1, .61))
    mushroom(d:at(29, 28, .61))
  elseif count == 3 then
    mushroom(d:at(17, 0, .55))
    mushroom(d:at(1, 33, .55))
    mushroom(d:at(33, 33, .55))
  end
end
