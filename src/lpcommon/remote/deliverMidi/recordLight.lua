local const = require "src.lpcommon.config.constants"
local col = require "src.lpcommon.lib.colour._"
local launchnik = require "src.lpcommon.lib.launchnik._"
local surface = require "src.lpcommon.lib.surface._"

local press = launchnik.press

-- The light of Launchnik's record button, which the record state says: dark
-- where a press cannot enter record mode (also while no track can record,
-- when a press only shows an alert box in Launchnik), dim white while a press
-- enters record mode, vibrant red in record mode and while recording,
-- flashing red while a record clip is armed; dark while no Launchnik is
-- mapped.
local recordLight = {}

-- what the record button shows for the state given, as a key that tells one
-- light from another: "off", "ready", "red" or "armed"
function recordLight.key(state)
  if not state.mapped or state.recordState == press.recordInactive or state.recordState == press.recordNoTrack then
    return "off"
  end
  if state.recordState == press.recordReady then
    return "ready"
  end
  if state.recordState == press.recordArmed then
    return "armed"
  end
  return "red"
end

-- whether Launchnik is recording, from picking the record clip in record
-- mode until the recording is over
function recordLight.isRecording(state)
  return state.mapped and (state.recordState == press.recordPicking or state.recordState == press.recordArmed or state.recordState == press.recordRecording)
end

-- the lights (see lib/surface/makeLight.lua) that make the control given show
-- the light with the key given; a flashing light alternates with dim red
function recordLight.lights(control, key)
  local makeLight = surface.makeLight
  if key == "ready" then
    return { makeLight(control, col.config.white.dim) }
  end
  if key == "red" then
    return { makeLight(control, col.config.red.vibrant) }
  end
  if key == "armed" then
    return {
      makeLight(control, col.config.red.dim),
      makeLight(control, col.config.red.vibrant, const.colourBehaviour.flashing),
    }
  end
  return { makeLight(control, col.config.off) }
end

return recordLight
