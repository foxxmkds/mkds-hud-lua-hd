-- Sample after emulation. The GUI may repaint the same frame more than once.
local Race = {}
local older, latest
local var = Memory.variable

local function validPointer(address, size)
  return address >= 0x02000000 and address <= 0x02400000 - size and address % 4 == 0
end

local function timer(address)
  return string.format("%2d:%02d:%03d", memory.readbyte(address + 2),
                       memory.readbyte(address + 3), memory.readword(address))
end

-- Only change presentation. The Korean version uses fixed screen addresses.
local function presentation(settings)
  if Memory.version ~= Memory.K then
    local offset = memory.readdword(Memory.VPOINTERS.SCREEN)
    if offset > 0x8000 or offset % 4 ~= 0 then return end
  end

  local hud = settings.ORIGINAL_HUD or {}
  Memory.writeVariable(var.hud_lapcount, hud.lap_counter and 1 or 0)
  Memory.writeVariable(var.hud_item, hud.item_roulette and 1 or 0)
  Memory.writeVariable(var.hud_player, hud.player_position and 1 or 0)
  Memory.writeVariable(var.hud_timer, hud.timer and 1 or 0)
  Memory.writeVariable(var.hud_final_time, hud.final_time and 1 or 0)

  local ratio = settings.HACKS and settings.HACKS.aspect_ratio or "widescreen"
  if ratio == "native" or ratio == "original" or ratio == "4:3" then
    Memory.writeVariable(var.aspect_ratio, 5461)
    Memory.writeVariable(var.hud_aspect_ratio, 1794)
  elseif ratio == "widescreen" or ratio == "wide" or ratio == "16:9" then
    Memory.writeVariable(var.aspect_ratio, 0x1C71)
    Memory.writeVariable(var.hud_aspect_ratio, 2730)
  elseif ratio == "21:9" then
    Memory.writeVariable(var.aspect_ratio, math.floor(5461 * 3 * 21 / 4 / 9))
  end
end

local function sample()
  Memory.setVersion()
  local version = Memory.version
  if version ~= Memory.E and version ~= Memory.U and version ~= Memory.J and version ~= Memory.K then
    return nil
  end
  local main = memory.readdword(Memory.VPOINTERS.MAIN)
  if not validPointer(main, 0xC910) then return nil end
  local addresses = Memory.getPointerAddresses()
  local race = memory.readdword(addresses[1])
  local kart = memory.readdword(addresses[2])
  local item = memory.readdword(addresses[3])
  if not validPointer(race, 0x38) or not validPointer(kart, 0x23C) then return nil end

  local lap = memory.readbyte(main + var.lap.offset)
  local laps = memory.readbyte(main + var.totallaps.offset)
  if laps < 1 or laps > 5 or lap > laps then return nil end
  local times = {}
  for i = 1, laps do times[i] = timer(race + 0x20 + (i - 1) * 4) end
  return {
    version = version, main = main, race = race, kart = kart,
    lap = math.max(1, lap), totallaps = laps, time_lap = memory.readdword(race + 0x18),
    finished_run = Memory.readVariable(var.finished_run) == 1,
    fade = Memory.readVariable(var.fade),
    current_timer = timer(race + 8), lap_timer = times, final_timer = timer(race + 0x34),
    prb = bit.band(memory.readbyte(kart + 0x4B), 32) ~= 0,
    boost = memory.readbytesigned(kart + 0x238),
    shroom = validPointer(item, 0x55) and memory.readbyte(item + 0x54) or -1,
    x = memory.readdwordsigned(kart + 0x80), z = memory.readdwordsigned(kart + 0x88),
    real_speed = 0, keys = joypad.get(1)
  }
end

-- The next frame is already buffered. Reading it never samples memory or
-- advances the queue, even if a frontend requests more than one redraw.
function Race.pending()
  return older
end

function Race.step(settings)
  local frame = sample()
  if not frame then
    older, latest = nil, nil
    return nil
  end
  presentation(settings)

  -- Prime both slots on entry so the first frame is immediately visible.
  if not latest or frame.version ~= latest.version or frame.main ~= latest.main
      or frame.race ~= latest.race or frame.kart ~= latest.kart then
    older, latest = frame, frame
    return frame
  end

  -- Use floating-point products even on Lua versions with integer arithmetic.
  local dx, dz = frame.x - latest.x, frame.z - latest.z
  local distance = math.sqrt(1.0 * dx * dx + 1.0 * dz * dz)
  if distance < 360000 then frame.real_speed = distance end

  local visible = older
  older, latest = latest, frame
  return visible
end

return Race
