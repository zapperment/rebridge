local press = require "src.lpcommon.lib.launchnik.press"

-- The control changes of the surface's round buttons in programmer layout
-- that the codec uses, other than the scene buttons, which are the same as on
-- the Launchpad Pro [MK3]. The pads send notes 11 at the bottom left to 88 at
-- the top right, the scene buttons the control change that continues the
-- numbering of the pads in their row. The buttons are laid out as the user
-- guide, docs/launchnik-manuals/launchpad-pro.md, describes them.
return {
  -- the top button of the left-hand column
  shift = 80,
  -- with Shift held, a pad shows its clip in Launchnik's big display
  -- instead of launching it
  shiftShows = true,
  -- with Shift held, Clear and Duplicate enter Launchnik's clear mode and
  -- duplicate mode with patterns
  shiftWithPatterns = true,
  -- the buttons with the arrows of the top row: up is Reason's play button,
  -- down the fill-in button, left and right the back and forward buttons
  play = 91,
  fillIn = 92,
  back = 93,
  forward = 94,
  -- the surface's own Setup button sends nothing in programmer layout, so the
  -- Session button in the top row stands for Launchnik's setup button; it
  -- shows the mode colour, as the logo does
  setup = 95,
  setupShowsMode = true,
  -- the buttons of the left-hand column below Shift, with the captions
  -- printed on them: Click switches Reason's metronome on and off, Undo tells
  -- Launchnik to undo the last recording, Delete, Quantise and Duplicate are
  -- Launchnik's clear, quantise and duplicate buttons, and Record is
  -- Launchnik's record button. The surface has no button for Reason's
  -- recording
  click = 70,
  undo = 60,
  clear = 50,
  quantise = 40,
  duplicate = 30,
  launchnikRecord = 10,
  -- Double, in the left-hand column, and Note, Device and User, in the top
  -- row, which do nothing and are dark
  unused = { 20, 96, 97, 98 },
  -- the LED on the front edge of the surface, which shows the mode colour
  logo = 99,
  -- there is only one row of buttons beneath the grid, which send 1 to 8:
  -- they are the function buttons
  firstFunctionButton = 1,
  -- the surface has no function select buttons of its own: they are the
  -- function buttons printed Track Select, Mute, Solo and Stop Clip with
  -- Shift held, and have numbers that none of its buttons send
  functionSelectButtons = {
    [112] = press.functionLive,
    [113] = press.functionMute,
    [114] = press.functionSolo,
    [118] = press.functionStop,
  },
  -- while Shift is held, the row beneath the grid is the function select
  -- buttons, its other buttons dark (see
  -- src/lpcommon/lib/surface/shiftLayer.lua)
  shiftLayer = {
    [1] = false,
    [2] = 112,
    [3] = 113,
    [4] = 114,
    [5] = false,
    [6] = false,
    [7] = false,
    [8] = 118,
  },
}
