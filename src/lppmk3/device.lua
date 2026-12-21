local const = require "src.lppmk3.config.constants"
local controls = require "src.lppmk3.config.controls"
local midi = require "src.lppmk3.lib.midi._"

-- What sets the Launchpad Pro [MK3] apart from the other Launchpads; the codec and its
-- parts in src/lpcommon are made from it.
return {
  id = "LPPMK3",
  name = "Novation Launchpad Pro [MK3]",
  const = const,
  controls = controls,
  midi = midi,
  prepareForUse = function()
    return {
      -- turn on programmer mode
      midi.makeSysexEvent "0e 01",
    }
  end,
  releaseFromUse = function()
    return {
      -- turn off programmer mode
      midi.makeSysexEvent "0e 00",
    }
  end,
}
