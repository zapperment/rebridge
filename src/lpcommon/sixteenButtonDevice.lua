local midi = require "src.lpcommon.lib.midi._"

-- Makes the device (see src/lppmk3/device.lua) of a Launchpad with sixteen
-- buttons around its pads, the Launchpad Mini [MK3] or the Launchpad X, from
-- its id, its name, its constants and its controls. Those surfaces number
-- their pads and buttons the same way, take colours the same way and are
-- switched to programmer mode by the same message; they differ in the header
-- of their system exclusive messages and in what the codec uses their buttons
-- for.
return function(description)
  local makeSysexEvent = midi.makeSysexEvent(description.const.sysexHeader)
  return {
    id = description.id,
    name = description.name,
    const = description.const,
    controls = description.controls,
    midi = {
      makeSysexEvent = makeSysexEvent,
      makeColourEvent = midi.makeChannelColourEvent,
    },
    prepareForUse = function()
      return {
        -- turn on programmer mode
        makeSysexEvent "0e 01",
      }
    end,
    releaseFromUse = function()
      return {
        -- turn off programmer mode
        makeSysexEvent "0e 00",
      }
    end,
  }
end
