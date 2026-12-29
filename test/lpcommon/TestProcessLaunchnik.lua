local test = require "test.lib._"
local lu = test.luaUnit
local items = require "src.lpcommon.config.items"
local launchnik = require "src.lpcommon.lib.launchnik._"
local shift = require "src.lpcommon.lib.state._"
local makeProcessLaunchnik = require "src.lpcommon.remote.processMidi.launchnik"
local defineItemIndices = require "test.lpcommon.defineItemIndices"

-- defines the test class TestProcessLaunchnik<suffix> for the device given
-- (see src/lppmk3/device.lua)
return function(device, suffix)
  local TestProcessLaunchnik = {}
  _G["TestProcessLaunchnik" .. suffix] = TestProcessLaunchnik

  local c = device.controls
  local processLaunchnik = makeProcessLaunchnik(device)

  -- the function button of a track
  local function functionButton(track)
    return c.firstFunctionButton + track - 1
  end

  local noteOn = 144
  local controlChange = 176
  local state = launchnik.state
  local press = launchnik.press

  -- simulates a pad (note on) or button (control change) of the surface
  -- being pressed, or let go with value 0, as remote/processMidi/surface.lua
  -- hands it on
  local function receive(status, control, value)
    return processLaunchnik.processPadsAndTrackButtons({ time_stamp = 0, control = control, value = value, pad = status == noteOn })
  end

  local function setTime(ms)
    remote.mock "get_time_ms":impl(function()
      return ms
    end)
  end

  -- simulates pressing the button that sends the given control change and
  -- letting it go after heldMs milliseconds, 0 unless given; true if both were
  -- handled
  local function click(data1, heldMs)
    setTime(100000)
    local pressed = receive(controlChange, data1, 127)
    setTime(100000 + (heldMs or 0))
    local released = receive(controlChange, data1, 0)
    return pressed and released
  end

  -- the pad in the given place sends this note; row 1 is the top row
  local function pad(track, row)
    return (9 - row) * 10 + track
  end

  -- the input passed to the only call of remote.handle_input
  -- asserts that an input sets the settings of a CV output, which are all in
  -- one item, with one of them value
  local function assertSetting(input, item, setting, value)
    lu.assertEquals({ input.time_stamp, input.item }, { 0, items[item].index })
    local settings = {}
    settings.pattern, settings.unipolar, settings.bipolar, settings.transition = press.unpackOutputSettings(input.value)
    lu.assertEquals(settings[setting], value)
  end

  -- asserts that an input sets the switches of a clip, fill-in, landing, intro
  -- or outro, which are all in one item, with one of them value, 1 or 0 for
  -- present and oneBarPattern
  local function assertSwitch(input, item, switch, value)
    lu.assertEquals({ input.time_stamp, input.item }, { 0, items[item].index })
    local switches = {}
    switches.present, switches.colour, switches.oneBarPattern = press.unpackSwitches(input.value)
    local actual = switches[switch]
    if type(actual) == "boolean" then
      actual = actual and 1 or 0
    end
    lu.assertEquals(actual, value)
  end

  -- the same for the values written to items, by item index
  local function assertWrittenSetting(written, item, setting, value)
    assertSetting({ time_stamp = 0, item = items[item].index, value = written[items[item].index] }, item, setting, value)
  end

  local function assertWrittenSwitch(written, item, switch, value)
    assertSwitch({ time_stamp = 0, item = items[item].index, value = written[items[item].index] }, item, switch, value)
  end

  local function handledInput()
    local calls = remote.mock "handle_input".calls
    lu.assertEquals(#calls, 1)
    return calls[1][1]
  end

  function TestProcessLaunchnik:setUp()
    remote.clearMocks()
    shift.setShifted(false)
    defineItemIndices()
    state.reset()
  end

  function TestProcessLaunchnik:tearDown()
    state.reset()
    shift.setShifted(false)
  end

  -- the host scales an item's range onto the remotable's, so the ranges have to
  -- be those of Launchnik's Remote items for the values to arrive unchanged
  function TestProcessLaunchnik:testItemRangesAreThoseOfLaunchniksRemoteItems()
    lu.assertEquals({ items.setup.min, items.setup.max }, { 0, 471 })
    lu.assertEquals({ items.quantisation.min, items.quantisation.max }, { 0, 431 })
    lu.assertEquals({ items.recordmode.min, items.recordmode.max }, { 0, 1 })
    lu.assertEquals({ items.track8record.min, items.track8record.max }, { 0, 24 })
    lu.assertEquals({ items.track8functionlight.min, items.track8functionlight.max }, { 0, 4 })
    lu.assertEquals({ items.recordstate.min, items.recordstate.max }, { 0, 3 })
    lu.assertEquals({ items.duplicate.min, items.duplicate.max }, { 0, 3693 })
    lu.assertEquals({ items.fillin.min, items.fillin.max }, { 0, 1 })
    lu.assertEquals({ items.fillinlight.min, items.fillinlight.max }, { 0, 42 })
    lu.assertEquals({ items.forwardlight.min, items.forwardlight.max }, { 0, 42 })
    for track = 1, 8 do
      local selection = items["track" .. track .. "selection"]
      lu.assertEquals({ selection.min, selection.max }, { 0, 8 })
      for row = 1, 8 do
        local clip = "track" .. track .. "clip" .. row
        lu.assertEquals({ items[clip .. "light"].min, items[clip .. "light"].max }, { 0, 128 })
        -- whether there is a clip, fill-in, landing, intro or outro, its colour
        -- and one-bar pattern, all in one item
        for _, kind in ipairs({ "", "fillin", "landing", "intro", "outro" }) do
          local item = items[clip .. kind .. "switches"]
          lu.assertEquals({ item.min, item.max }, { 0, 111 })
        end
        for _, letter in ipairs({ "a", "b", "c", "d", "e", "f" }) do
          for _, kind in ipairs({ "", "fillin", "landing", "intro", "outro" }) do
            -- all four settings of an output in one item
            local item = items[clip .. kind .. letter]
            lu.assertEquals({ item.min, item.max }, { 0, 62719 })
          end
        end
      end
      -- output A has Rec'n'Run mode as well
      for output, letter in ipairs({ "a", "b", "c", "d", "e", "f" }) do
        local cvMode = items["track" .. track .. "cvmode" .. letter]
        lu.assertEquals({ cvMode.min, cvMode.max }, { 0, output == 1 and 3 or 2 })
      end
    end
  end

  function TestProcessLaunchnik:testEveryPadWithAClipSelectsItsRowOfItsTrack()
    for index = 0, 63 do
      state.present[index] = true
    end
    for row = 1, 8 do
      for track = 1, 8 do
        remote.clearMocks()
        lu.assertTrue(receive(noteOn, pad(track, row), 127))
        local calls = remote.mock "handle_input".calls
        lu.assertEquals(#calls, 2)
        lu.assertEquals(calls[1][1].item, items["track" .. track .. "selection"].index)
        lu.assertEquals(calls[1][1].value, row)
        -- the relaunch press follows the selection, and is let go with the pad
        lu.assertEquals(calls[2][1], { time_stamp = 0, item = items["track" .. track .. "relaunch"].index, value = 1 })
        remote.clearMocks()
        lu.assertTrue(receive(noteOn, pad(track, row), 0))
        lu.assertEquals(handledInput(), { time_stamp = 0, item = items["track" .. track .. "relaunch"].index, value = 0 })
      end
    end
  end

  function TestProcessLaunchnik:testEmptyPadStopsItsTrack()
    lu.assertTrue(receive(noteOn, pad(3, 5), 127))
    local calls = remote.mock "handle_input".calls
    lu.assertEquals(calls[1][1].item, items.track3selection.index)
    lu.assertEquals(calls[1][1].value, 0)
  end

  function TestProcessLaunchnik:testPadInSetupModeHoldsNoRelaunchPress()
    state.setup = press.setupClipPicking
    lu.assertTrue(receive(noteOn, pad(3, 5), 127))
    lu.assertEquals(handledInput().item, items.setup.index)
    remote.clearMocks()
    lu.assertFalse(receive(noteOn, pad(3, 5), 0))
    lu.assertEquals(#remote.mock "handle_input".calls, 0)
  end

  -- the function buttons, in the row beneath the grid
  function TestProcessLaunchnik:testFunctionButtonStopsItsTrackInEveryMode()
    state["function"] = press.functionStop
    state.present[press.buttonIndex(3, 1)] = true
    for _, setup in ipairs { press.setupLaunchMode, press.setupClipPicking, press.setupFirstClipEditing } do
      remote.clearMocks()
      state.setup = setup
      lu.assertTrue(receive(controlChange, functionButton(3), 127))
      local input = handledInput()
      lu.assertEquals(input.item, items.track3selection.index)
      lu.assertEquals(input.value, 0)
      remote.clearMocks()
      lu.assertTrue(receive(controlChange, functionButton(3), 0))
      lu.assertEquals(#remote.mock "handle_input".calls, 0)
    end
  end

  function TestProcessLaunchnik:testFunctionButtonOfATrackWithoutClipsDoesNothing()
    for func = 0, 2 do
      remote.clearMocks()
      state["function"] = func
      lu.assertTrue(receive(controlChange, functionButton(3), 127))
      lu.assertTrue(receive(controlChange, functionButton(3), 0))
      lu.assertEquals(#remote.mock "handle_input".calls, 0)
    end
  end

  -- in mute and solo function a function button is held down for as long as the
  -- button on the surface is
  function TestProcessLaunchnik:testFunctionButtonIsHeldAsMuteOrSoloButton()
    state.present[press.buttonIndex(5, 2)] = true
    for func, name in pairs { [press.functionMute] = "mute", [press.functionSolo] = "solo" } do
      state["function"] = func
      remote.clearMocks()
      lu.assertTrue(receive(controlChange, functionButton(5), 127))
      local input = handledInput()
      lu.assertEquals(input.item, items["track5" .. name].index)
      lu.assertEquals(input.value, 1)
      remote.clearMocks()
      lu.assertTrue(receive(controlChange, functionButton(5), 0))
      input = handledInput()
      lu.assertEquals(input.item, items["track5" .. name].index)
      lu.assertEquals(input.value, 0)
    end
  end

  -- letting go lets go of the button that was pressed, even if the function has
  -- changed meanwhile
  function TestProcessLaunchnik:testLettingGoOfAFunctionButtonLetsGoOfWhatWasPressed()
    state.present[press.buttonIndex(5, 2)] = true
    state["function"] = press.functionMute
    receive(controlChange, functionButton(5), 127)
    state["function"] = press.functionStop
    remote.clearMocks()
    lu.assertTrue(receive(controlChange, functionButton(5), 0))
    local input = handledInput()
    lu.assertEquals(input.item, items.track5mute.index)
    lu.assertEquals(input.value, 0)
  end

  -- a new device, and a song that has just been opened, has the live function
  function TestProcessLaunchnik:testLiveIsTheFunctionToBeginWith()
    lu.assertEquals(state["function"], press.functionLive)
    for track = 1, 8 do
      lu.assertFalse(state.live[track])
    end
  end

  -- in live function a function button switches its track live or not, also
  -- without clips, and letting go of it does nothing
  function TestProcessLaunchnik:testLiveButtonSwitchesItsTrackLive()
    state["function"] = press.functionLive
    lu.assertTrue(receive(controlChange, functionButton(6), 127))
    local input = handledInput()
    lu.assertEquals(input.item, items.track6live.index)
    lu.assertEquals(input.value, 1)
    remote.clearMocks()
    lu.assertTrue(receive(controlChange, functionButton(6), 0))
    lu.assertEquals(#remote.mock "handle_input".calls, 0)
    state.live[6] = true
    lu.assertTrue(receive(controlChange, functionButton(6), 127))
    input = handledInput()
    lu.assertEquals(input.item, items.track6live.index)
    lu.assertEquals(input.value, 0)
  end

  -- the function select button of the function already chosen chooses live
  function TestProcessLaunchnik:testFunctionSelectButtonOfTheChosenFunctionChoosesLive()
    for control, func in pairs(c.functionSelectButtons) do
      state["function"] = func
      remote.clearMocks()
      lu.assertTrue(receive(controlChange, control, 127))
      local input = handledInput()
      lu.assertEquals(input.item, items["function"].index)
      lu.assertEquals(input.value, press.functionLive)
      receive(controlChange, control, 0)
    end
  end

  -- the function select buttons choose the function
  function TestProcessLaunchnik:testFunctionSelectButtonsChooseTheFunction()
    state.present[press.buttonIndex(3, 1)] = true
    state.present[press.buttonIndex(4, 1)] = true
    for control, func in pairs(c.functionSelectButtons) do
      -- another function is chosen
      state["function"] = func == press.functionStop and press.functionMute or press.functionStop
      remote.clearMocks()
      lu.assertTrue(receive(controlChange, control, 127))
      local input = handledInput()
      lu.assertEquals(input.item, items["function"].index)
      lu.assertEquals(input.value, func)
      remote.clearMocks()
      receive(controlChange, control, 0)
      lu.assertEquals(#remote.mock "handle_input".calls, 0)
    end
    lu.assertEquals(state.heldFunctionButtons, {})
    -- the other buttons of their row do nothing, unless the function buttons
    -- are there
    for control = 1, 8 do
      if not c.functionSelectButtons[control] and control < c.firstFunctionButton then
        remote.clearMocks()
        receive(controlChange, control, 127)
        lu.assertEquals(#remote.mock "handle_input".calls, 0)
      end
    end
  end

  function TestProcessLaunchnik:testPadInClipPickingOpensItsLaunchButton()
    state.setup = press.setupClipPicking
    lu.assertTrue(receive(noteOn, pad(2, 3), 127))
    local input = handledInput()
    lu.assertEquals(input.item, items.setup.index)
    lu.assertEquals(input.value, 2 + 8 + 2)
  end

  function TestProcessLaunchnik:testTogglePadInClipEditingSwitchesThePickedClipOn()
    state.setup = press.setupFirstClipEditing + press.buttonIndex(2, 3)
    lu.assertTrue(receive(noteOn, pad(8, 1), 127))
    local input = handledInput()
    assertSwitch(input, "track2clip3switches", "present", 1)
  end

  function TestProcessLaunchnik:testTogglePadInClipEditingSwitchesThePickedClipOff()
    state.setup = press.setupFirstClipEditing + press.buttonIndex(2, 3)
    state.present[press.buttonIndex(2, 3)] = true
    lu.assertTrue(receive(noteOn, pad(8, 1), 127))
    -- the colour stays
    local input = handledInput()
    assertSwitch(input, "track2clip3switches", "present", 0)
    assertSwitch(input, "track2clip3switches", "colour", 2)
  end

  function TestProcessLaunchnik:testColourAndCVPadsInClipEditingChangeThePickedClip()
    local picked = press.buttonIndex(2, 3)
    state.setup = press.setupFirstClipEditing + picked
    state.present[picked] = true
    state.cvModes[2][3] = press.cvModeBipolar
    state.transitions[picked][2] = 4

    lu.assertTrue(receive(noteOn, pad(4, 2), 127))
    assertSwitch(handledInput(), "track2clip3switches", "colour", 10)

    -- output A is in pattern mode, B unipolar, C bipolar
    remote.clearMocks()
    lu.assertTrue(receive(noteOn, pad(6, 3), 127))
    assertSetting(handledInput(), "track2clip3a", "pattern", 5)

    remote.clearMocks()
    lu.assertTrue(receive(noteOn, pad(6, 4), 127))
    assertSetting(handledInput(), "track2clip3b", "unipolar", 20)

    -- once the host has reported that value, the same pad raises it by a
    -- quarter step
    state.unipolar[press.buttonIndex(2, 3)][2] = 20
    remote.clearMocks()
    lu.assertTrue(receive(noteOn, pad(6, 4), 127))
    assertSetting(handledInput(), "track2clip3b", "unipolar", 21)

    remote.clearMocks()
    lu.assertTrue(receive(noteOn, pad(2, 5), 127))
    assertSetting(handledInput(), "track2clip3c", "bipolar", 4)

    -- the transition goes round from what the host last reported
    remote.clearMocks()
    lu.assertTrue(receive(noteOn, pad(8, 4), 127))
    assertSetting(handledInput(), "track2clip3b", "transition", 0)

    remote.clearMocks()
    lu.assertTrue(receive(noteOn, pad(8, 5), 127))
    assertSetting(handledInput(), "track2clip3c", "transition", 1)
  end

  function TestProcessLaunchnik:testPadWithoutMeaningIsSwallowed()
    state.setup = press.setupFirstClipEditing
    lu.assertTrue(receive(noteOn, pad(1, 7), 127))
    lu.assertEquals(#remote.mock "handle_input".calls, 0)
  end

  function TestProcessLaunchnik:testReleasingPadDoesNothing()
    lu.assertFalse(receive(noteOn, 81, 0))
    lu.assertEquals(#remote.mock "handle_input".calls, 0)
  end

  function TestProcessLaunchnik:testIgnoresOtherControlChanges()
    lu.assertFalse(receive(controlChange, c.shift, 127))
    lu.assertEquals(#remote.mock "handle_input".calls, 0)
  end

  -- the scene buttons send these control changes, from the bottom to the top
  local sceneButtons = { 0x13, 0x1d, 0x27, 0x31, 0x3b, 0x45, 0x4f, 0x59 }

  function TestProcessLaunchnik:testEverySceneButtonSelectsItsRowOnEveryTrack()
    for index = 0, 63 do
      state.present[index] = true
    end
    for fromBottom, controller in ipairs(sceneButtons) do
      remote.clearMocks()
      local scene = 9 - fromBottom
      lu.assertTrue(receive(controlChange, controller, 127))
      local calls = remote.mock "handle_input".calls
      lu.assertEquals(#calls, 16)
      for track = 1, 8 do
        lu.assertEquals(calls[track][1].item, items["track" .. track .. "selection"].index)
        lu.assertEquals(calls[track][1].value, scene)
        lu.assertEquals(calls[8 + track][1].item, items["track" .. track .. "relaunch"].index)
        lu.assertEquals(calls[8 + track][1].value, 1)
      end
      -- letting go of the scene button lets go of every relaunch press
      remote.clearMocks()
      lu.assertTrue(receive(controlChange, controller, 0))
      calls = remote.mock "handle_input".calls
      lu.assertEquals(#calls, 8)
      for track = 1, 8 do
        lu.assertEquals(calls[track][1], { time_stamp = 0, item = items["track" .. track .. "relaunch"].index, value = 0 })
      end
    end
  end

  function TestProcessLaunchnik:testSceneButtonStopsTracksWithAnEmptyLaunchButton()
    state.present[press.buttonIndex(2, 8)] = true
    lu.assertTrue(receive(controlChange, 0x13, 127))
    local calls = remote.mock "handle_input".calls
    lu.assertEquals(#calls, 16)
    for track = 1, 8 do
      lu.assertEquals(calls[track][1].item, items["track" .. track .. "selection"].index)
      lu.assertEquals(calls[track][1].value, track == 2 and 8 or 0)
    end
  end

  function TestProcessLaunchnik:testSceneButtonIsSwallowedInClipEditing()
    state.setup = press.setupFirstClipEditing
    lu.assertTrue(receive(controlChange, 0x59, 127))
    lu.assertEquals(#remote.mock "handle_input".calls, 0)
  end

  -- from the bottom: immediate, one beat, half a bar, 1, 2, 4, 8 and 16 bars
  function TestProcessLaunchnik:testSceneButtonInClipPickingChoosesItsLengthAndLeavesSetupMode()
    for fromBottom, controller in ipairs(sceneButtons) do
      remote.clearMocks()
      state.setup = press.setupClipPicking
      lu.assertTrue(receive(controlChange, controller, 127))
      local calls = remote.mock "handle_input".calls
      lu.assertEquals(#calls, 2)
      lu.assertEquals(calls[1][1].item, items.switchinterval.index)
      lu.assertEquals(calls[1][1].value, fromBottom - 1)
      lu.assertEquals(calls[2][1].item, items.setup.index)
      lu.assertEquals(calls[2][1].value, press.setupLaunchMode)
    end
  end

  function TestProcessLaunchnik:testSwitchIntervalItemHasTheRangeOfTheLengths()
    lu.assertEquals({ items.switchinterval.min, items.switchinterval.max }, { 0, 7 })
  end

  function TestProcessLaunchnik:testReleasingSceneButtonDoesNothing()
    lu.assertFalse(receive(controlChange, 0x59, 0))
    lu.assertEquals(#remote.mock "handle_input".calls, 0)
  end

  function TestProcessLaunchnik:testSceneLightItemsHaveTheRangeOfALight()
    for scene = 1, 8 do
      local light = items["scene" .. scene .. "light"]
      lu.assertEquals({ light.min, light.max }, { 0, 42 })
    end
  end

  -- the back button
  function TestProcessLaunchnik:testBackButtonGoesBackOneStep()
    state.setup = press.setupFirstClipEditing + 12
    lu.assertTrue(click(c.back))
    lu.assertEquals(handledInput(), { time_stamp = 0, item = items.setup.index, value = press.setupClipPicking })

    remote.clearMocks()
    state.setup = press.setupClipPicking
    lu.assertTrue(click(c.back))
    lu.assertEquals(handledInput(), { time_stamp = 0, item = items.setup.index, value = press.setupLaunchMode })
  end

  function TestProcessLaunchnik:testBackButtonDoesNothingInLaunchMode()
    lu.assertTrue(click(c.back))
    lu.assertEquals(#remote.mock "handle_input".calls, 0)
  end

  -- the back button acts when it is let go, so that a hold can be told from a
  -- click
  function TestProcessLaunchnik:testPressingBackButtonDoesNothingUntilItIsLetGo()
    state.setup = press.setupClipPicking
    lu.assertTrue(receive(controlChange, c.back, 127))
    lu.assertEquals(#remote.mock "handle_input".calls, 0)
  end

  -- held for 200 milliseconds or more, it goes straight back to clip picking from
  -- fill-in, landing, intro and outro editing
  function TestProcessLaunchnik:testHoldingBackButtonReturnsToClipPicking()
    for _, first in ipairs({ press.setupFirstFillInEditing, press.setupFirstLandingEditing, press.setupFirstIntroEditing, press.setupFirstOutroEditing }) do
      remote.clearMocks()
      state.setup = first + press.buttonIndex(2, 3)
      lu.assertTrue(click(c.back, 200))
      lu.assertEquals(handledInput(), { time_stamp = 0, item = items.setup.index, value = press.setupClipPicking })
    end
  end

  function TestProcessLaunchnik:testBackButtonLetGoSoonerGoesBackOneStep()
    state.setup = press.setupFirstOutroEditing + press.buttonIndex(2, 3)
    lu.assertTrue(click(c.back, 199))
    lu.assertEquals(handledInput(), { time_stamp = 0, item = items.setup.index, value = press.setupFirstIntroEditing + press.buttonIndex(2, 3) })
  end

  -- elsewhere a hold does what a click does
  function TestProcessLaunchnik:testHoldingBackButtonElsewhereGoesBackOneStep()
    state.setup = press.setupClipPicking
    lu.assertTrue(click(c.back, 3000))
    lu.assertEquals(handledInput(), { time_stamp = 0, item = items.setup.index, value = press.setupLaunchMode })
    remote.clearMocks()
    state.setup = press.setupLaunchMode
    lu.assertTrue(click(c.back, 3000))
    lu.assertEquals(#remote.mock "handle_input".calls, 0)
  end

  -- the step at the moment of letting go counts
  function TestProcessLaunchnik:testBackButtonGoesBackFromTheStepWhenItIsLetGo()
    state.setup = press.setupFirstOutroEditing + press.buttonIndex(2, 3)
    setTime(100000)
    receive(controlChange, c.back, 127)
    state.setup = press.setupFirstIntroEditing + press.buttonIndex(2, 3)
    receive(controlChange, c.back, 0)
    lu.assertEquals(handledInput(), { time_stamp = 0, item = items.setup.index, value = press.setupFirstLandingEditing + press.buttonIndex(2, 3) })
  end

  -- the fill-in button holds Launchnik's fill-in button down for as long as it is held, in every
  -- mode
  function TestProcessLaunchnik:testFillInButtonIsHeldWhileItsButtonIs()
    for _, setup in ipairs({ press.setupLaunchMode, press.setupClipPicking, press.setupFirstFillInEditing }) do
      remote.clearMocks()
      state.setup = setup
      lu.assertTrue(receive(controlChange, c.fillIn, 127))
      lu.assertEquals(handledInput(), { time_stamp = 0, item = items.fillin.index, value = 1 })
      remote.clearMocks()
      lu.assertTrue(receive(controlChange, c.fillIn, 0))
      lu.assertEquals(handledInput(), { time_stamp = 0, item = items.fillin.index, value = 0 })
    end
  end

  -- the forward button leads from clip editing to fill-in editing and on to landing editing, intro
  -- editing and outro editing
  function TestProcessLaunchnik:testForwardButtonGoesForwardOneStepWithAClip()
    state.setup = press.setupFirstClipEditing + press.buttonIndex(2, 3)
    state.present[press.buttonIndex(2, 3)] = true
    lu.assertTrue(click(c.forward))
    lu.assertEquals(handledInput(), { time_stamp = 0, item = items.setup.index, value = press.setupFirstFillInEditing + press.buttonIndex(2, 3) })
    remote.clearMocks()
    state.setup = press.setupFirstFillInEditing + press.buttonIndex(2, 3)
    lu.assertTrue(click(c.forward))
    lu.assertEquals(handledInput(), { time_stamp = 0, item = items.setup.index, value = press.setupFirstLandingEditing + press.buttonIndex(2, 3) })
    remote.clearMocks()
    state.setup = press.setupFirstLandingEditing + press.buttonIndex(2, 3)
    lu.assertTrue(click(c.forward))
    lu.assertEquals(handledInput(), { time_stamp = 0, item = items.setup.index, value = press.setupFirstIntroEditing + press.buttonIndex(2, 3) })
    remote.clearMocks()
    state.setup = press.setupFirstIntroEditing + press.buttonIndex(2, 3)
    lu.assertTrue(click(c.forward))
    lu.assertEquals(handledInput(), { time_stamp = 0, item = items.setup.index, value = press.setupFirstOutroEditing + press.buttonIndex(2, 3) })
    remote.clearMocks()
    state.setup = press.setupFirstOutroEditing + press.buttonIndex(2, 3)
    lu.assertTrue(click(c.forward))
    lu.assertEquals(#remote.mock "handle_input".calls, 0)
  end

  function TestProcessLaunchnik:testForwardButtonDoesNothingWithoutAClip()
    state.setup = press.setupFirstClipEditing + press.buttonIndex(2, 3)
    lu.assertTrue(click(c.forward))
    lu.assertEquals(#remote.mock "handle_input".calls, 0)
    state.setup = press.setupLaunchMode
    lu.assertTrue(click(c.forward))
    lu.assertEquals(#remote.mock "handle_input".calls, 0)
  end

  -- like the back button, the forward button acts when it is let go
  function TestProcessLaunchnik:testPressingForwardButtonDoesNothingUntilItIsLetGo()
    state.setup = press.setupFirstClipEditing + press.buttonIndex(2, 3)
    state.present[press.buttonIndex(2, 3)] = true
    lu.assertTrue(receive(controlChange, c.forward, 127))
    lu.assertEquals(#remote.mock "handle_input".calls, 0)
  end

  function TestProcessLaunchnik:testBackButtonReturnsFromFillInEditingToClipEditing()
    state.setup = press.setupFirstFillInEditing + press.buttonIndex(2, 3)
    lu.assertTrue(click(c.back))
    lu.assertEquals(handledInput(), { time_stamp = 0, item = items.setup.index, value = press.setupFirstClipEditing + press.buttonIndex(2, 3) })
  end

  function TestProcessLaunchnik:testBackButtonReturnsFromOutroAndIntroEditing()
    state.setup = press.setupFirstOutroEditing + press.buttonIndex(2, 3)
    lu.assertTrue(click(c.back))
    lu.assertEquals(handledInput(), { time_stamp = 0, item = items.setup.index, value = press.setupFirstIntroEditing + press.buttonIndex(2, 3) })
    remote.clearMocks()
    state.setup = press.setupFirstIntroEditing + press.buttonIndex(2, 3)
    lu.assertTrue(click(c.back))
    lu.assertEquals(handledInput(), { time_stamp = 0, item = items.setup.index, value = press.setupFirstLandingEditing + press.buttonIndex(2, 3) })
  end

  -- a new intro or outro is a copy of its clip's values, like a new landing;
  -- presses in its editing change it, with its own transitions
  function TestProcessLaunchnik:testPadsInIntroAndOutroEditingChangeThem()
    local picked = press.buttonIndex(2, 3)
    state.setup = press.setupFirstIntroEditing + picked
    state.present[picked] = true
    state.patterns[picked][1] = 6
    lu.assertTrue(receive(noteOn, pad(8, 1), 127))
    local calls = remote.mock "handle_input".calls
    lu.assertEquals(#calls, 1 + 6)
    assertSwitch(calls[1][1], "track2clip3introswitches", "present", 1)
    assertSetting(calls[2][1], "track2clip3introa", "pattern", 6)
    assertSwitch(calls[1][1], "track2clip3introswitches", "oneBarPattern", 1)

    remote.clearMocks()
    state.setup = press.setupFirstOutroEditing + picked
    state.outroPresent[picked] = true
    state.transitions[picked][2] = 3
    state.outroTransitions[picked][2] = 1
    lu.assertTrue(receive(noteOn, pad(8, 4), 127))
    assertSetting(handledInput(), "track2clip3outrob", "transition", 2)
    remote.clearMocks()
    lu.assertTrue(receive(noteOn, pad(8, 2), 127))
    assertSwitch(handledInput(), "track2clip3outroswitches", "oneBarPattern", 1)
  end

  function TestProcessLaunchnik:testBackButtonReturnsFromLandingEditingToFillInEditing()
    state.setup = press.setupFirstLandingEditing + press.buttonIndex(2, 3)
    lu.assertTrue(click(c.back))
    lu.assertEquals(handledInput(), { time_stamp = 0, item = items.setup.index, value = press.setupFirstFillInEditing + press.buttonIndex(2, 3) })
  end

  -- a new landing is a copy of its clip's values, with every transition off,
  -- in white, like a new fill-in
  function TestProcessLaunchnik:testTogglePadInLandingEditingSetsUpANewLanding()
    local picked = press.buttonIndex(2, 3)
    state.setup = press.setupFirstLandingEditing + picked
    state.present[picked] = true
    -- a fill-in makes no difference
    state.fillInPresent[picked] = true
    state.patterns[picked][1] = 6
    state.unipolar[picked][2] = 4
    state.bipolar[picked][6] = 1
    lu.assertTrue(receive(noteOn, pad(8, 1), 127))
    local calls = remote.mock "handle_input".calls
    lu.assertEquals(#calls, 1 + 6)
    assertSwitch(calls[1][1], "track2clip3landingswitches", "oneBarPattern", 1)
    assertSwitch(calls[1][1], "track2clip3landingswitches", "present", 1)
    assertSwitch(calls[1][1], "track2clip3landingswitches", "colour", 0)
    assertSetting(calls[2][1], "track2clip3landinga", "pattern", 6)
    assertSetting(calls[3][1], "track2clip3landingb", "unipolar", 4)
    assertSetting(calls[7][1], "track2clip3landingf", "bipolar", 1)
    assertSetting(calls[7][1], "track2clip3landingf", "transition", 0)
  end

  function TestProcessLaunchnik:testColourAndCVPadsInLandingEditingChangeTheLanding()
    local picked = press.buttonIndex(2, 3)
    state.setup = press.setupFirstLandingEditing + picked
    state.present[picked] = true
    state.landingPresent[picked] = true
    -- the landing's transition counts, not the clip's or the fill-in's
    state.transitions[picked][2] = 3
    state.fillInTransitions[picked][2] = 0
    state.landingTransitions[picked][2] = 4

    lu.assertTrue(receive(noteOn, pad(8, 1), 127))
    assertSwitch(handledInput(), "track2clip3landingswitches", "present", 0)

    remote.clearMocks()
    lu.assertTrue(receive(noteOn, pad(4, 2), 127))
    assertSwitch(handledInput(), "track2clip3landingswitches", "colour", 10)

    remote.clearMocks()
    lu.assertTrue(receive(noteOn, pad(6, 3), 127))
    assertSetting(handledInput(), "track2clip3landinga", "pattern", 5)

    remote.clearMocks()
    lu.assertTrue(receive(noteOn, pad(3, 4), 127))
    assertSetting(handledInput(), "track2clip3landingb", "unipolar", 8)

    remote.clearMocks()
    lu.assertTrue(receive(noteOn, pad(8, 4), 127))
    assertSetting(handledInput(), "track2clip3landingb", "transition", 0)

    -- the one-bar pattern switch goes on, and off again
    remote.clearMocks()
    lu.assertTrue(receive(noteOn, pad(8, 2), 127))
    assertSwitch(handledInput(), "track2clip3landingswitches", "oneBarPattern", 1)
    remote.clearMocks()
    state.landingOneBarPattern[picked] = true
    lu.assertTrue(receive(noteOn, pad(8, 2), 127))
    assertSwitch(handledInput(), "track2clip3landingswitches", "oneBarPattern", 0)
  end

  -- a new fill-in is a copy of its clip's values, with every transition off,
  -- in white
  function TestProcessLaunchnik:testTogglePadInFillInEditingSetsUpANewFillIn()
    local picked = press.buttonIndex(2, 3)
    state.setup = press.setupFirstFillInEditing + picked
    state.present[picked] = true
    state.patterns[picked][1] = 6
    state.unipolar[picked][2] = 4
    state.bipolar[picked][6] = 1
    lu.assertTrue(receive(noteOn, pad(8, 1), 127))
    local calls = remote.mock "handle_input".calls
    lu.assertEquals(#calls, 1 + 6)
    assertSwitch(calls[1][1], "track2clip3fillinswitches", "oneBarPattern", 1)
    assertSwitch(calls[1][1], "track2clip3fillinswitches", "present", 1)
    assertSwitch(calls[1][1], "track2clip3fillinswitches", "colour", 0)
    assertSetting(calls[2][1], "track2clip3fillina", "pattern", 6)
    assertSetting(calls[3][1], "track2clip3fillinb", "unipolar", 4)
    assertSetting(calls[7][1], "track2clip3fillinf", "bipolar", 1)
    assertSetting(calls[7][1], "track2clip3fillinf", "transition", 0)
  end

  function TestProcessLaunchnik:testColourAndCVPadsInFillInEditingChangeTheFillIn()
    local picked = press.buttonIndex(2, 3)
    state.setup = press.setupFirstFillInEditing + picked
    state.present[picked] = true
    state.fillInPresent[picked] = true
    -- the fill-in's transition counts, not the clip's
    state.transitions[picked][2] = 3
    state.fillInTransitions[picked][2] = 1

    lu.assertTrue(receive(noteOn, pad(8, 1), 127))
    assertSwitch(handledInput(), "track2clip3fillinswitches", "present", 0)

    remote.clearMocks()
    lu.assertTrue(receive(noteOn, pad(4, 2), 127))
    assertSwitch(handledInput(), "track2clip3fillinswitches", "colour", 10)

    remote.clearMocks()
    lu.assertTrue(receive(noteOn, pad(6, 3), 127))
    assertSetting(handledInput(), "track2clip3fillina", "pattern", 5)

    remote.clearMocks()
    lu.assertTrue(receive(noteOn, pad(3, 4), 127))
    assertSetting(handledInput(), "track2clip3fillinb", "unipolar", 8)

    remote.clearMocks()
    lu.assertTrue(receive(noteOn, pad(8, 4), 127))
    assertSetting(handledInput(), "track2clip3fillinb", "transition", 2)

    -- the pad in the last track of the second colour row switches one-bar
    -- pattern
    remote.clearMocks()
    state.fillInOneBarPattern[picked] = true
    lu.assertTrue(receive(noteOn, pad(8, 2), 127))
    assertSwitch(handledInput(), "track2clip3fillinswitches", "oneBarPattern", 0)
  end

  -- the clear button switches between launch mode and clear mode, and does
  -- nothing in setup mode
  function TestProcessLaunchnik:testClearButtonSwitchesBetweenLaunchModeAndClearMode()
    setTime(1000)
    lu.assertTrue(receive(controlChange, c.clear, 127))
    lu.assertEquals(handledInput(), { time_stamp = 0, item = items.setup.index, value = press.setupClearMode })

    remote.clearMocks()
    setTime(5000)
    state.setup = press.setupClearMode
    lu.assertTrue(receive(controlChange, c.clear, 127))
    lu.assertEquals(handledInput(), { time_stamp = 0, item = items.setup.index, value = press.setupLaunchMode })
  end

  -- taps the clear button at ms, as Launchnik's setup state follows each
  -- tap, and returns what it wrote, by item index
  local function tapClear(ms)
    remote.clearMocks()
    setTime(ms)
    lu.assertTrue(receive(controlChange, c.clear, 127))
    local written = {}
    for _, call in ipairs(remote.mock "handle_input".calls) do
      written[call[1].item] = call[1].value
    end
    if written[items.setup.index] ~= nil then
      state.setup = written[items.setup.index]
    end
    if written[items.duplicate.index] ~= nil then
      state.duplicate = written[items.duplicate.index]
    end
    return written
  end

  -- a second tap within 400 ms of the one that entered clear mode leaves it
  -- and writes the undo for Launchnik, on surfaces without an undo button of
  -- their own
  function TestProcessLaunchnik:testDoubleTapOnTheClearButtonUndoes()
    if c.undo then
      return
    end
    state.duplicate = 5
    lu.assertEquals(tapClear(1000), { [items.setup.index] = press.setupClearMode })
    lu.assertEquals(tapClear(1399), {
      [items.setup.index] = press.setupLaunchMode,
      [items.duplicate.index] = press.undoOf(5),
    })
    -- a third tap starts afresh
    lu.assertEquals(tapClear(1500), { [items.setup.index] = press.setupClearMode })
    lu.assertEquals(tapClear(1600), {
      [items.setup.index] = press.setupLaunchMode,
      [items.duplicate.index] = press.undoOf(press.undoOf(5)),
    })
  end

  -- on a surface with an undo button of its own (the Launchpad Pro), a
  -- double-tap on the clear button enters clear mode and leaves it again,
  -- without undoing
  function TestProcessLaunchnik:testDoubleTapOnTheClearButtonDoesNotUndoBesideAnUndoButton()
    if not c.undo then
      return
    end
    state.duplicate = 5
    lu.assertEquals(tapClear(1000), { [items.setup.index] = press.setupClearMode })
    lu.assertEquals(tapClear(1100), { [items.setup.index] = press.setupLaunchMode })
  end

  function TestProcessLaunchnik:testSlowSecondTapOnTheClearButtonOnlyLeavesClearMode()
    tapClear(1000)
    lu.assertEquals(tapClear(1400), { [items.setup.index] = press.setupLaunchMode })
  end

  -- leaving clear mode and entering it again quickly undoes nothing, nor does
  -- a tap after clear mode was left otherwise
  function TestProcessLaunchnik:testOnlyADoubleTapFromLaunchModeUndoes()
    state.setup = press.setupClearMode
    lu.assertEquals(tapClear(1000), { [items.setup.index] = press.setupLaunchMode })
    lu.assertEquals(tapClear(1100), { [items.setup.index] = press.setupClearMode })
    state.setup = press.setupLaunchMode
    tapClear(2000)
    state.setup = press.setupLaunchMode
    lu.assertEquals(tapClear(2100), { [items.setup.index] = press.setupClearMode })
  end

  function TestProcessLaunchnik:testClearButtonDoesNothingInSetupMode()
    state.setup = press.setupClipPicking
    lu.assertTrue(receive(controlChange, c.clear, 127))
    lu.assertEquals(#remote.mock "handle_input".calls, 0)
  end

  function TestProcessLaunchnik:testReleasingClearButtonDoesNothing()
    lu.assertFalse(receive(controlChange, c.clear, 0))
    lu.assertEquals(#remote.mock "handle_input".calls, 0)
  end

  -- on a surface with a Shift button of its own, a pad pressed with Shift
  -- held shows its clip and launches nothing; on any other surface Shift
  -- changes nothing here
  function TestProcessLaunchnik:testPadWithShiftHeldShowsItsClip()
    state.present[press.buttonIndex(3, 2)] = true
    shift.setShifted(true)
    lu.assertTrue(receive(noteOn, pad(3, 2), 127))
    local calls = remote.mock "handle_input".calls
    if not c.shiftShows then
      lu.assertEquals(#calls, 2)
      lu.assertEquals(calls[1][1], { time_stamp = 0, item = items.track3selection.index, value = 2 })
      return
    end
    lu.assertEquals(#calls, 1)
    lu.assertEquals(calls[1][1], { time_stamp = 0, item = items.show.index, value = press.buttonIndex(3, 2) + 1 })
    -- letting go of the pad lets go of the show press, even after Shift
    remote.clearMocks()
    shift.setShifted(false)
    lu.assertTrue(receive(noteOn, pad(3, 2), 0))
    lu.assertEquals(handledInput(), { time_stamp = 0, item = items.show.index, value = 0 })
    -- and only once
    remote.clearMocks()
    receive(noteOn, pad(3, 2), 0)
    lu.assertEquals(#remote.mock "handle_input".calls, 0)
  end

  -- with Shift held, an empty pad and a scene button do nothing, so that
  -- nothing is launched or stopped by accident
  function TestProcessLaunchnik:testEmptyPadAndSceneButtonWithShiftHeldDoNothing()
    if not c.shiftShows then
      return
    end
    state.present[press.buttonIndex(3, 2)] = true
    shift.setShifted(true)
    lu.assertTrue(receive(noteOn, pad(4, 2), 127))
    lu.assertTrue(receive(controlChange, 79, 127))
    lu.assertEquals(#remote.mock "handle_input".calls, 0)
    receive(noteOn, pad(4, 2), 0)
    receive(controlChange, 79, 0)
    lu.assertEquals(#remote.mock "handle_input".calls, 0)
  end

  -- outside launch mode Shift means nothing to a pad
  function TestProcessLaunchnik:testPadWithShiftHeldPicksAClipInClipPicking()
    state.setup = press.setupClipPicking
    state.present[press.buttonIndex(3, 2)] = true
    shift.setShifted(true)
    lu.assertTrue(receive(noteOn, pad(3, 2), 127))
    local calls = remote.mock "handle_input".calls
    lu.assertEquals(#calls, 1)
    lu.assertEquals(calls[1][1].item, items.setup.index)
  end

  function TestProcessLaunchnik:testBackButtonLeavesClearMode()
    state.setup = press.setupClearMode
    lu.assertTrue(click(c.back))
    lu.assertEquals(handledInput(), { time_stamp = 0, item = items.setup.index, value = press.setupLaunchMode })
  end

  -- a pad in clear mode empties its launch button and returns to launch mode,
  -- holding no relaunch press
  function TestProcessLaunchnik:testPadInClearModeClearsItsLaunchButton()
    state.setup = press.setupClearMode
    state.present[press.buttonIndex(3, 2)] = true
    lu.assertTrue(receive(noteOn, pad(3, 2), 127))
    local calls = remote.mock "handle_input".calls
    lu.assertEquals(#calls, 3)
    assertSwitch(calls[1][1], "track3clip2switches", "present", 0)
    lu.assertEquals(calls[2][1], { time_stamp = 0, item = items.duplicate.index, value = press.clearOfButton(3, 2, 0) })
    lu.assertEquals(calls[3][1], { time_stamp = 0, item = items.setup.index, value = press.setupLaunchMode })
    lu.assertNil(state.heldRelaunches[3])
  end

  function TestProcessLaunchnik:testEmptyPadInClearModeOnlyReturnsToLaunchMode()
    state.setup = press.setupClearMode
    lu.assertTrue(receive(noteOn, pad(3, 2), 127))
    lu.assertEquals(handledInput(), { time_stamp = 0, item = items.setup.index, value = press.setupLaunchMode })
  end

  -- a scene button in clear mode empties every launch button of its scene that
  -- holds a clip and returns to launch mode; the top one sends 89
  function TestProcessLaunchnik:testSceneButtonInClearModeClearsItsScene()
    state.setup = press.setupClearMode
    state.present[press.buttonIndex(2, 1)] = true
    state.present[press.buttonIndex(7, 1)] = true
    state.duplicate = press.duplicateOfButton(1, 1, 2, 0)
    lu.assertTrue(receive(controlChange, 89, 127))
    local calls = remote.mock "handle_input".calls
    lu.assertEquals(#calls, 4)
    assertSwitch(calls[1][1], "track2clip1switches", "present", 0)
    assertSwitch(calls[2][1], "track7clip1switches", "present", 0)
    -- the duplicate item moves on from what Launchnik reported
    lu.assertEquals(calls[3][1], { time_stamp = 0, item = items.duplicate.index, value = press.clearOfScene(1, state.duplicate) })
    lu.assertEquals(calls[4][1], { time_stamp = 0, item = items.setup.index, value = press.setupLaunchMode })
    lu.assertEquals(state.heldRelaunches, {})
  end

  -- the quantise button switches between launch mode and quantise mode, and
  -- does nothing elsewhere
  function TestProcessLaunchnik:testQuantiseButtonSwitchesBetweenLaunchModeAndQuantiseMode()
    -- without a track in Rec'n'Run mode, only a refused quantise, so that
    -- Launchnik shows an alert box
    state.duplicate = 5
    setTime(1000)
    lu.assertTrue(receive(controlChange, c.quantise, 127))
    lu.assertEquals(handledInput(), { time_stamp = 0, item = items.duplicate.index, value = press.refusedQuantiseOf(5) })
    remote.clearMocks()
    state.cvModes[5][1] = press.cvModeRecNRun
    state.live[5] = true
    setTime(5000)
    lu.assertTrue(receive(controlChange, c.quantise, 127))
    lu.assertEquals(handledInput(), { time_stamp = 0, item = items.setup.index, value = press.setupQuantiseMode })

    remote.clearMocks()
    setTime(9000)
    state.setup = press.setupQuantiseMode
    lu.assertTrue(receive(controlChange, c.quantise, 127))
    lu.assertEquals(handledInput(), { time_stamp = 0, item = items.setup.index, value = press.setupLaunchMode })

    remote.clearMocks()
    state.setup = press.setupClearMode
    lu.assertTrue(receive(controlChange, c.quantise, 127))
    lu.assertFalse(receive(controlChange, c.quantise, 0))
    lu.assertEquals(#remote.mock "handle_input".calls, 0)
  end

  -- taps the quantise button at ms, as Launchnik's setup state follows each
  -- tap, and returns what it wrote, by item index
  local function tapQuantise(ms)
    remote.clearMocks()
    setTime(ms)
    lu.assertTrue(receive(controlChange, c.quantise, 127))
    local written = {}
    for _, call in ipairs(remote.mock "handle_input".calls) do
      written[call[1].item] = call[1].value
    end
    if written[items.setup.index] ~= nil then
      state.setup = written[items.setup.index]
    end
    if written[items.duplicate.index] ~= nil then
      state.duplicate = written[items.duplicate.index]
    end
    return written
  end

  -- a second tap within 400 ms of the one that entered quantise mode leaves
  -- it and writes the bake for Launchnik; a slow one only leaves it
  function TestProcessLaunchnik:testDoubleTapOnTheQuantiseButtonBakes()
    state.duplicate = 5
    state.cvModes[2][1] = press.cvModeRecNRun
    state.live[2] = true
    lu.assertEquals(tapQuantise(1000), { [items.setup.index] = press.setupQuantiseMode })
    lu.assertEquals(tapQuantise(1399), {
      [items.setup.index] = press.setupLaunchMode,
      [items.duplicate.index] = press.bakeOf(5),
    })
    lu.assertEquals(tapQuantise(2000), { [items.setup.index] = press.setupQuantiseMode })
    lu.assertEquals(tapQuantise(2400), { [items.setup.index] = press.setupLaunchMode })
    -- a double-tap in clip picking opens quantise setup and closes it again
    state.setup = press.setupClipPicking
    lu.assertEquals(tapQuantise(3000), { [items.setup.index] = press.setupQuantiseSetup })
    lu.assertEquals(tapQuantise(3100), { [items.setup.index] = press.setupClipPicking })
  end

  -- without a track in Rec'n'Run mode a double-tap is two refused presses
  function TestProcessLaunchnik:testDoubleTapOnTheQuantiseButtonWithoutRecNRunOnlyAlerts()
    state.duplicate = 5
    lu.assertEquals(tapQuantise(1000), { [items.duplicate.index] = press.refusedQuantiseOf(5) })
    lu.assertEquals(tapQuantise(1100), { [items.duplicate.index] = press.refusedQuantiseOf(press.refusedQuantiseOf(5)) })
  end

  function TestProcessLaunchnik:testBackButtonLeavesQuantiseMode()
    state.setup = press.setupQuantiseMode
    lu.assertTrue(click(c.back))
    lu.assertEquals(handledInput(), { time_stamp = 0, item = items.setup.index, value = press.setupLaunchMode })
  end

  -- a pad in quantise mode whose launch button holds a clip on a track in
  -- Rec'n'Run mode writes the duplicate item with the quantise and returns to
  -- launch mode; Launchnik's clips are left as they are
  function TestProcessLaunchnik:testPadInQuantiseModeQuantisesItsPattern()
    state.setup = press.setupQuantiseMode
    state.present[press.buttonIndex(3, 2)] = true
    state.cvModes[3][1] = press.cvModeRecNRun
    state.live[3] = true
    state.duplicate = press.clearOfButton(1, 1, 0)
    lu.assertTrue(receive(noteOn, pad(3, 2), 127))
    local calls = remote.mock "handle_input".calls
    lu.assertEquals(#calls, 2)
    lu.assertEquals(calls[1][1], { time_stamp = 0, item = items.duplicate.index, value = press.quantiseOfButton(3, 2, state.duplicate) })
    lu.assertEquals(calls[2][1], { time_stamp = 0, item = items.setup.index, value = press.setupLaunchMode })
    lu.assertNil(state.heldRelaunches[3])
  end

  -- an empty pad, or one on a track not in Rec'n'Run mode, does nothing
  function TestProcessLaunchnik:testPadInQuantiseModeThatCannotBeQuantisedDoesNothing()
    state.setup = press.setupQuantiseMode
    state.cvModes[3][1] = press.cvModeRecNRun
    state.live[3] = true
    state.present[press.buttonIndex(4, 2)] = true
    lu.assertTrue(receive(noteOn, pad(3, 2), 127))
    lu.assertTrue(receive(noteOn, pad(4, 2), 127))
    lu.assertEquals(#remote.mock "handle_input".calls, 0)
  end

  -- a scene button in quantise mode quantises its scene, if a launch button
  -- of it can be quantised; the top one sends 89
  function TestProcessLaunchnik:testSceneButtonInQuantiseModeQuantisesItsScene()
    state.setup = press.setupQuantiseMode
    state.present[press.buttonIndex(2, 1)] = true
    lu.assertTrue(receive(controlChange, 89, 127))
    lu.assertEquals(#remote.mock "handle_input".calls, 0)
    state.cvModes[2][1] = press.cvModeRecNRun
    state.live[2] = true
    lu.assertTrue(receive(controlChange, 89, 127))
    local calls = remote.mock "handle_input".calls
    lu.assertEquals(#calls, 2)
    lu.assertEquals(calls[1][1], { time_stamp = 0, item = items.duplicate.index, value = press.quantiseOfScene(1, state.duplicate) })
    lu.assertEquals(calls[2][1], { time_stamp = 0, item = items.setup.index, value = press.setupLaunchMode })
    lu.assertEquals(state.heldRelaunches, {})
  end

  -- the duplicate button
  function TestProcessLaunchnik:testDuplicateButtonSwitchesBetweenLaunchModeAndDuplicateMode()
    lu.assertTrue(receive(controlChange, c.duplicate, 127))
    lu.assertEquals(handledInput(), { time_stamp = 0, item = items.setup.index, value = press.setupSourcePicking })

    remote.clearMocks()
    state.setup = press.setupFirstClipDestinationPicking + press.buttonIndex(3, 2)
    lu.assertTrue(receive(controlChange, c.duplicate, 127))
    lu.assertEquals(handledInput(), { time_stamp = 0, item = items.setup.index, value = press.setupLaunchMode })
  end

  -- on the Launchpad Pro and the Launchpad Pro [MK3], Clear and Duplicate
  -- with Shift held enter clear mode and duplicate mode with patterns (see
  -- ADR 0023 of the Launchnik repository); the other surfaces have no Shift
  -- button of their own, and their Shift layers give the buttons other
  -- meanings
  function TestProcessLaunchnik:testClearAndDuplicateWithShiftHeldEnterTheModesWithPatterns()
    if not c.shiftWithPatterns then
      lu.assertNil(c.shiftWithPatterns)
      return
    end
    shift.setShifted(true)
    setTime(1000)
    lu.assertTrue(receive(controlChange, c.clear, 127))
    lu.assertEquals(handledInput(), { time_stamp = 0, item = items.setup.index, value = press.setupClearModeWithPatterns })
    remote.clearMocks()
    lu.assertTrue(receive(controlChange, c.duplicate, 127))
    lu.assertEquals(handledInput(), { time_stamp = 0, item = items.setup.index, value = press.setupSourcePickingWithPatterns })
    -- the buttons leave the modes with patterns, with or without Shift
    remote.clearMocks()
    setTime(5000)
    state.setup = press.setupClearModeWithPatterns
    lu.assertTrue(receive(controlChange, c.clear, 127))
    lu.assertEquals(handledInput(), { time_stamp = 0, item = items.setup.index, value = press.setupLaunchMode })
    remote.clearMocks()
    shift.setShifted(false)
    state.setup = press.setupSourcePickingWithPatterns
    lu.assertTrue(receive(controlChange, c.duplicate, 127))
    lu.assertEquals(handledInput(), { time_stamp = 0, item = items.setup.index, value = press.setupLaunchMode })
  end

  -- in clear mode with patterns, a pad whose clip has a Rec'n'Run pattern is
  -- cleared with patterns; one without is refused, with an alert
  function TestProcessLaunchnik:testPadInClearModeWithPatterns()
    state.setup = press.setupClearModeWithPatterns
    state.present[press.buttonIndex(3, 2)] = true
    state.patterns[press.buttonIndex(3, 2)][1] = 4
    state.present[press.buttonIndex(4, 2)] = true
    state.cvModes[4][1] = press.cvModeUnipolar
    lu.assertTrue(receive(noteOn, pad(3, 2), 127))
    local calls = remote.mock "handle_input".calls
    lu.assertEquals(#calls, 3)
    lu.assertEquals(calls[2][1], { time_stamp = 0, item = items.duplicate.index, value = press.clearOfButton(3, 2, 0, true) })
    receive(noteOn, pad(3, 2), 0)
    remote.clearMocks()
    lu.assertTrue(receive(noteOn, pad(4, 2), 127))
    lu.assertEquals(handledInput(), { time_stamp = 0, item = items.duplicate.index, value = press.refusedClearPatternOf(0) })
  end

  -- duplicate mode with patterns refuses a source without a Rec'n'Run
  -- pattern, keeps a pattern track's copies on its track and gives the copy
  -- the pattern of its row on output A
  function TestProcessLaunchnik:testPadsInDuplicateModeWithPatterns()
    state.setup = press.setupSourcePickingWithPatterns
    state.present[press.buttonIndex(3, 2)] = true
    state.patterns[press.buttonIndex(3, 2)][1] = 4
    state.present[press.buttonIndex(4, 2)] = true
    state.cvModes[4][1] = press.cvModeBipolar
    lu.assertTrue(receive(noteOn, pad(4, 2), 127))
    lu.assertEquals(handledInput(), { time_stamp = 0, item = items.duplicate.index, value = press.refusedDuplicatePatternOf(0) })
    receive(noteOn, pad(4, 2), 0)
    remote.clearMocks()
    lu.assertTrue(receive(noteOn, pad(3, 2), 127))
    lu.assertEquals(handledInput(), { time_stamp = 0, item = items.setup.index, value = press.setupFirstClipDestinationPickingWithPatterns + press.buttonIndex(3, 2) })
    receive(noteOn, pad(3, 2), 0)
    state.setup = press.setupFirstClipDestinationPickingWithPatterns + press.buttonIndex(3, 2)
    remote.clearMocks()
    lu.assertTrue(receive(noteOn, pad(5, 6), 127))
    lu.assertEquals(#remote.mock "handle_input".calls, 0)
    receive(noteOn, pad(5, 6), 0)
    lu.assertTrue(receive(noteOn, pad(3, 6), 127))
    local copied = {}
    for _, call in ipairs(remote.mock "handle_input".calls) do
      copied[call[1].item] = call[1].value
    end
    lu.assertEquals((press.unpackOutputSettings(copied[items.track3clip6a.index])), 5)
    lu.assertEquals(copied[items.duplicate.index], press.duplicateOfButton(3, 2, 6, 0, true))
    lu.assertEquals(copied[items.setup.index], press.setupLaunchMode)
  end

  function TestProcessLaunchnik:testDuplicateButtonDoesNothingInSetupModeAndClearMode()
    for _, step in ipairs({ press.setupClipPicking, press.setupClearMode }) do
      remote.clearMocks()
      state.setup = step
      lu.assertTrue(receive(controlChange, c.duplicate, 127))
      lu.assertEquals(#remote.mock "handle_input".calls, 0)
    end
  end

  function TestProcessLaunchnik:testReleasingDuplicateButtonDoesNothing()
    lu.assertFalse(receive(controlChange, c.duplicate, 0))
    lu.assertEquals(#remote.mock "handle_input".calls, 0)
  end

  function TestProcessLaunchnik:testBackButtonLeavesDuplicateMode()
    state.setup = press.setupSourcePicking
    lu.assertTrue(click(c.back))
    lu.assertEquals(handledInput(), { time_stamp = 0, item = items.setup.index, value = press.setupLaunchMode })
  end

  -- in source picking a pad with a clip picks its launch button, holding no
  -- relaunch press; an empty one does nothing
  function TestProcessLaunchnik:testPadInSourcePickingPicksTheSource()
    state.setup = press.setupSourcePicking
    state.present[press.buttonIndex(3, 2)] = true
    lu.assertTrue(receive(noteOn, pad(3, 2), 127))
    lu.assertEquals(handledInput(), { time_stamp = 0, item = items.setup.index, value = press.setupFirstClipDestinationPicking + press.buttonIndex(3, 2) })
    lu.assertNil(state.heldRelaunches[3])

    remote.clearMocks()
    lu.assertTrue(receive(noteOn, pad(4, 2), 127))
    lu.assertEquals(#remote.mock "handle_input".calls, 0)
  end

  -- the values the host reports about every setting of track 3, row 2
  local function reportSource()
    local source = press.buttonIndex(3, 2)
    state.present[source] = true
    state.colours[source] = 9
    state.fillInPresent[source] = true
    state.fillInColours[source] = 4
    state.fillInOneBarPattern[source] = true
    state.landingColours[source] = 11
    for output = 1, 6 do
      state.patterns[source][output] = output
      state.unipolar[source][output] = 6 - output
      state.fillInBipolar[source][output] = output
      state.landingTransitions[source][output] = output % 5
    end
  end

  -- in destination picking a pad writes every setting of the source to its
  -- launch button through the items of that launch button, then returns to
  -- launch mode
  function TestProcessLaunchnik:testPadInDestinationPickingCopiesTheSource()
    reportSource()
    state.setup = press.setupFirstClipDestinationPicking + press.buttonIndex(3, 2)
    lu.assertTrue(receive(noteOn, pad(5, 7), 127))
    local calls = remote.mock "handle_input".calls
    lu.assertEquals(#calls, 37)
    local written = {}
    for _, call in ipairs(calls) do
      written[call[1].item] = call[1].value
    end
    assertWrittenSwitch(written, "track5clip7switches", "present", 1)
    assertWrittenSwitch(written, "track5clip7switches", "colour", 9)
    assertWrittenSwitch(written, "track5clip7fillinswitches", "present", 1)
    assertWrittenSwitch(written, "track5clip7fillinswitches", "colour", 4)
    assertWrittenSwitch(written, "track5clip7fillinswitches", "oneBarPattern", 1)
    assertWrittenSwitch(written, "track5clip7landingswitches", "present", 0)
    assertWrittenSwitch(written, "track5clip7landingswitches", "colour", 11)
    assertWrittenSetting(written, "track5clip7c", "pattern", 3)
    assertWrittenSetting(written, "track5clip7b", "unipolar", 4)
    assertWrittenSetting(written, "track5clip7fillinf", "bipolar", 6)
    assertWrittenSetting(written, "track5clip7landingd", "transition", 4)
    lu.assertEquals(calls[36][1], { time_stamp = 0, item = items.duplicate.index, value = press.duplicateOfButton(5, 2, 7, 0) })
    lu.assertEquals(calls[37][1], { time_stamp = 0, item = items.setup.index, value = press.setupLaunchMode })
  end

  -- with output A of the source's track in Rec'n'Run mode, a pad on another
  -- track does nothing, and one on the same track copies, moving the
  -- duplicate item on from what Launchnik reported
  function TestProcessLaunchnik:testPadInDestinationPickingStaysOnARecNRunTrack()
    reportSource()
    state.cvModes[3][1] = press.cvModeRecNRun
    state.live[3] = true
    state.setup = press.setupFirstClipDestinationPicking + press.buttonIndex(3, 2)
    lu.assertTrue(receive(noteOn, pad(5, 7), 127))
    lu.assertEquals(#remote.mock "handle_input".calls, 0)
    state.duplicate = press.duplicateOfButton(1, 1, 2, 0)
    lu.assertTrue(receive(noteOn, pad(3, 7), 127))
    local calls = remote.mock "handle_input".calls
    lu.assertEquals(#calls, 37)
    lu.assertEquals(calls[36][1], { time_stamp = 0, item = items.duplicate.index, value = press.duplicateOfButton(3, 2, 7, state.duplicate) })
  end

  function TestProcessLaunchnik:testSourcePadInDestinationPickingDoesNothing()
    reportSource()
    state.setup = press.setupFirstClipDestinationPicking + press.buttonIndex(3, 2)
    lu.assertTrue(receive(noteOn, pad(3, 2), 127))
    lu.assertEquals(#remote.mock "handle_input".calls, 0)
  end

  -- in source picking a scene button with a clip in its scene picks the scene;
  -- in destination picking another scene button copies the whole scene there,
  -- empty launch buttons included, and returns to launch mode
  function TestProcessLaunchnik:testSceneButtonsDuplicateAScene()
    reportSource()
    state.setup = press.setupSourcePicking
    lu.assertTrue(receive(controlChange, 79, 127))
    lu.assertEquals(handledInput(), { time_stamp = 0, item = items.setup.index, value = press.setupFirstSceneDestinationPicking + 1 })

    remote.clearMocks()
    state.setup = press.setupFirstSceneDestinationPicking + 1
    state.present[press.buttonIndex(6, 8)] = true
    lu.assertTrue(receive(controlChange, 19, 127))
    local calls = remote.mock "handle_input".calls
    lu.assertEquals(#calls, 8 * 35 + 2)
    local written = {}
    for _, call in ipairs(calls) do
      written[call[1].item] = call[1].value
    end
    assertWrittenSwitch(written, "track3clip8switches", "present", 1)
    assertWrittenSwitch(written, "track3clip8switches", "colour", 9)
    assertWrittenSwitch(written, "track6clip8switches", "present", 0)
    lu.assertEquals(calls[#calls - 1][1], { time_stamp = 0, item = items.duplicate.index, value = press.duplicateOfScene(2, 8, 0) })
    lu.assertEquals(calls[#calls][1], { time_stamp = 0, item = items.setup.index, value = press.setupLaunchMode })
    lu.assertEquals(state.heldRelaunches, {})
  end

  -- only surfaces with a button of their own for it have Launchnik's record
  -- button
  if c.launchnikRecord then
    function TestProcessLaunchnik:testRecordButtonSwitchesRecordMode()
      state.live[2] = true
      state.recordState = press.recordOff
      lu.assertTrue(receive(controlChange, c.launchnikRecord, 127))
      lu.assertEquals(handledInput(), { time_stamp = 0, item = items.recordmode.index, value = 1 })
      remote.clearMocks()
      -- letting go does nothing
      receive(controlChange, c.launchnikRecord, 0)
      lu.assertEquals(#remote.mock "handle_input".calls, 0)
      state.recordMode = true
      state.recordState = press.recordRecording
      receive(controlChange, c.launchnikRecord, 127)
      lu.assertEquals(handledInput(), { time_stamp = 0, item = items.recordmode.index, value = 0 })
    end

    -- in setup mode too
    function TestProcessLaunchnik:testRecordButtonWorksInEveryMode()
      state.live[2] = true
      state.recordState = press.recordOff
      for _, setup in ipairs({ press.setupClipPicking, 2, press.setupClearMode, press.setupSourcePicking, press.setupQuantiseMode }) do
        remote.clearMocks()
        state.setup = setup
        receive(controlChange, c.launchnikRecord, 127)
        lu.assertEquals(handledInput(), { time_stamp = 0, item = items.recordmode.index, value = 1 })
      end
    end

    -- while no track is live, it also writes a refused record, so that
    -- Launchnik shows an alert box
    function TestProcessLaunchnik:testRecordButtonShowsAnAlertWhileNoTrackIsLive()
      state.recordState = press.recordOff
      state.duplicate = 5
      for track = 1, 8 do
        state.live[track] = false
      end
      lu.assertTrue(receive(controlChange, c.launchnikRecord, 127))
      local calls = remote.mock "handle_input".calls
      lu.assertEquals(#calls, 2)
      lu.assertEquals(calls[1][1], { time_stamp = 0, item = items.recordmode.index, value = 1 })
      lu.assertEquals(calls[2][1], { time_stamp = 0, item = items.duplicate.index, value = press.refusedRecordOf(5) })
    end

    function TestProcessLaunchnik:testRecordButtonDoesNothingWhileTheLengthIsUnderOneBar()
      state.live[2] = true
      state.recordState = press.recordInactive
      lu.assertTrue(receive(controlChange, c.launchnikRecord, 127))
      lu.assertEquals(#remote.mock "handle_input".calls, 0)
    end
  end

  -- record mode can be switched on by Launchnik's panel, so that every
  -- surface records in it
  function TestProcessLaunchnik:testPadRecordsOnALiveTrackInRecordMode()
    state.recordMode = true
    state.recordState = press.recordOn
    state.live[2] = true
    state.recordPicks[2] = 5
    state.present[press.buttonIndex(2, 5)] = true
    lu.assertTrue(receive(noteOn, pad(2, 5), 127))
    local calls = remote.mock "handle_input".calls
    lu.assertEquals(#calls, 3)
    lu.assertEquals(calls[1][1], { time_stamp = 0, item = items.track2selection.index, value = 5 })
    lu.assertEquals(calls[2][1], { time_stamp = 0, item = items.track2relaunch.index, value = 1 })
    lu.assertEquals(calls[3][1], { time_stamp = 0, item = items.track2record.index, value = 13 })
    -- letting go lets go of the relaunch press
    remote.clearMocks()
    receive(noteOn, pad(2, 5), 0)
    lu.assertEquals(handledInput(), { time_stamp = 0, item = items.track2relaunch.index, value = 0 })
  end

  -- it launches as usual on a track that is not live, while record mode is
  -- off, and while the length is under one bar
  function TestProcessLaunchnik:testPadLaunchesAsUsualWhereNothingRecords()
    state.present[press.buttonIndex(2, 5)] = true
    for _, case in ipairs({ { true, press.recordOn, false }, { false, press.recordOff, true }, { false, press.recordRecording, true }, { true, press.recordInactive, true } }) do
      remote.clearMocks()
      state.recordMode, state.recordState, state.live[2] = case[1], case[2], case[3]
      receive(noteOn, pad(2, 5), 127)
      local calls = remote.mock "handle_input".calls
      lu.assertEquals(#calls, 2)
      lu.assertEquals(calls[1][1].item, items.track2selection.index)
      lu.assertEquals(calls[2][1].item, items.track2relaunch.index)
    end
  end

  function TestProcessLaunchnik:testPadTurnsAnEmptyRecordClipOnWithThePatternOfItsRow()
    state.recordMode = true
    state.recordState = press.recordOn
    state.live[2] = true
    state.cvModes[2][1] = press.cvModeRecNRun
    local index = press.buttonIndex(2, 5)
    state.present[index] = false
    state.colours[index] = 4
    -- output A is in Rec'n'Run mode, so B is put in pattern mode; the empty
    -- launch button still has pattern 1 on it, from a clip it held before
    state.cvModes[2][2] = press.cvModePattern
    state.patterns[index][2] = 0
    lu.assertTrue(receive(noteOn, pad(2, 5), 127))
    local calls = remote.mock "handle_input".calls
    lu.assertEquals(#calls, 5)
    lu.assertEquals(calls[1][1], { time_stamp = 0, item = items.track2clip5switches.index, value = press.packSwitches(true, 4, false, false) })
    lu.assertEquals(calls[2][1], { time_stamp = 0, item = items.track2clip5b.index, value = press.packOutputSettings(4, 0, 12, 0) })
    lu.assertEquals(calls[3][1], { time_stamp = 0, item = items.track2selection.index, value = 5 })
    lu.assertEquals(calls[5][1], { time_stamp = 0, item = items.track2record.index, value = 5 })
  end

  -- a scene button records into its row on every live track and launches the
  -- others as usual
  function TestProcessLaunchnik:testSceneButtonRecordsOnTheLiveTracks()
    state.recordMode = true
    state.recordState = press.recordOn
    for track = 1, 8 do
      state.live[track] = track == 2 or track == 7
      state.present[press.buttonIndex(track, 3)] = track <= 3
    end
    lu.assertTrue(receive(controlChange, 69, 127))
    local written = {}
    for _, call in ipairs(remote.mock "handle_input".calls) do
      lu.assertNil(written[call[1].item])
      written[call[1].item] = call[1].value
    end
    for track = 1, 8 do
      local name = "track" .. track
      -- an empty launch button stops its track, unless it records
      lu.assertEquals(written[items[name .. "selection"].index], (track <= 3 or track == 7) and 3 or 0)
      lu.assertEquals(written[items[name .. "relaunch"].index], 1)
      lu.assertEquals(written[items[name .. "record"].index], state.live[track] and 3 or nil)
      -- only the empty one that records gets a clip
      lu.assertEquals(written[items[name .. "clip3switches"].index] ~= nil, track == 7)
    end
    -- letting go lets go of every relaunch press
    remote.clearMocks()
    receive(controlChange, 69, 0)
    lu.assertEquals(#remote.mock "handle_input".calls, 8)
  end

  -- the host reports record mode and the picks
  function TestProcessLaunchnik:testStateRecords()
    lu.assertFalse(state.records(2))
    state.recordMode, state.recordState, state.live[2], state.live[3] = true, press.recordOn, true, false
    lu.assertTrue(state.records(2))
    lu.assertFalse(state.records(3))
    state.recordState = press.recordInactive
    lu.assertFalse(state.records(2))
  end
end
