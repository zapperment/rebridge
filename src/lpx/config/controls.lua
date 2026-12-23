local press = require "src.lpcommon.lib.launchnik.press"

-- The controls of the Launchpad X in programmer mode. The pads send notes 11
-- at the bottom left to 88 at the top right, the scene buttons to their right
-- the control change that continues the numbering of the pads in their row,
-- and the buttons of the top row control changes 91 to 98, from Up to Capture
-- MIDI (see GLOSSARY.md).
--
-- Its Shift layer (see src/lpcommon/lib/surface/shiftLayer.lua) is laid out
-- like that of the Launchpad MK2 (see src/lpmk2/config/controls.lua): with
-- Shift held, the scene buttons are, from the top, nothing, the clear,
-- duplicate and quantise buttons, the function select buttons for stop, mute
-- and solo, and nothing; the pads of the bottom row are the function buttons.
-- Launchnik's record button is not on the Shift layer, as it has a button of
-- its own. Controls on the Shift layer have numbers that no pad or button of
-- the surface sends.
return {
  -- Custom, the last button but one of the top row
  shift = 97,
  -- the buttons with the arrows pointing left and right
  back = 93,
  forward = 94,
  -- the button with the arrow pointing up, Reason's play button. The surface
  -- has no button for Reason's recording
  play = 91,
  -- Capture MIDI, the last button of the top row, captioned with the circle
  -- of a record button
  launchnikRecord = 98,
  -- the button with the arrow pointing down
  fillIn = 92,
  -- the second, third and fourth scene buttons from the top, with Shift held
  clear = 115,
  duplicate = 116,
  quantise = 114,
  -- the Session button, which shows the mode colour, as the logo does; in
  -- programmer mode, holding it does not open the surface's own setup
  setup = 95,
  setupShowsMode = true,
  -- the Novation logo, which shows the mode colour
  logo = 99,
  -- Note, which does nothing and is dark
  unused = { 96 },
  -- with Shift held, the pads of the bottom row are the function buttons
  firstFunctionButton = 101,
  -- with Shift held, the fifth, sixth and seventh scene buttons from the top
  -- are the function select buttons, for stop, mute and solo, as their
  -- captions say; pressing the one that is lit chooses live
  functionSelectButtons = {
    [111] = press.functionStop,
    [112] = press.functionMute,
    [113] = press.functionSolo,
  },
  shiftLayer = {
    [11] = 101,
    [12] = 102,
    [13] = 103,
    [14] = 104,
    [15] = 105,
    [16] = 106,
    [17] = 107,
    [18] = 108,
    [89] = false,
    [79] = 115,
    [69] = 116,
    [59] = 114,
    [49] = 111,
    [39] = 112,
    [29] = 113,
    -- Record Arm, kept free for another use, as on the Launchpad MK2
    [19] = false,
  },
}
