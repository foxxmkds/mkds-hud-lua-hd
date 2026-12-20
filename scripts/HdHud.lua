-- Build the display from the recorder's vector widgets. Only Race.step advances time.
local Draw, Font, Controls, item = ...

local function flash(t)
  local phase = t % 16
  if phase < 4 then return 0xffffffff end
  if phase >= 8 and phase < 12 then return 0xff5a5aff end
  return 0xffc600ff
end

local function results(d, frame, labels)
  local function offset(index)
    return math.max(0, math.floor(13.5 * (160 + 4*index - frame.time_lap)))
  end
  Font.timer(d:at(offset(0), 0), frame.final_timer, false, flash(frame.time_lap), labels)
  for i = 1, frame.totallaps do
    Font.resultsRow(d:at(offset(i), 48 + 32*(i-1)), i, frame.lap_timer[i], labels)
  end
end

return function(api, settings, frame)
  if not frame then return end
  local root = Draw.new(api, settings, frame.fade)
  local opts, t = settings.MISC, frame.time_lap
  local finished = frame.finished_run and t >= 128

  local pad = root:widget("input_display", 1)
  if pad and (not finished or not opts.disable_input_display_after_finish_race) then
    Controls.buttons(pad, frame.keys, settings.INPUT_DISPLAY_COLORS)
  end
  if finished then
    local board = root:widget("final_time", 2)
    if board and t >= 140 then results(board, frame, opts.show_time_label_on_final_time) end
    return
  end

  local slot = root:widget("item_roulette", 2)
  if slot then item(slot, frame.shroom) end
  local counter = root:widget("lap_counter", 2)
  if counter then
    local blink = frame.lap > 1 and t < 120 and t%12 > 7 and not frame.finished_run
    Font.counter(counter, frame.lap, frame.totallaps, blink)
  end
  local timer = root:widget("timer", 2)
  if timer then
    local split = frame.lap > 1 and t < 128
    local index = frame.finished_run and frame.lap or frame.lap-1
    local value = split and frame.lap_timer[index] or frame.current_timer
    Font.timer(timer, value, split, split and flash(t) or 0xffffffff, opts.show_time_label_on_timer)
  end
  local speed = root:widget("speedometer", 2)
  if speed then Font.speed(speed, frame.real_speed, opts) end
  local bar = root:widget("boost", 1)
  if bar then Controls.boost(bar, frame.boost, frame.prb, settings.BOOST_COLORS) end
end
