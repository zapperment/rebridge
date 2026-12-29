local launchnik = require "src.lpcommon.lib.launchnik._"
local surface = require "src.lpcommon.lib.surface._"
local transport = require "src.lpcommon.lib.state._"

-- makes what the codec calls regularly to work out the lights (see
-- lib/surface/makeLight.lua) of a device that has rules of its own for them
-- (device.lightsOf, the Launchpad Mini, see
-- src/lpm/remote/deliverMidi/lights.lua) rather than those of launchnik.lua
-- and transport.lua. The device says what every control shows; what differs
-- from what the control showed before is delivered. A control it says
-- nothing about is dark, as all of them are to begin with.
return function(device)
  local function differs(light, before)
    return light.colour ~= before.colour or light.behaviour ~= before.behaviour
  end
  local dark = surface.makeLight(nil, 0)

  return function()
    local state = launchnik.state
    local shown = device.lightsOf(state, transport.get "transport.playing" == true)
    local lights = {}
    for control = 1, 127 do
      local light = shown[control] or dark
      if differs(light, state.shownLights[control] or dark) then
        table.insert(lights, surface.makeLight(control, light.colour, light.behaviour))
      end
    end
    state.shownLights = shown
    return lights
  end
end
