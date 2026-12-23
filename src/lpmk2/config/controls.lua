local press = require "src.lpcommon.lib.launchnik.press"

-- The controls of the Launchpad MK2, in the numbers the codec knows them by
-- (see lib/midi/address.lua): the pads 11 at the bottom left to 88 at the top
-- right, the scene buttons 19 at the bottom to 89 at the top, and the buttons
-- of the top row 91 to 98, from Up to Mixer (see GLOSSARY.md).
--
-- Its buttons are in the places of those of the Launchpad Mini [MK3], but its
-- Shift layer (see src/lpcommon/lib/surface/shiftLayer.lua) is laid out in its
-- own way: with Shift held, the scene buttons are, from the top, nothing,
-- the clear, duplicate and quantise buttons, the function select buttons for
-- stop, mute and solo, and nothing, and Up is Launchnik's record button; the
-- pads of the bottom row are the function buttons. Controls on the Shift
-- layer have numbers that no pad or button of the surface sends.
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
  -- the second, third and fourth scene buttons from the top, with Shift held
  clear = 115,
  duplicate = 116,
  quantise = 114,
  -- Session
  setup = 95,
  -- the surface has no logo that lights up: Session shows the mode colour
  logo = 95,
  -- User 1 and User 2, which do nothing and are dark
  unused = { 96, 97 },
  -- with Shift held, the pads of the bottom row are the function buttons
  firstFunctionButton = 101,
  -- with Shift held, the fifth, sixth and seventh scene buttons from the top
  -- are the function select buttons, for stop, mute and solo; pressing the one
  -- that is lit chooses live, as on the Launchpad Pro [MK3]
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
    -- Record Arm, kept free for another use, as on the Launchpad Pro [MK3]
    [19] = false,
    [91] = 110,
  },
}
