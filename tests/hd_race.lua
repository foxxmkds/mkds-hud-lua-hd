-- From the project root: lua tests/hd_race.lua
dofile("scripts/Memory.lua")
dofile("scripts/Config.lua")

local ram, writes, buttons
local main, race, kart, item = 0x02010000, 0x02100000, 0x02110000, 0x02120000
local version, screen = 0x023FFA8C, 0x02031458
local function reader(bytes, signed)
  return function(address)
    assert(address >= 0x02000000 and address <= 0x02400000 - bytes)
    local value = 0
    for i = bytes - 1, 0, -1 do value = value * 256 + (ram[address + i] or 0) end
    if signed and value >= 256 ^ bytes / 2 then value = value - 256 ^ bytes end
    return value
  end
end
local function writer(bytes)
  return function(address, value)
    assert(not writes[address], "duplicate RAM write")
    writes[address] = {bytes, value}
  end
end
memory = {
  readbyte = reader(1), readbytesigned = reader(1, true),
  readword = reader(2), readwordsigned = reader(2, true),
  readdword = reader(4), readdwordsigned = reader(4, true),
  writebyte = writer(1), writeword = writer(2), writedword = writer(4)
}
joypad = {get = function(port) assert(port == 1) return buttons end}
bit = bit or {band = function(value, mask) return math.floor(value / mask) % 2 * mask end}

local function put(address, value, bytes)
  for i = 0, (bytes or 4) - 1 do
    ram[address + i] = value % 256
    value = math.floor(value / 256)
  end
end
local function setup(code)
  ram, buttons = {}, {left = true, right = true, A = true}
  put(version, code)
  put(0x02000B54, main)
  put(screen, 0x300)
  put(code == Memory.K and 0x0216F9A0 or main + 0x62DC, race)
  put(main + 0xB9D8, kart)
  put(main + 0xC90C, item)
  put(main + 0xC544, 3, 1)
  put(main + 0x6270, -12, 2)
  put(race + 8, 0x07010002)
  put(race + 0x18, 123)
  put(race + 0x20, 0x19000007)
  put(race + 0x34, 0x0B0203E7)
  put(kart + 0x4B, 0xA1, 1)
  put(kart + 0x238, -3, 1)
  put(kart + 0x80, -200)
  put(item + 0x54, 2, 1)
end

local Race = dofile("scripts/HdRace.lua")
local function step()
  writes = {}
  return Race.step(Config.Settings)
end
local function expect(address, bytes, value)
  local w = writes[address]
  assert(w and w[1] == bytes and w[2] == value, string.format("wrong write at %08X", address))
  writes[address] = nil
end

-- Check the complete write set, including relocation and Korea's fixed addresses.
Config.Settings.ORIGINAL_HUD.timer = true
for _, code in ipairs({0x50434D41, 0x45434D41, 0x4A434D41, 0x4B434D41}) do
  setup(code)
  local korean = code == 0x4B434D41
  if korean then put(screen, 0xFFFFFFFF) end
  local first = assert(step())
  assert(first.lap == 1 and first.totallaps == 3 and first.time_lap == 123)
  assert(first.prb == true and first.finished_run == false and first.boost == -3)
  assert(first.fade == -12 and first.shroom == 2 and first.real_speed == 0)
  assert(first.current_timer == " 1:07:002" and first.final_timer == " 2:11:999")
  assert(#first.lap_timer == 3 and first.lap_timer[1] == " 0:25:007")
  expect(korean and 0x020B9130 or 0x020BC284, 1, 0)
  expect(korean and 0x020B7604 or 0x020BA6F8, 1, 0)
  expect(korean and 0x020B6DC4 or 0x020B9E64, 1, 0)
  expect(korean and 0x020B8584 or 0x020BB694, 1, 1)
  expect(korean and 0x020CD07C or 0x020D0720, 1, 0)
  expect(korean and 0x020762C8 or 0x02077610, 4, 0x1C71)
  expect(korean and 0x020884C8 or 0x0208A0A8, 2, 2730)
  assert(next(writes) == nil)
end

-- Buttons and telemetry must come from the same emulated frame.
setup(Memory.E)
local first = step()
put(kart + 0x80, 100)
put(kart + 0x84, 100000)
put(kart + 0x88, -400)
put(kart + 0x4B, 0x80, 1)
put(main + 0xB96C, 1, 1)
put(race + 0x18, 124)
buttons = {B = true}
assert(step() == first)
assert(step() == first)
local pending = Race.pending()
assert(pending == Race.pending() and pending ~= first)
local second = step()
assert(pending == second, "drawing before and after the sample must agree")
assert(first.keys.left and first.keys.right and first.keys.A)
assert(second.keys.B and second.finished_run and not second.prb)
assert(second.time_lap == 124 and second.real_speed == 500)
put(kart + 0x80, 360100)
step()
step()
assert(step().real_speed == 0)

-- Invalid races clear history, reject writes and never dereference stray pointers.
for _, bad in ipairs({
  {version, 0}, {version, 0x12345678}, {0x02000B54, 0x023FFFFC},
  {main + 0x62DC, 0}, {main + 0x62DC, 0x023FFFCC}, {main + 0xB9D8, 0x01FFFFFC},
  {main + 0xB9D8, 0x023FFDC8}, {main + 0xC544, 0}, {main + 0xC544, 6}, {main + 0xC53C, 4}
}) do
  setup(Memory.E)
  put(bad[1], bad[2])
  assert(step() == nil and Race.pending() == nil and next(writes) == nil)
end
setup(Memory.E)
put(main + 0xC544, 5, 1)
put(main + 0xC53C, 5, 1)
put(main + 0xC90C, 0x023FFFAC)
put(race + 0x30, 0x010A0001)
put(screen, 0x8004)
local restarted = step()
assert(restarted.lap == 5 and restarted.lap_timer[5] == "10:01:001")
assert(restarted.real_speed == 0 and restarted.shroom == -1 and next(writes) == nil)

put(screen, 0x2C0)
Config.Settings.HACKS.aspect_ratio = "native"
step()
expect(0x020775D0, 4, 5461)
expect(0x0208A068, 2, 1794)
Config.Settings.HACKS.aspect_ratio = "21:9"
step()
expect(0x020775D0, 4, 9556)
assert(not writes[0x0208A068])
print("HD race adapter passed (" .. _VERSION .. ")")
