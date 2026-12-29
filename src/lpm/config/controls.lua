local press = require "src.lpcommon.lib.launchnik.press"

-- The controls of the Launchpad Mini, the original and the MK2, in the
-- numbers the codec knows them by (the device turns what its surface sends
-- into them, see lib/midi/address.lua): the pads 11 at the bottom left
-- to 88 at the top right, the scene buttons to their right 19 at the bottom to
-- 89 at the top, and the buttons of the top row 91 to 98, from Up to Mixer
-- (see GLOSSARY.md).
--
-- Launchnik has more buttons than sixteen, so the rest are on the Shift
-- layer (see src/lpcommon/lib/surface/shiftLayer.lua): pads and buttons that
-- are another control while Shift is held. Those controls have numbers that
-- no pad or button of the surface sends. The layout is that of the Launchpad
-- MK2 (src/lpmk2/config/controls.lua).
return {
  -- Mixer, the last button of the top row
  shift = 98,
  -- the buttons with the arrows pointing left and right
  back = 93,
  forward = 94,
  -- the button with the arrow pointing up, Reason's play button; with Shift
  -- held it is Launchnik's record button. The surface has no button for
  -- Reason's recording
  play = 91,
  launchnikRecord = 110,
  -- the button with the arrow pointing down
  fillIn = 92,
  -- with Shift held, the second to fourth scene buttons from the top
  clear = 115,
  duplicate = 116,
  quantise = 114,
  -- Session
  setup = 95,
  -- the surface has no logo that lights up: Session says whether Launchnik is
  -- in launch mode
  logo = 95,
  -- User 1 and User 2, which do nothing, and Mixer, which has no light
  unused = { 96, 97, 98 },
  -- with Shift held, the pads of the bottom row are the function buttons
  firstFunctionButton = 101,
  -- with Shift held, the fifth to seventh scene buttons are the function
  -- select buttons, as they are captioned: Stop, Mute and Solo
  functionSelectButtons = {
    [111] = press.functionStop,
    [112] = press.functionMute,
    [113] = press.functionSolo,
  },
  -- in clear mode, duplicate mode and quantise mode the scene buttons show
  -- their scenes and the pads of the bottom row their clips with Shift held,
  -- too, so the function select buttons and the function buttons, which cannot
  -- be seen then, do nothing
  clipsShowWithShift = true,
  shiftLayer = {
    [11] = 101,
    [12] = 102,
    [13] = 103,
    [14] = 104,
    [15] = 105,
    [16] = 106,
    [17] = 107,
    [18] = 108,
    -- the top and the bottom scene button do nothing, but show their scenes
    -- in clear mode, duplicate mode and quantise mode (see
    -- remote/deliverMidi/lights.lua)
    [89] = 117,
    [79] = 115,
    [69] = 116,
    [59] = 114,
    [49] = 111,
    [39] = 112,
    [29] = 113,
    [19] = 118,
    [91] = 110,
  },
}
