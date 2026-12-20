-- Recording entry point. The original bitmap HUD and editor remain in hud_script.lua.
assert(gui and gui.hd and gui.hd.version == 1,
       "HD mode requires DeSmuME WiDeScreen with gui.hd v1. Use hud_script.lua for the classic HUD.")

local source = debug.getinfo(1, "S").source
local directory = source:match("^@(.+[/\\])") or ""
local function script(name)
  return directory .. "scripts/" .. name .. ".lua"
end

dofile(script("json"))
dofile(script("Config"))
dofile(script("Memory"))
local Race = dofile(script("HdRace"))
local draw = assert(loadfile(script("HdHud")))(
  dofile(script("HdDraw")), dofile(script("HdFont")),
  dofile(script("HdControls")), dofile(script("HdItem")))

-- Partial overrides use the same positions and palettes as the editor.
local function merge(defaults, overrides)
  for key, value in pairs(overrides) do
    if type(defaults[key]) == "table" and type(value) == "table" then
      merge(defaults[key], value)
    elseif defaults[key] ~= nil then
      defaults[key] = value
    end
  end
end

local file = io.open(directory .. "config.json", "r")
if file then
  local contents = file:read("*a")
  file:close()
  merge(Config.Settings, json.parse(contents))
end

local frame
-- Windows AVI and single-core previews draw inside NDS_exec, before the
-- after callback. Stage the next buffered snapshot there as well. GTK3
-- always draws after the sample, so it only needs the second callback.
if emu.registerbefore then
  emu.registerbefore(function() frame = Race.pending() end)
end
emu.registerafter(function() frame = Race.step(Config.Settings) end)
gui.register(function() draw(gui.hd, Config.Settings, frame) end)
