local const = require "src.config.constants"
local tbl = require "src.lib.table._"

-- what the Launchpad codecs have in common; each device
-- adds its own in its config/constants.lua
return tbl.merge(const, {
  -- the codec version, shared by all the Launchpads: the version of Launchnik
  -- the codecs work with, exactly, during Launchnik's pre-release phase; it
  -- changes only when the codecs change. The version in the codec definitions
  -- (src/reason/codecs/novation/Launchpad for Launchnik*.luacodec) follows it,
  -- with dN as the third number
  softwareVersion = "1.0.0d56",
  -- the MIDI ports of the codec: the Launchpad itself and, in the dev version
  -- only, the log
  ports = {
    surface = 1,
    log = 2,
  },
  -- how many lights a launch button has: unlit, then dim, vibrant and flashing
  -- for each of Launchnik's 14 colours
  launchButtonLightCount = 43,
  colourBehaviour = {
    static = 1,
    flashing = 2,
    pulsing = 3,
  }
})
