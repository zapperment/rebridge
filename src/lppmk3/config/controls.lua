local press = require "src.lpcommon.lib.launchnik.press"

-- The control changes of the surface's round buttons in programmer mode that
-- the codec uses, other than the scene buttons. The pads send notes 11 at the
-- bottom left to 88 at the top right, the scene buttons the control change
-- that continues the numbering of the pads in their row.
return {
  shift = 90,
  -- with Shift held, a pad shows its clip in Launchnik's big display
  -- instead of launching it
  shiftShows = true,
  -- with Shift held, Clear and Duplicate enter Launchnik's clear mode and
  -- duplicate mode with patterns
  shiftWithPatterns = true,
  -- the button with the arrow pointing left, beside Shift
  back = 91,
  -- the button with the arrow pointing right, above the second column of pads
  forward = 92,
  -- the buttons in the left-hand column beside the third, fourth and fifth
  -- rows of pads from the top: Clear, Duplicate and Quantise
  clear = 60,
  duplicate = 50,
  quantise = 40,
  -- the arrow pointing down, beside the second row of pads from the top, as
  -- on the Launchpad Pro, the Launchpad MK2 and the Launchpad Mini [MK3]
  fillIn = 70,
  -- Session, in the top row, stands for Launchnik's setup button, as on the
  -- Launchpad Pro and the Launchpad MK2, and shows the mode colour, as the
  -- logo does; the surface's own Setup button, at the bottom left, does
  -- nothing
  setup = 93,
  setupShowsMode = true,
  -- the Novation logo, which shows the mode colour
  logo = 99,
  -- the function buttons, in the upper of the two rows beneath the grid, send
  -- 101 to 108
  firstFunctionButton = 101,
  -- the function select buttons, in the lower row: mute, solo and stop
  functionSelectButtons = {
    [2] = press.functionMute,
    [3] = press.functionSolo,
    [8] = press.functionStop,
  },
  -- the Play button at the bottom of the left-hand column starts and stops
  -- Reason's transport; the Record button below it, whose shifted function
  -- the surface calls Capture MIDI, stands for Launchnik's record button
  play = 20,
  launchnikRecord = 10,
  -- the buttons that do nothing and are dark: the arrow up at the top of the
  -- left-hand column and Fixed Length, beside the sixth row of pads; Note,
  -- Chord, Custom, Sequencer and Projects in the top row; and Record Arm,
  -- Volume, Pan, Sends and Device in the lower row beneath the grid
  unused = { 80, 30, 94, 95, 96, 97, 98, 1, 4, 5, 6, 7 },
}
