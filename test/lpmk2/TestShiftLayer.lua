local test = require "test.lib._"
local lu = test.luaUnit
local const = require "src.lpcommon.config.constants"
local items = require "src.lpcommon.config.items"
local colours = require "src.lpcommon.lib.colour.config"
local launchnik = require "src.lpcommon.lib.launchnik._"
local device = require "src.lpmk2.device"
local makeHarness = require "test.lpcommon.surfaceHarness"

-- The Shift layer of the Launchpad MK2 (see src/lpmk2/GLOSSARY.md): with
-- Mixer (place 98) held, the pads of the bottom row are the function buttons;
-- the scene buttons are, from the top, nothing (89), the clear button (79),
-- the duplicate button (69), the quantise button (59) and the function select
-- buttons for stop (49), mute (39) and solo (29), and nothing (19); Up (91)
-- is Launchnik's record button. User 1 (96) and User 2 (97) do nothing.
-- Without Mixer, the bottom row and the scene buttons are always what they
-- are on the other Launchpads.
TestShiftLayerLPMK2 = {}

local state = launchnik.state
local press = launchnik.press
local makeColourEvent = device.midi.makeColourEvent
local surface = makeHarness(device)
local pulsing = const.colourBehaviour.pulsing

local function setTime(ms)
  remote.mock "get_time_ms":impl(function()
    return ms
  end)
end

-- presses the button at the place given and lets go of it
local function tap(place)
  local handled = surface.button(place, 127)
  surface.button(place, 0)
  return handled
end

-- the events among those given that go to the place given
local function eventsAt(events, place)
  local prefix = string.sub(makeColourEvent(place, colours.off), 3, 5)
  local found = {}
  for _, event in ipairs(events) do
    if string.sub(event, 3, 5) == prefix then
      table.insert(found, event)
    end
  end
  return found
end

function TestShiftLayerLPMK2:setUp()
  surface.reset()
  setTime(0)
end

function TestShiftLayerLPMK2:tearDown()
  surface.reset()
end

function TestShiftLayerLPMK2:testWithoutShiftTheBottomRowIsLaunchButtons()
  state.present[press.buttonIndex(3, 8)] = true
  lu.assertTrue(surface.pad(13, 127))
  lu.assertEquals(surface.handledInputs()[1], { time_stamp = 0, item = items.track3selection.index, value = 8 })
end

function TestShiftLayerLPMK2:testWithShiftTheBottomRowIsTheFunctionButtons()
  state.present[press.buttonIndex(3, 1)] = true
  state["function"] = press.functionMute
  surface.holdShift(true)
  lu.assertTrue(surface.pad(13, 127))
  lu.assertEquals(surface.handledInputs(), { { time_stamp = 0, item = items.track3mute.index, value = 1 } })
end

function TestShiftLayerLPMK2:testWithShiftTheFunctionSelectButtonsChooseTheFunction()
  for place, func in pairs({ [49] = press.functionStop, [39] = press.functionMute, [29] = press.functionSolo }) do
    surface.reset()
    state["function"] = func == press.functionStop and press.functionMute or press.functionStop
    surface.holdShift(true)
    lu.assertTrue(tap(place))
    lu.assertEquals(surface.handledInputs(), { { time_stamp = 0, item = items["function"].index, value = func } })
  end
end

-- the function buttons are on the bottom row only while Mixer is held, also
-- after a function has been chosen
function TestShiftLayerLPMK2:testTheBottomRowIsTheFunctionButtonsOnlyWithShift()
  state.present[press.buttonIndex(3, 1)] = true
  state.present[press.buttonIndex(3, 8)] = true
  state["function"] = press.functionStop
  surface.holdShift(true)
  tap(39)
  surface.holdShift(false)
  state["function"] = press.functionMute
  remote.clearMocks()
  surface.pad(13, 127)
  lu.assertEquals(surface.handledInputs()[1], { time_stamp = 0, item = items.track3selection.index, value = 8 })
end

-- the lit function select button chooses live, as on Launchnik's panel
function TestShiftLayerLPMK2:testTheLitFunctionSelectButtonChoosesLive()
  for place, func in pairs({ [49] = press.functionStop, [39] = press.functionMute, [29] = press.functionSolo }) do
    surface.reset()
    state["function"] = func
    surface.holdShift(true)
    lu.assertTrue(tap(place))
    lu.assertEquals(surface.handledInputs(), { { time_stamp = 0, item = items["function"].index, value = press.functionLive } })
  end
end

-- without Shift, every scene button launches its scene
function TestShiftLayerLPMK2:testWithoutShiftTheSceneButtonsLaunchScenes()
  for scene = 1, 8 do
    surface.reset()
    for track = 1, 8 do
      state.present[press.buttonIndex(track, scene)] = true
    end
    surface.button((9 - scene) * 10 + 9, 127)
    lu.assertEquals(surface.handledInputs()[1], { time_stamp = 0, item = items.track1selection.index, value = scene })
  end
end

-- the top and the bottom one, Volume and Record Arm
function TestShiftLayerLPMK2:testWithShiftTheTopAndBottomSceneButtonsDoNothing()
  for place, scene in pairs({ [89] = 1, [19] = 8 }) do
    surface.reset()
    for track = 1, 8 do
      state.present[press.buttonIndex(track, scene)] = true
    end
    state["function"] = press.functionStop
    surface.holdShift(true)
    lu.assertTrue(tap(place))
    lu.assertEquals(surface.handledInputs(), {})
  end
end

function TestShiftLayerLPMK2:testWithShiftTheSecondSceneButtonIsTheClearButton()
  surface.holdShift(true)
  lu.assertTrue(tap(79))
  lu.assertEquals(surface.handledInputs(), { { time_stamp = 0, item = items.setup.index, value = press.setupClearMode } })
end

function TestShiftLayerLPMK2:testWithShiftTheThirdSceneButtonIsTheDuplicateButton()
  surface.holdShift(true)
  lu.assertTrue(tap(69))
  lu.assertEquals(surface.handledInputs(), { { time_stamp = 0, item = items.setup.index, value = press.setupSourcePicking } })
end

function TestShiftLayerLPMK2:testWithShiftTheFourthSceneButtonIsTheQuantiseButton()
  state.cvModes[1][1] = press.cvModeRecNRun
  state.live[1] = true
  surface.holdShift(true)
  lu.assertTrue(tap(59))
  lu.assertEquals(surface.handledInputs(), { { time_stamp = 0, item = items.setup.index, value = press.setupQuantiseMode } })
end

-- in clip picking, the quantise button leads to quantise setup
function TestShiftLayerLPMK2:testWithShiftTheFourthSceneButtonOpensQuantiseSetup()
  state.cvModes[1][1] = press.cvModeRecNRun
  state.live[1] = true
  state.setup = press.setupClipPicking
  surface.holdShift(true)
  tap(59)
  lu.assertEquals(surface.handledInputs(), { { time_stamp = 0, item = items.setup.index, value = press.setupQuantiseSetup } })
end

-- a double-tap with Shift held for both taps: the first enters clear mode,
-- the second leaves it and tells Launchnik to undo
function TestShiftLayerLPMK2:testADoubleTapOfTheClearButtonUndoes()
  surface.holdShift(true)
  tap(79)
  state.setup = press.setupClearMode
  setTime(150)
  remote.clearMocks()
  tap(79)
  lu.assertEquals(surface.handledInputs(), {
    { time_stamp = 0, item = items.setup.index, value = press.setupLaunchMode },
    { time_stamp = 0, item = items.duplicate.index, value = press.undoOf(0) },
  })
end

function TestShiftLayerLPMK2:testADoubleTapOfTheQuantiseButtonBakes()
  state.cvModes[1][1] = press.cvModeRecNRun
  state.live[1] = true
  surface.holdShift(true)
  tap(59)
  state.setup = press.setupQuantiseMode
  setTime(150)
  remote.clearMocks()
  tap(59)
  local inputs = surface.handledInputs()
  lu.assertEquals(inputs[1], { time_stamp = 0, item = items.setup.index, value = press.setupLaunchMode })
  lu.assertEquals(inputs[2], { time_stamp = 0, item = items.duplicate.index, value = press.bakeOf(0) })
end

-- a second tap without Shift is a press of the scene button: in clear mode,
-- it clears the scene
function TestShiftLayerLPMK2:testASecondTapWithoutShiftClearsTheScene()
  for track = 1, 8 do
    state.present[press.buttonIndex(track, 2)] = true
  end
  surface.holdShift(true)
  tap(79)
  surface.holdShift(false)
  state.setup = press.setupClearMode
  setTime(150)
  remote.clearMocks()
  tap(79)
  local cleared = false
  for _, input in ipairs(surface.handledInputs()) do
    if input.item == items.track1clip2switches.index then
      cleared = true
    end
  end
  lu.assertTrue(cleared)
end

-- Up is Reason's play button and, with Shift held, Launchnik's record button;
-- the surface has none for Reason's recording
function TestShiftLayerLPMK2:testUpIsPlayAndWithShiftLaunchniksRecordButton()
  lu.assertTrue(tap(91))
  lu.assertEquals(surface.handledInputs(), { { time_stamp = 0, item = items.playButton.index, value = 1 } })
  remote.clearMocks()
  state.recordState = press.recordOff
  state.live[1] = true
  surface.holdShift(true)
  lu.assertTrue(tap(91))
  lu.assertEquals(surface.handledInputs(), { { time_stamp = 0, item = items.recordmode.index, value = 1 } })
end

function TestShiftLayerLPMK2:testUserButtonsDoNothing()
  for _, shifted in ipairs({ false, true }) do
    surface.reset()
    surface.holdShift(shifted)
    tap(96)
    tap(97)
    lu.assertEquals(surface.handledInputs(), {})
  end
end

-- with Shift held, the scene buttons show the lights of the buttons they
-- stand for, and Up the light of Launchnik's record button; letting go of
-- Shift brings back the scene buttons and the play button
function TestShiftLayerLPMK2:testShiftShowsTheButtonsOfTheShiftLayer()
  surface.report {
    setup = 0,
    playButton = 1,
    recordstate = press.recordOff,
    -- a track in Rec'n'Run mode, so that the quantise button is lit
    track1live = 1,
    scene2light = 4,
    scene8light = 4,
  }
  local events = surface.deliver()
  lu.assertEquals(eventsAt(events, 91), { makeColourEvent(91, colours.green.vibrant, pulsing) })
  lu.assertEquals(eventsAt(events, 79), { makeColourEvent(79, colours.red.dim) })
  lu.assertEquals(eventsAt(events, 19), { makeColourEvent(19, colours.red.dim) })

  surface.holdShift(true)
  events = surface.deliver()
  lu.assertEquals(eventsAt(events, 89), { makeColourEvent(89, colours.off) })
  lu.assertEquals(eventsAt(events, 79), { makeColourEvent(79, colours.white.dim) })
  lu.assertEquals(eventsAt(events, 69), { makeColourEvent(69, colours.white.dim) })
  lu.assertEquals(eventsAt(events, 59), { makeColourEvent(59, colours.white.dim) })
  -- none of the function select buttons is lit in its colour: live, which a
  -- song opens with, is chosen
  for _, place in ipairs({ 49, 39, 29 }) do
    lu.assertEquals(eventsAt(events, place), { makeColourEvent(place, colours.white.dim) })
  end
  lu.assertEquals(eventsAt(events, 19), { makeColourEvent(19, colours.off) })
  lu.assertEquals(eventsAt(events, 91), { makeColourEvent(91, colours.white.dim) })

  -- what changes on the Shift layer shows right away
  surface.report { setup = press.setupClearMode }
  events = surface.deliver()
  lu.assertEquals(eventsAt(events, 79), { makeColourEvent(79, colours.red.vibrant) })

  surface.holdShift(false)
  events = surface.deliver()
  lu.assertEquals(eventsAt(events, 79), { makeColourEvent(79, colours.red.dim) })
  lu.assertEquals(eventsAt(events, 91), { makeColourEvent(91, colours.green.vibrant, pulsing) })
end

-- with Mixer held, the bottom row shows the function buttons' lights and the
-- function select buttons the function; letting go of Mixer brings back the
-- launch buttons' lights, whatever function is chosen
function TestShiftLayerLPMK2:testShiftShowsTheFunctionButtons()
  surface.report {
    setup = 0,
    ["function"] = press.functionMute,
    track3clip8light = 1 * 3 + 1 + 1,
    track3functionlight = 2,
  }
  local events = surface.deliver()
  lu.assertEquals(eventsAt(events, 13), { makeColourEvent(13, colours.red.vibrant, pulsing) })
  surface.holdShift(true)
  events = surface.deliver()
  lu.assertEquals(eventsAt(events, 13), { makeColourEvent(13, colours.yellow.vibrant) })
  lu.assertEquals(eventsAt(events, 39), { makeColourEvent(39, colours.yellow.vibrant) })
  lu.assertEquals(eventsAt(events, 49), { makeColourEvent(49, colours.white.dim) })
  lu.assertEquals(eventsAt(events, 29), { makeColourEvent(29, colours.white.dim) })
  surface.holdShift(false)
  events = surface.deliver()
  lu.assertEquals(eventsAt(events, 13), { makeColourEvent(13, colours.red.vibrant, pulsing) })
end

-- while record mode is on, Up is static red, and while a track records, it
-- flashes red, without Mixer too; then it shows the play button again
function TestShiftLayerLPMK2:testUpShowsRecordModeAndRecordingWithoutShift()
  local flashing = const.colourBehaviour.flashing
  local flashingRed = {
    makeColourEvent(91, colours.red.dim),
    makeColourEvent(91, colours.red.vibrant, flashing),
  }
  surface.report { setup = 0, playButton = 1, recordstate = press.recordOff }
  local events = surface.deliver()
  lu.assertEquals(eventsAt(events, 91), { makeColourEvent(91, colours.green.vibrant, pulsing) })

  surface.report { recordmode = 1, recordstate = press.recordOn }
  events = surface.deliver()
  lu.assertEquals(eventsAt(events, 91), { makeColourEvent(91, colours.red.vibrant) })

  surface.report { recordstate = press.recordRecording }
  events = surface.deliver()
  lu.assertEquals(eventsAt(events, 91), flashingRed)
  -- the transport going on changes nothing meanwhile
  surface.report { playButton = 1 }
  lu.assertEquals(eventsAt(surface.deliver(), 91), {})

  -- with Mixer held, it shows the same, as Launchnik's record button
  surface.holdShift(true)
  lu.assertEquals(eventsAt(surface.deliver(), 91), flashingRed)
  surface.holdShift(false)
  lu.assertEquals(eventsAt(surface.deliver(), 91), flashingRed)

  -- once the take is over it is static again, until record mode is off
  surface.report { recordstate = press.recordOn }
  lu.assertEquals(eventsAt(surface.deliver(), 91), { makeColourEvent(91, colours.red.vibrant) })
  surface.report { recordmode = 0, recordstate = press.recordOff }
  events = surface.deliver()
  lu.assertEquals(eventsAt(events, 91), { makeColourEvent(91, colours.green.vibrant, pulsing) })
end

-- without Mixer, Up stays Reason's play button in record mode
function TestShiftLayerLPMK2:testUpPlaysInRecordMode()
  surface.report { setup = 0, recordmode = 1, recordstate = press.recordOn }
  remote.clearMocks()
  tap(91)
  lu.assertEquals(surface.handledInputs(), { { time_stamp = 0, item = items.playButton.index, value = 1 } })
end

