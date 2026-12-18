local const = require "src.lpp.config.constants"
local controls = require "src.lpp.config.controls"
local midi = require "src.lpp.lib.midi._"

-- What sets the Launchpad Pro apart from the other Launchpads; the codec and its
-- parts in src/lpcommon are made from it.
return {
  id = "LPP",
  name = "Novation Launchpad Pro",
  const = const,
  controls = controls,
  midi = midi,
  -- the user picks the MIDI channel of the programmer layout on the surface's
  -- setup page; the codec lights the pads and buttons by SysEx message, which
  -- has no channel, and takes their presses on any channel
  anyMidiChannel = true,
  prepareForUse = function()
    return {
      -- standalone mode, rather than Ableton Live mode, and in it the
      -- programmer layout
      midi.makeSysexEvent "21 01",
      midi.makeSysexEvent "2c 03",
    }
  end,
  releaseFromUse = function()
    return {
      -- back to the note layout, which the surface starts with
      midi.makeSysexEvent "2c 00",
    }
  end,
}
