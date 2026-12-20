-- Exercise the public entry from a different working directory if given a path.
local file = arg[1] or "hud_hd.lua"
local after, draw
local calls, width, height = 0
local function shape() calls = calls + 1 end
gui = {register = function(f) draw = f end}
emu = {registerafter = function(f) after = f end}
local success, message = pcall(dofile, file)
assert(not success and message:find("gui.hd v1", 1, true))
assert(not draw and not after)
gui.hd = {
  version = 1, path = shape, rect = shape, ellipse = shape,
  canvas = function(w, h, screen) width, height = w, h; assert(screen == "top") end
}
local game, main, race, kart = 0, 0x02010000, 0x02020000, 0x02030000
local function read(a)
  if a == 0x023ffa8c then return game end
  if a == 0x02000b54 then return main end
  if a == main + 0x62dc then return race end
  if a == main + 0xb9d8 then return kart end
  if a == main + 0xc544 then return 3 end
  return 0
end
local writes = 0
local function write() writes = writes + 1 end
memory = {
  readbyte = read, readbytesigned = read, readword = read, readwordsigned = read,
  readdword = read, readdwordsigned = read,
  writebyte = write, writeword = write, writedword = write
}
joypad = {get = function() return {X=true, left=true} end}
bit = {band = function() return 0 end}

-- Simulate a partial editor configuration without touching a real config file.
local open = io.open
io.open = function(path, mode)
  if path:match("config%.json$") then
    return {
      read = function() return '{"CUSTOM_HUD":{"timer":{"visible":false}}}' end,
      close = function() end
    }
  end
  return open(path, mode)
end
dofile(file)
io.open = open
assert(not Config.Settings.CUSTOM_HUD.timer.visible)
assert(Config.Settings.CUSTOM_HUD.timer.position.x == 388)
after()
draw()
assert(calls == 0 and writes == 0)
game = 0x45434d41
after()
draw()
assert(width == 640 and height == 360 and calls > 0 and writes == 7)
local first = calls
draw()
assert(calls == 2*first and writes == 7)
game = 0
after()
draw()
assert(calls == 2*first and writes == 7)
print("HD entry passed (" .. _VERSION .. ")")
