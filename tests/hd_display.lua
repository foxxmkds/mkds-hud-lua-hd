-- Run from the repository root with Lua 5.1 or later. No game files needed.
dofile("scripts/Config.lua")
local Font = dofile("scripts/HdFont.lua")
local Draw = dofile("scripts/HdDraw.lua")
local controls = dofile("scripts/HdControls.lua")
local display = assert(loadfile("scripts/HdHud.lua"))(Draw, Font, controls, dofile("scripts/HdItem.lua"))
local settings = Config.Settings
local frame = {
  lap = 2, totallaps = 3, fade = 0, finished_run = false, shroom = 1,
  time_lap = 16, keys = {A = true, R = true, up = true, right = true},
  boost = 120, prb = true, real_speed = 40140,
  current_timer = " 0:27:500", final_timer = " 1:18:500",
  lap_timer = {" 0:26:000", " 0:27:000", " 0:25:500", " 0:25:000", " 0:24:000"}
}

local calls, timers, rows, lap
local api = {version = 1}
for _, name in ipairs({"canvas", "rect", "path", "ellipse"}) do
  api[name] = function(...)
    local args = {...}
    if name == "path" then
      for _, path in ipairs(args[1]) do
        assert(#path >= 6 and #path%2 == 0)
        for _, n in ipairs(path) do assert(n >= -65536 and n <= 65536) end
      end
    end
    args.kind = name
    calls[#calls+1] = args
  end
end

local timer, row, counter = Font.timer, Font.resultsRow, Font.counter
function Font.timer(d, value, isLap, color, label)
  timers[#timers+1] = {d.x, value, isLap, color, label}
  timer(d, value, isLap, color, label)
end
function Font.resultsRow(d, index, value, label)
  rows[index] = {d.x, d.y, value}
  row(d, index, value, label)
end
function Font.counter(d, current, total, blink)
  lap = {current, total, blink}
  counter(d, current, total, blink)
end

local function draw(t)
  calls, timers, rows, lap = {}, {}, {}, nil
  frame.time_lap = t
  display(api, settings, frame)
  assert(calls[1].kind == "canvas" and calls[1][1] == 640 and calls[1][2] == 360)
end

calls = {}
display(api, settings, nil)
assert(#calls == 0)
draw(16)
assert(timers[1][2] == frame.lap_timer[1] and timers[1][3] and timers[1][4] == 0xffffffff)
assert(calls[#calls-1][3] == 201 and calls[#calls-1][5] == 0xff0000ff)
assert(calls[#calls][2] == 0xff8000ff)
draw(119)
assert(lap[3])
draw(120)
assert(not lap[3])
draw(127)
assert(timers[1][3])
draw(128)
assert(timers[1][2] == frame.current_timer and not timers[1][3])

-- Use the same coordinates as the bitmap editor, including negative top-screen Y.
settings.CUSTOM_HUD.timer.position.x = 322
settings.MISC.show_time_label_on_timer = false
settings.MISC.show_kmh_decimals = true
settings.MISC.show_slash_on_kmh = false
frame.prb, frame.boost, frame.fade = false, 3, -8
settings.BOOST_COLORS.normal_fill = "#ffffff80"
draw(128)
assert(timers[1][1] == 322 and not timers[1][5])
assert(calls[#calls-1][3] == 7 and calls[#calls-1][5] == 0x80808080)
frame.fade, frame.boost = 0, 0
for i = 0, 3 do
  frame.shroom = i
  draw(128)
  local caps = 0
  for _, c in ipairs(calls) do
    if c.kind == "path" and type(c[2]) == "table" and c[2][3] == 0xff5532ff then caps = caps + 1 end
  end
  assert(caps == i and calls[#calls][2] == 0x222222ff)
end

frame.finished_run, frame.lap, frame.totallaps = true, 5, 5
draw(8)
assert(timers[1][2] == frame.lap_timer[5] and timers[1][4] == 0xff5a5aff)
assert(lap[1] == 5 and lap[2] == 5 and not lap[3])
for _, t in ipairs({128,139}) do
  draw(t)
  assert(#calls == 1 and #timers == 0)
end
draw(140)
assert(timers[1][1] == 650 and timers[1][2] == frame.final_timer)
assert(#rows == 5 and rows[1][1] == 704)
draw(180)
assert(timers[1][1] == 380 and #rows == 5 and rows[5][1] == 380 and rows[5][2] == 198)
settings.CUSTOM_HUD.final_time.visible = false
draw(180)
assert(#calls == 1)
settings.MISC.disable_input_display_after_finish_race = false
draw(180)
assert(#calls > 1 and #timers == 0)
print("HD display passed (" .. _VERSION .. ")")
