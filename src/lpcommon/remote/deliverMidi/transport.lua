local const = require "src.lpcommon.config.constants"
local state = require "src.lpcommon.lib.state._"
local col = require "src.lpcommon.lib.colour._"
local launchnik = require "src.lpcommon.lib.launchnik._"
local surface = require "src.lpcommon.lib.surface._"
local recordLight = require "src.lpcommon.remote.deliverMidi.recordLight"

local pulsing = const.colourBehaviour.pulsing

-- makes what the codec calls regularly to work out the lights (see
-- lib/surface/makeLight.lua) of the play button of the device given: dim
-- and static while stopped, bright and pulsing while playing; and of its
-- click button, on surfaces that have one: dim white while Reason's
-- metronome is off, like the other buttons beside it, vibrant yellow while
-- it is on, static either way, so as not to draw the eye from the interval
-- meter; each change is delivered once
--
-- On a surface whose play button is Launchnik's record button with Shift
-- held (controls.playShowsRecording, all but the Launchpad Pros and the
-- Launchpad X), the play button shows the light of Launchnik's record button
-- while record mode is on or a track is recording, without Shift too.
return function(device)
  local makeLight = surface.makeLight
  local playButton = device.controls.play
  local clickButton = device.controls.click
  local playShowsRecording = device.controls.playShowsRecording == true

  local function playLight()
    local playing = state.get "transport.playing"
    local colour = playing and col.config.green.vibrant or col.config.green.dim
    return makeLight(playButton, colour, playing and pulsing or nil)
  end

  return function()
    local events = {}
    local launchnikState = launchnik.state

    local playingChanged = state.hasChanged "transport.playing"
    if playingChanged then
      state.update "transport.playing"
    end

    local shownRecordLight = launchnikState.playButtonRecordLight
    local recordKey = nil
    if playShowsRecording and recordLight.isRed(launchnikState) then
      recordKey = recordLight.key(launchnikState)
    end
    launchnikState.playButtonRecordLight = recordKey
    if recordKey then
      if recordKey ~= shownRecordLight then
        for _, light in ipairs(recordLight.lights(playButton, recordKey)) do
          table.insert(events, light)
        end
      end
    elseif playingChanged or shownRecordLight then
      table.insert(events, playLight())
    end

    if clickButton and state.hasChanged "transport.click" then
      local click = state.update "transport.click"
      table.insert(events, makeLight(clickButton, click and col.config.yellow.vibrant or col.config.white.dim))
    end

    return events
  end
end
