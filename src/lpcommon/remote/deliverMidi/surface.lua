local const = require "src.lpcommon.config.constants"
local surface = require "src.lpcommon.lib.surface._"
local makeDeliverTransport = require "src.lpcommon.remote.deliverMidi.transport"
local makeDeliverLaunchnik = require "src.lpcommon.remote.deliverMidi.launchnik"
local makeDeliverOwnLights = require "src.lpcommon.remote.deliverMidi.ownLights"

-- makes what the codec calls regularly, once for each of its ports, to update
-- the remote surface (Launchpad) given (see src/lppmk3/device.lua); the other
-- ports get nothing. The lights of the controls become the MIDI events of the
-- pads and buttons that show them on their way through the Shift layer.
--
-- On a surface whose setup button shows the mode colour as well as its logo
-- (controls.setupShowsMode, the Launchpad Pro, the Launchpad Pro [MK3], the
-- Launchpad Mini [MK3] and the Launchpad X), every light of the logo is also
-- one of the setup button.
--
-- A device with rules of its own for its lights (device.lightsOf, the
-- Launchpad Mini) gets those instead (see ownLights.lua).
return function(device)
  local controls = device.controls
  local mirrorLogo = controls.setupShowsMode == true and controls.setup ~= controls.logo
  local shiftLayer = surface.makeShiftLayer(device)
  if device.lightsOf then
    local deliverOwnLights = makeDeliverOwnLights(device)
    return function(port)
      if port ~= const.ports.surface then
        return {}
      end
      return shiftLayer.deliver(deliverOwnLights())
    end
  end

  local deliverTransport = makeDeliverTransport(device)
  local deliverLaunchnik = makeDeliverLaunchnik(device)

  return function(port)
    if port ~= const.ports.surface then
      return {}
    end
    local lights = deliverTransport()
    for _, light in ipairs(deliverLaunchnik()) do
      table.insert(lights, light)
      if mirrorLogo and light.control == controls.logo then
        table.insert(lights, surface.makeLight(controls.setup, light.colour, light.behaviour))
      end
    end
    return shiftLayer.deliver(lights)
  end
end
