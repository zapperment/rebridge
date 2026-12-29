local const = require "src.lpcommon.config.constants"
local hex = require "src.lib.hex._"
local address = require "src.lpm.lib.midi.address"

-- The surface keeps two copies of what its LEDs show and, once told to flash
-- (see ../../device.lua), shows them in turn. A light says which copies it
-- is written to:
local flags = {
  -- both, so that it stands still
  [const.colourBehaviour.static] = 12,
  -- one, with the other one cleared: it alternates between the colour given
  -- and dark
  [const.colourBehaviour.pulsing] = 8,
}

-- makes the event that lights the pad or button at the place given (see
-- address.lua) in the colour given (see ../../config/colours.lua); nothing
-- for a place the surface has nothing at
return function(place, colour, behaviour)
  local status, number = address.addressOf(place)
  if not status then
    return nil
  end
  local velocity = colour + flags[behaviour or const.colourBehaviour.static]
  return remote.make_midi(hex.decToHex(status) .. " " .. hex.decToHex(number) .. " " .. hex.decToHex(velocity))
end
