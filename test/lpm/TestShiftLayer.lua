local test = require "test.lib._"
local lu = test.luaUnit
local items = require "src.lpcommon.config.items"
local launchnik = require "src.lpcommon.lib.launchnik._"
local device = require "src.lpm.device"
local makeHarness = require "test.lpcommon.surfaceHarness"

-- The Shift layer of the Launchpad Mini (see src/lpm/GLOSSARY.md): with
-- Mixer (place 98) held, the pads of the bottom row are the function buttons;
-- the scene buttons are, from the top, nothing (89), the clear button (79),
-- the duplicate button (69), the quantise button (59) and the function select
-- buttons for stop (49), mute (39) and solo (29), and nothing (19); Up (91)
-- is Launchnik's record button. User 1 (96) and User 2 (97) do nothing.
-- Without Mixer, the bottom row and the scene buttons are always what they
-- are on the other Launchpads.
TestShiftLayerLPM = {}

local state = launchnik.state
local press = launchnik.press
local surface = makeHarness(device)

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

function TestShiftLayerLPM:setUp()
  surface.reset()
  setTime(0)
end

function TestShiftLayerLPM:tearDown()
  surface.reset()
end

function TestShiftLayerLPM:testWithoutShiftTheBottomRowIsLaunchButtons()
  state.present[press.buttonIndex(3, 8)] = true
  lu.assertTrue(surface.pad(13, 127))
  lu.assertEquals(surface.handledInputs()[1], { time_stamp = 0, item = items.track3selection.index, value = 8 })
end

function TestShiftLayerLPM:testWithShiftTheBottomRowIsTheFunctionButtons()
  state.present[press.buttonIndex(3, 1)] = true
  state["function"] = press.functionMute
  surface.holdShift(true)
  lu.assertTrue(surface.pad(13, 127))
  lu.assertEquals(surface.handledInputs(), { { time_stamp = 0, item = items.track3mute.index, value = 1 } })
end

function TestShiftLayerLPM:testWithShiftTheFunctionSelectButtonsChooseTheFunction()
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
function TestShiftLayerLPM:testTheBottomRowIsTheFunctionButtonsOnlyWithShift()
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
function TestShiftLayerLPM:testTheLitFunctionSelectButtonChoosesLive()
  for place, func in pairs({ [49] = press.functionStop, [39] = press.functionMute, [29] = press.functionSolo }) do
    surface.reset()
    state["function"] = func
    surface.holdShift(true)
    lu.assertTrue(tap(place))
    lu.assertEquals(surface.handledInputs(), { { time_stamp = 0, item = items["function"].index, value = press.functionLive } })
  end
end

-- in clear mode, duplicate mode and quantise mode the function select buttons
-- show their scenes and the function buttons their clips instead, and do
-- nothing while Shift stays held
function TestShiftLayerLPM:testTheFunctionsDoNothingWhileScenesAndClipsShow()
  for _, setup in ipairs({ press.setupClearMode, press.setupSourcePicking, press.setupFirstClipDestinationPicking, press.setupFirstSceneDestinationPicking, press.setupQuantiseMode }) do
    for _, place in ipairs({ 49, 39, 29, 11, 13, 18 }) do
      surface.reset()
      state["function"] = press.functionMute
      for track = 1, 8 do
        for row = 1, 8 do
          state.present[press.buttonIndex(track, row)] = true
        end
      end
      state.setup = setup
      surface.holdShift(true)
      lu.assertTrue(tap(place))
      lu.assertEquals(surface.handledInputs(), {})
    end
  end
end

-- a mute button held down while clear mode is entered is let go of
function TestShiftLayerLPM:testAHeldMuteButtonIsLetGoOfInClearMode()
  state.present[press.buttonIndex(3, 1)] = true
  state["function"] = press.functionMute
  surface.holdShift(true)
  surface.pad(13, 127)
  state.setup = press.setupClearMode
  remote.clearMocks()
  surface.pad(13, 0)
  lu.assertEquals(surface.handledInputs(), { { time_stamp = 0, item = items.track3mute.index, value = 0 } })
end

-- without Shift, every scene button launches its scene
function TestShiftLayerLPM:testWithoutShiftTheSceneButtonsLaunchScenes()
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
function TestShiftLayerLPM:testWithShiftTheTopAndBottomSceneButtonsDoNothing()
  for place, scene in pairs({ [89] = 1, [19] = 8 }) do
    surface.reset()
    for track = 1, 8 do
      state.present[press.buttonIndex(track, scene)] = true
    end
    state["function"] = press.functionStop
    surface.holdShift(true)
    tap(place)
    lu.assertEquals(surface.handledInputs(), {})
  end
end

function TestShiftLayerLPM:testWithShiftTheSecondSceneButtonIsTheClearButton()
  surface.holdShift(true)
  lu.assertTrue(tap(79))
  lu.assertEquals(surface.handledInputs(), { { time_stamp = 0, item = items.setup.index, value = press.setupClearMode } })
end

function TestShiftLayerLPM:testWithShiftTheThirdSceneButtonIsTheDuplicateButton()
  surface.holdShift(true)
  lu.assertTrue(tap(69))
  lu.assertEquals(surface.handledInputs(), { { time_stamp = 0, item = items.setup.index, value = press.setupSourcePicking } })
end

function TestShiftLayerLPM:testWithShiftTheFourthSceneButtonIsTheQuantiseButton()
  state.cvModes[1][1] = press.cvModeRecNRun
  state.live[1] = true
  surface.holdShift(true)
  lu.assertTrue(tap(59))
  lu.assertEquals(surface.handledInputs(), { { time_stamp = 0, item = items.setup.index, value = press.setupQuantiseMode } })
end

-- in clip picking, the quantise button leads to quantise setup
function TestShiftLayerLPM:testWithShiftTheFourthSceneButtonOpensQuantiseSetup()
  state.cvModes[1][1] = press.cvModeRecNRun
  state.live[1] = true
  state.setup = press.setupClipPicking
  surface.holdShift(true)
  tap(59)
  lu.assertEquals(surface.handledInputs(), { { time_stamp = 0, item = items.setup.index, value = press.setupQuantiseSetup } })
end

-- a double-tap with Shift held for both taps: the first enters clear mode,
-- the second leaves it and tells Launchnik to undo
function TestShiftLayerLPM:testADoubleTapOfTheClearButtonUndoes()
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

function TestShiftLayerLPM:testADoubleTapOfTheQuantiseButtonBakes()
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
function TestShiftLayerLPM:testASecondTapWithoutShiftClearsTheScene()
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
function TestShiftLayerLPM:testUpIsPlayAndWithShiftLaunchniksRecordButton()
  lu.assertTrue(tap(91))
  lu.assertEquals(surface.handledInputs(), { { time_stamp = 0, item = items.playButton.index, value = 1 } })
  remote.clearMocks()
  state.recordState = press.recordOff
  state.live[1] = true
  surface.holdShift(true)
  lu.assertTrue(tap(91))
  lu.assertEquals(surface.handledInputs(), { { time_stamp = 0, item = items.recordmode.index, value = 1 } })
end

function TestShiftLayerLPM:testUserButtonsDoNothing()
  for _, shifted in ipairs({ false, true }) do
    surface.reset()
    surface.holdShift(shifted)
    tap(96)
    tap(97)
    lu.assertEquals(surface.handledInputs(), {})
  end
end

-- without Mixer, Up stays Reason's play button in record mode
function TestShiftLayerLPM:testUpPlaysInRecordMode()
  surface.report { setup = 0, recordmode = 1, recordstate = press.recordOn }
  remote.clearMocks()
  tap(91)
  lu.assertEquals(surface.handledInputs(), { { time_stamp = 0, item = items.playButton.index, value = 1 } })
end
