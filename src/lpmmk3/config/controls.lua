-- The controls of the Launchpad Mini [MK3] in programmer mode. Its pads and
-- buttons send the same numbers as those of the Launchpad X (see
-- src/lpx/config/controls.lua), but its Shift layer (see
-- src/lpcommon/lib/surface/shiftLayer.lua) is laid out like that of the
-- Launchpad MK2 (see src/lpmk2/config/controls.lua): with Shift held, the
-- second, third and fourth scene buttons from the top are the clear,
-- duplicate and quantise buttons, Up is Launchnik's record button and the
-- pads of the bottom row are the function buttons. The lowest scene button,
-- the only one with a caption, Stop Solo Mute, is the function cycle button,
-- which steps through the functions, as in Ableton Live. Every other button is dark and does nothing
-- while Shift is held. Controls on the Shift layer have numbers that no pad
-- or button of the surface sends.
return {
  -- User, the last button of the top row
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
  -- the Session button, which shows the mode colour, as the logo does; in
  -- programmer mode, holding it does not open the surface's own setup
  setup = 95,
  setupShowsMode = true,
  -- the Novation logo, which shows the mode colour
  logo = 99,
  -- Drums and Keys, which do nothing and are dark
  unused = { 96, 97 },
  -- with Shift held, the pads of the bottom row are the function buttons
  firstFunctionButton = 101,
  -- no function has a button of its own: with Shift held, the lowest scene
  -- button steps through stop, solo, mute and live
  functionSelectButtons = {},
  functionCycle = 111,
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
    [49] = false,
    [39] = false,
    [29] = false,
    [19] = 111,
    [91] = 110,
    [92] = false,
    [93] = false,
    [94] = false,
    [95] = false,
  },
}
