local items = require "src.lpcommon.config.items"
local state = require "src.lpcommon.lib.state._"

-- makes the handler of presses of the play and record buttons of the device
-- given, and of its click button, on surfaces that have one
return function(device)
  local playButton = device.controls.play
  local recordButton = device.controls.record
  local clickButton = device.controls.click

  return function(input)
    if input.pad then
      return false
    end
    if input.control == playButton then
      if input.value > 0 then
        -- Reason's "Play" remotable can only start playback (trig),
        -- so when Reason is already playing, trigger "Stop" instead
        local item = state.get "transport.playing" and items.stopButton or items.playButton
        remote.handle_input({ time_stamp = input.time_stamp, item = item.index, value = 1 })
      end
      return true
    end
    if recordButton and input.control == recordButton then
      if input.value > 0 then
        -- Reason's "Record" remotable is a toggle, a press flips it
        remote.handle_input({ time_stamp = input.time_stamp, item = items.recordButton.index, value = 1 })
      end
      return true
    end
    if clickButton and input.control == clickButton then
      if input.value > 0 then
        -- Reason's "Click On/Off" remotable is a toggle, a press flips it
        remote.handle_input({ time_stamp = input.time_stamp, item = items.clickButton.index, value = 1 })
      end
      return true
    end
    return false
  end
end
