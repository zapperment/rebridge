local press = require "src.lpcommon.lib.launchnik.press"

-- The controls of the Launchpad Mini, which came before the [MK3] generation,
-- in the numbers the codec knows them by (the device turns what its surface
-- sends into them, see lib/midi/address.lua): the pads 11 at the bottom left
-- to 88 at the top right, the scene buttons to their right 19 at the bottom to
-- 89 at the top, and the buttons of the top row 91 to 98, from Up to Mixer
-- (see GLOSSARY.md).
--
-- Launchnik has more buttons than sixteen, so the rest are on the Shift
-- layer (see src/lpcommon/lib/surface/shiftLayer.lua): pads and buttons that
-- are another control while Shift is held. Those controls have numbers that
-- no pad or button of the surface sends.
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
  -- while record mode is on or a track is recording, Up shows the light of
  -- Launchnik's record button without Shift too
  playShowsRecording = true,
  -- the button with the arrow pointing down
  fillIn = 92,
  -- User 1 and User 2, the sixth and seventh buttons of the top row; with Shift held, the
  -- seventh is the quantise button
  clear = 96,
  duplicate = 97,
  quantise = 114,
  -- Session
  setup = 95,
  -- the surface has no logo that lights up: Session shows the mode colour
  logo = 95,
  -- with Shift held, the pads of the bottom row are the function buttons
  firstFunctionButton = 101,
  -- with Shift held, the lowest three scene buttons are the function select
  -- buttons, in the order of the caption of the lowest one: Stop, Solo, Mute
  functionSelectButtons = {
    [111] = press.functionStop,
    [112] = press.functionSolo,
    [113] = press.functionMute,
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
    [39] = 111,
    [29] = 112,
    [19] = 113,
    [91] = 110,
    [97] = 114,
  },
}
