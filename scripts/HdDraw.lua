-- Widget coordinates are local to the configured anchor on the top screen.
-- The host rasterizes the final geometry at the framebuffer resolution.
local Draw = {}
Draw.__index = Draw

function Draw.new(api, settings, fade)
  local screen = settings.SCREEN_SIZE
  api.canvas(screen.width, screen.height, "top")
  local brightness = math.min(16, math.max(0, 16 + fade)) / 16
  return setmetatable({
    api = api, settings = settings, brightness = brightness,
    x = 0, y = 0, sx = 1, sy = 1, skew = 0
  }, Draw)
end

function Draw:at(x, y, sx, sy, skew)
  return setmetatable({
    api = self.api, brightness = self.brightness,
    x = self.x + x * self.sx + y * self.skew, y = self.y + y * self.sy,
    sx = self.sx * (sx or 1), sy = self.sy * (sy or sx or 1),
    skew = self.skew * (sy or sx or 1) + self.sx * (skew or 0)
  }, Draw)
end

function Draw:widget(name, baseScale)
  local w = self.settings.CUSTOM_HUD[name]
  if not w.visible then return end
  return self:at(w.position.x, self.settings.SCREEN_SIZE.height + w.position.y, w.scale / baseScale)
end

function Draw:color(value)
  if type(value) == "string" then value = assert(tonumber(value:gsub("^#", ""), 16), "Invalid HUD color") end
  if self.brightness == 1 or not value then return value end
  local function dim(divisor)
    return math.floor(math.floor(value / divisor) % 256 * self.brightness + 0.5)
  end
  return dim(16777216) * 16777216 + dim(65536) * 65536 + dim(256) * 256 + value % 256
end

function Draw:paint(value)
  if type(value) ~= "table" then return self:color(value) end
  return {self.y + value[1] * self.sy, self.y + value[2] * self.sy,
          self:color(value[3]), self:color(value[4]), self:color(value[5])}
end

function Draw:path(contours, fill, stroke, width)
  local paths = {}
  for i, points in ipairs(contours) do
    local path = {}
    for j = 1, #points, 2 do
      path[j] = self.x + points[j] * self.sx + points[j+1] * self.skew
      path[j+1] = self.y + points[j+1] * self.sy
    end
    paths[i] = path
  end
  self.api.path(paths, self:paint(fill), self:color(stroke), width and width * math.min(self.sx, self.sy))
end

function Draw:ellipse(x, y, w, h, fill, stroke, width)
  self.api.ellipse(self.x+x*self.sx, self.y+y*self.sy, w*self.sx, h*self.sy,
                   self:paint(fill), self:color(stroke), width and width*self.sx)
end

function Draw:rect(x, y, w, h, fill, radius, stroke, width)
  self.api.rect(self.x+x*self.sx, self.y+y*self.sy, w*self.sx, h*self.sy,
                self:paint(fill), self:color(stroke), width and width*self.sx, radius and radius*self.sx)
end

return Draw
