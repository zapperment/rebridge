local const = require "src.lpcommon.config.constants"
local col = require "src.lpcommon.lib.colour._"
local launchnik = require "src.lpcommon.lib.launchnik._"
local surface = require "src.lpcommon.lib.surface._"

local press = launchnik.press

-- The light of Launchnik's record button, which the record state says: dark
-- while the length is under one bar, when a press does nothing, dim white
-- while record mode is off, vibrant red while it is on, flashing red while a
-- track is recording; dark while no Launchnik is mapped.
local recordLight = {}

-- what the record button shows for the state given, as a key that tells one
-- light from another: "off", "ready", "flashing" or "red"
function recordLight.key(state)
  if not state.mapped or state.recordState == press.recordInactive then
    return "off"
  end
  if state.recordState == press.recordOff then
    return "ready"
  end
  if state.recordState == press.recordOn then
    return "red"
  end
  return "flashing"
end

-- whether the record button is red, flashing or not: record mode is on or a
-- track is recording
function recordLight.isRed(state)
  local key = recordLight.key(state)
  return key == "flashing" or key == "red"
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
  if key == "flashing" then
    return {
      makeLight(control, col.config.red.dim),
      makeLight(control, col.config.red.vibrant, const.colourBehaviour.flashing),
    }
  end
  return { makeLight(control, col.config.off) }
end

return recordLight
