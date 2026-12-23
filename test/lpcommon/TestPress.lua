local test = require "test.lib._"
local lu = test.luaUnit
local press = require "src.lpcommon.lib.launchnik.press"

-- The cases are those of tests/PressTest.cpp in the Launchnik repository: the
-- surface has to change what the device's own panel changes. Tracks count from
-- 1 here and from 0 there.
TestPress = {}

local launchMode = press.setupLaunchMode
local clipPicking = press.setupClipPicking
local editing = press.setupFirstClipEditing + press.buttonIndex(4, 6)
local picked = press.buttonIndex(4, 6)
local fillInEditing = press.setupFirstFillInEditing + press.buttonIndex(4, 6)
local landingEditing = press.setupFirstLandingEditing + press.buttonIndex(4, 6)
local introEditing = press.setupFirstIntroEditing + press.buttonIndex(4, 6)
local outroEditing = press.setupFirstOutroEditing + press.buttonIndex(4, 6)

-- the colours of the clips of a scene, by track, which clearing keeps
local sceneColours = { 5, 5, 5, 5, 5, 5, 5, 5 }

function TestPress:testButtonIndexCountsDownTrackOneFirst()
  lu.assertEquals(press.buttonIndex(1, 1), 0)
  lu.assertEquals(press.buttonIndex(1, 8), 7)
  lu.assertEquals(press.buttonIndex(2, 1), 8)
  lu.assertEquals(press.buttonIndex(8, 8), 63)
end

function TestPress:testLaunchModeSelectsTheClip()
  lu.assertEquals(press.launchButton(launchMode, 3, 5, true, press.edited(false)), { kind = "selection", track = 3, value = 5 })
  lu.assertEquals(press.launchButton(launchMode, 8, 8, true, press.edited(false)), { kind = "selection", track = 8, value = 8 })
end

function TestPress:testLaunchModeEmptyLaunchButtonSelectsStop()
  lu.assertEquals(press.launchButton(launchMode, 3, 5, false, press.edited(false)), { kind = "selection", track = 3, value = 0 })
end

function TestPress:testStopButtonSelectsStop()
  lu.assertEquals(press.stopButton(5), { kind = "selection", track = 5, value = 0 })
end

-- the same cases as the function button tests of PressTest.cpp
function TestPress:testFunctionButtonInStopFunctionSelectsStop()
  lu.assertEquals(press.functionButton(press.functionStop, 5, true, true, false), { kind = "selection", track = 5, value = 0 })
  lu.assertNil(press.functionButton(press.functionStop, 5, true, false, false))
end

function TestPress:testFunctionButtonIsHeldDownAsMuteOrSoloButton()
  lu.assertEquals(press.functionButton(press.functionMute, 3, true, true, false), { kind = "mute", track = 3, value = 1 })
  lu.assertEquals(press.functionButton(press.functionMute, 3, true, false, false), { kind = "mute", track = 3, value = 0 })
  lu.assertEquals(press.functionButton(press.functionSolo, 8, true, true, false), { kind = "solo", track = 8, value = 1 })
  lu.assertEquals(press.functionButton(press.functionSolo, 8, true, false, false), { kind = "solo", track = 8, value = 0 })
end

function TestPress:testFunctionButtonOfATrackWithoutClipsDoesNothing()
  lu.assertNil(press.functionButton(press.functionStop, 5, false, true, false))
  lu.assertNil(press.functionButton(press.functionMute, 5, false, true, false))
  lu.assertNil(press.functionButton(press.functionSolo, 5, false, true, false))
  -- a button that is held down can still be let go of
  lu.assertEquals(press.functionButton(press.functionMute, 5, false, false, false), { kind = "mute", track = 5, value = 0 })
  lu.assertNil(press.functionButton(press.functionMute, 9, true, true, false))
end

function TestPress:testFunctionSelectButtonChoosesItsFunction()
  lu.assertEquals(press.functionSelectButton(press.functionStop, press.functionMute), { kind = "function", value = 1 })
  lu.assertEquals(press.functionSelectButton(press.functionStop, press.functionSolo), { kind = "function", value = 2 })
  lu.assertEquals(press.functionSelectButton(press.functionMute, press.functionStop), { kind = "function", value = 0 })
  lu.assertEquals(press.functionSelectButton(press.functionLive, press.functionStop), { kind = "function", value = 0 })
  lu.assertNil(press.functionSelectButton(press.functionStop, -1))
end

function TestPress:testFunctionSelectButtonOfTheChosenFunctionChoosesLive()
  lu.assertEquals(press.functionSelectButton(press.functionStop, press.functionStop), { kind = "function", value = 3 })
  lu.assertEquals(press.functionSelectButton(press.functionMute, press.functionMute), { kind = "function", value = 3 })
  lu.assertEquals(press.functionSelectButton(press.functionSolo, press.functionSolo), { kind = "function", value = 3 })
end

-- the Launchpad MK2 has a function select button for live
function TestPress:testFunctionSelectButtonForLiveChoosesLive()
  lu.assertEquals(press.functionSelectButton(press.functionMute, press.functionLive), { kind = "function", value = 3 })
  lu.assertEquals(press.functionSelectButton(press.functionLive, press.functionLive), { kind = "function", value = 3 })
  lu.assertNil(press.functionSelectButton(press.functionStop, 4))
end

-- the Launchpad Mini [MK3] has one button that steps through the functions
function TestPress:testFunctionCycleButtonStepsThroughTheFunctions()
  lu.assertEquals(press.functionCycleButton(press.functionLive), { kind = "function", value = press.functionStop })
  lu.assertEquals(press.functionCycleButton(press.functionStop), { kind = "function", value = press.functionSolo })
  lu.assertEquals(press.functionCycleButton(press.functionSolo), { kind = "function", value = press.functionMute })
  lu.assertEquals(press.functionCycleButton(press.functionMute), { kind = "function", value = press.functionLive })
end

function TestPress:testLiveButtonSwitchesItsTrackLive()
  lu.assertEquals(press.functionButton(press.functionLive, 4, true, true, false), { kind = "live", track = 4, value = 1 })
  lu.assertEquals(press.functionButton(press.functionLive, 4, true, true, true), { kind = "live", track = 4, value = 0 })
  -- also on a track without clips
  lu.assertEquals(press.functionButton(press.functionLive, 4, false, true, false), { kind = "live", track = 4, value = 1 })
  -- letting go does nothing
  lu.assertNil(press.functionButton(press.functionLive, 4, true, false, true))
  lu.assertNil(press.functionButton(press.functionLive, 9, true, true, false))
end

function TestPress:testSetupButtonSwitchesBetweenLaunchModeAndClipPicking()
  lu.assertEquals(press.setupButton(launchMode), { kind = "setup", value = clipPicking })
  lu.assertEquals(press.setupButton(clipPicking), { kind = "setup", value = launchMode })
  -- from clip editing it leaves setup mode altogether
  lu.assertEquals(press.setupButton(editing), { kind = "setup", value = launchMode })
end

function TestPress:testClipPickingOpensThePressedLaunchButton()
  lu.assertEquals(press.launchButton(clipPicking, 1, 1, false, press.edited(false)), { kind = "setup", value = 2 })
  lu.assertEquals(press.launchButton(clipPicking, 8, 8, true, press.edited(false)), { kind = "setup", value = 65 })
  lu.assertEquals(press.launchButton(clipPicking, 4, 6, true, press.edited(false)), { kind = "setup", value = editing })
end

function TestPress:testClipEditingToggleSwitchesThePickedClip()
  lu.assertEquals(press.launchButton(editing, 8, 1, false, press.edited(false)), { kind = "switches", index = picked, value = 1 })
  lu.assertEquals(press.launchButton(editing, 8, 1, false, press.edited(true)), { kind = "switches", index = picked, value = 0 })
end

function TestPress:testBackButtonGoesBackOneStep()
  lu.assertNil(press.backButton(launchMode))
  lu.assertEquals(press.backButton(clipPicking), { kind = "setup", value = launchMode })
  lu.assertEquals(press.backButton(editing), { kind = "setup", value = clipPicking })
  -- from fill-in editing it returns to clip editing of the same launch
  -- button, and from landing editing to fill-in editing
  lu.assertEquals(press.backButton(fillInEditing), { kind = "setup", value = editing })
  lu.assertEquals(press.backButton(landingEditing), { kind = "setup", value = fillInEditing })
  -- from intro editing to landing editing, and from outro editing to intro
  -- editing
  lu.assertEquals(press.backButton(introEditing), { kind = "setup", value = landingEditing })
  lu.assertEquals(press.backButton(outroEditing), { kind = "setup", value = introEditing })
end

-- held, it goes straight back to clip picking from fill-in, landing, intro
-- and outro editing; elsewhere it does what a click does
function TestPress:testHeldBackButtonReturnsToClipPicking()
  for _, step in ipairs({ fillInEditing, landingEditing, introEditing, outroEditing }) do
    lu.assertEquals(press.heldBackButton(step), { kind = "setup", value = clipPicking })
  end
  lu.assertEquals(press.heldBackButton(editing), { kind = "setup", value = clipPicking })
  lu.assertEquals(press.heldBackButton(clipPicking), { kind = "setup", value = launchMode })
  lu.assertEquals(press.heldBackButton(press.setupClearMode), { kind = "setup", value = launchMode })
  lu.assertEquals(press.heldBackButton(press.setupSourcePicking), { kind = "setup", value = launchMode })
  lu.assertNil(press.heldBackButton(launchMode))
  lu.assertEquals(press.holdMilliseconds, 200)
end

-- output A in pattern mode, B unipolar, C bipolar, the others as on a new
-- device; transitions off, except C at B and D at D
local function mixedModes(present)
  return press.edited(present, { 2, 1, 0, 1, 1, 1 }, { 0, 0, 2, 4, 0, 0 })
end

-- the change a press makes to one setting of an output of mixedModes, whose
-- other settings are those of a new clip in row 1 and its transitions: all
-- four are one value
-- a step of a unipolar or bipolar value, which is counted in quarter steps
local step = press.quarterStepCount

-- the value that the button of a column gives an output of mixedModes: the
-- values are unipolar 0 and bipolar 0, whose own buttons raise them by a
-- quarter step, while the other buttons set their step
local function columnValue(setting, column)
  return press.pressedValue(setting == "unipolar" and 0 or press.bipolarZero, column - 1)
end

local function settingChange(prefix, setting, output, value)
  local settings = { pattern = 0, unipolar = 0, bipolar = 12, transition = ({ 0, 0, 2, 4, 0, 0 })[output] }
  settings[setting] = value
  return { kind = prefix .. "output", index = picked, output = output, value = press.packOutputSettings(settings.pattern, settings.unipolar, settings.bipolar, settings.transition) }
end

function TestPress:testClipEditingColourRows()
  for column = 1, 7 do
    lu.assertEquals(press.launchButton(editing, column, 1, false, press.edited(true)),
      { kind = "switches", index = picked, value = 1 + 2 * (column - 1) })
    lu.assertEquals(press.launchButton(editing, column, 2, false, press.edited(true)),
      { kind = "switches", index = picked, value = 1 + 2 * (7 + column - 1) })
  end
  -- column 8 of the second colour row is not a control
  lu.assertNil(press.launchButton(editing, 8, 2, false, press.edited(true)))
end

function TestPress:testClipEditingPatternMode()
  -- output A, in row 3, is in pattern mode: all eight columns are patterns;
  -- the first is the one chosen, and clicking it leaves no pattern
  lu.assertEquals(press.launchButton(editing, 1, 3, false, mixedModes(true)),
    settingChange("", "pattern", 1, press.noPattern))
  for column = 2, 8 do
    lu.assertEquals(press.launchButton(editing, column, 3, false, mixedModes(true)),
      settingChange("", "pattern", 1, column - 1))
  end
  -- with no pattern, any column chooses its pattern, the first included
  local none = mixedModes(true)
  none.patterns[1] = press.noPattern
  for column = 1, 8 do
    lu.assertEquals(press.launchButton(editing, column, 3, false, none),
      settingChange("", "pattern", 1, column - 1))
  end
end

function TestPress:testClipEditingRecNRunModeChangesNothing()
  -- output A in Rec'n'Run mode emits the pattern of the clip's row, which
  -- cannot be changed
  local edited = mixedModes(true)
  edited.cvModes[1] = press.cvModeRecNRun
  for column = 1, 8 do
    lu.assertNil(press.launchButton(editing, column, 3, false, edited))
  end
end

function TestPress:testClipEditingUnipolarAndBipolarValues()
  for column = 1, 7 do
    lu.assertEquals(press.launchButton(editing, column, 4, false, mixedModes(true)),
      settingChange("", "unipolar", 2, columnValue("unipolar", column)))
    lu.assertEquals(press.launchButton(editing, column, 5, false, mixedModes(true)),
      settingChange("", "bipolar", 3, columnValue("bipolar", column)))
    lu.assertEquals(press.launchButton(editing, column, 8, false, mixedModes(true)),
      settingChange("", "unipolar", 6, columnValue("unipolar", column)))
  end
end

-- the same cases as TestAPressOfTheLitButtonRaisesByAQuarterStep of
-- LauncherTest.cpp
function TestPress:testPressedValue()
  lu.assertEquals(press.pressedValue(0, 2), 2 * step)
  lu.assertEquals(press.pressedValue(2 * step, 2), 2 * step + 1)
  lu.assertEquals(press.pressedValue(2 * step + 1, 2), 2 * step + 2)
  lu.assertEquals(press.pressedValue(2 * step + 2, 2), 2 * step + 3)
  lu.assertEquals(press.pressedValue(2 * step + 3, 2), 2 * step)
  lu.assertEquals(press.pressedValue(2 * step + 3, 4), 4 * step)
  lu.assertEquals(press.pressedValue(2 * step + 3, 1), 1 * step)
  lu.assertEquals(press.pressedValue(0, 0), 1)
  lu.assertEquals(press.pressedValue(6 * step, 6), 6 * step)
end

-- the same cases as TestAPressOfTheLitButtonRaisesTheValue of PressTest.cpp:
-- a press of the button that is lit raises the value by a quarter of the way
-- to the next button, three times, and then goes back; any other button sets
-- its own value; the top button stays as it is
function TestPress:testAPressOfTheLitButtonRaisesTheValue()
  local values = { patterns = { 0, 0, 0, 0, 0, 0 }, unipolar = { 0, 2 * step, 0, 0, 0, 0 }, bipolar = { 12, 12, 4 * step, 12, 12, 12 } }
  local function settings()
    return press.edited(true, { 2, 1, 0, 1, 1, 1 }, { 0, 0, 0, 0, 0, 0 }, false, values)
  end
  for count = 1, 4 do
    local unipolar = press.launchButton(editing, 3, 4, false, settings())
    lu.assertEquals(unipolar, { kind = "output", index = picked, output = 2, value = press.packOutputSettings(0, 2 * step + count % 4, 12, 0) })
    values.unipolar[2] = 2 * step + count % 4
    local bipolar = press.launchButton(editing, 5, 5, false, settings())
    lu.assertEquals(bipolar, { kind = "output", index = picked, output = 3, value = press.packOutputSettings(0, 0, 4 * step + count % 4, 0) })
    values.bipolar[3] = 4 * step + count % 4
  end
  -- another button forgets the quarter steps
  values.unipolar[2] = 2 * step + 3
  lu.assertEquals(press.launchButton(editing, 6, 4, false, settings()).value, press.packOutputSettings(0, 5 * step, 12, 0))
  lu.assertEquals(press.launchButton(editing, 2, 4, false, settings()).value, press.packOutputSettings(0, 1 * step, 12, 0))
  -- the top button does not raise, the bottom one of a bipolar output does
  values.unipolar[2] = 6 * step
  lu.assertEquals(press.launchButton(editing, 7, 4, false, settings()).value, press.packOutputSettings(0, 6 * step, 12, 0))
  values.bipolar[3] = 0
  lu.assertEquals(press.launchButton(editing, 1, 5, false, settings()).value, press.packOutputSettings(0, 0, 1, 0))
  -- the same goes for a fill-in
  lu.assertEquals(press.fillInEditingLaunchButton(fillInEditing, 1, 5, settings(), values),
    { { kind = "fillinoutput", index = picked, output = 3, value = press.packOutputSettings(0, 0, 1, 0) } })
end

function TestPress:testClipEditingTransitionButtonGoesRound()
  lu.assertEquals(press.launchButton(editing, 8, 4, false, mixedModes(true)),
    settingChange("", "transition", 2, 1))
  lu.assertEquals(press.launchButton(editing, 8, 5, false, mixedModes(true)),
    settingChange("", "transition", 3, 3))
  -- after D it is off again
  lu.assertEquals(press.launchButton(editing, 8, 6, false, mixedModes(true)),
    settingChange("", "transition", 4, 0))
end

function TestPress:testClipEditingUnusedLaunchButtonsDoNothing()
  lu.assertNil(press.launchButton(editing, 8, 2, true, press.edited(true)))
end

function TestPress:testClipEditingWithoutClipHasNoColourOrCVControls()
  for row = 1, 8 do
    lu.assertNil(press.launchButton(editing, 3, row, false, mixedModes(false)))
  end
  lu.assertNil(press.launchButton(editing, 8, 4, false, mixedModes(false)))
end

function TestPress:testSceneButtonSelectsItsRowOnEveryTrack()
  local holdsClip = { true, true, true, true, true, true, true, true }
  local changes = press.sceneButton(press.setupLaunchMode, 3, holdsClip, sceneColours, 0)
  lu.assertEquals(#changes, 16)
  for track = 1, 8 do
    lu.assertEquals(changes[track], { kind = "selection", track = track, value = 3 })
    -- each track's relaunch press is held down as well
    lu.assertEquals(changes[8 + track], { kind = "relaunch", track = track, value = 1 })
  end
end

function TestPress:testLaunchHoldsTheRelaunchPressInLaunchModeOnly()
  lu.assertEquals(press.relaunchButton(launchMode, 3, true), { kind = "relaunch", track = 3, value = 1 })
  lu.assertNil(press.relaunchButton(clipPicking, 3, true))
  lu.assertNil(press.relaunchButton(editing, 3, true))
  -- letting go is passed on in every mode
  lu.assertEquals(press.relaunchButton(clipPicking, 3, false), { kind = "relaunch", track = 3, value = 0 })
  lu.assertNil(press.relaunchButton(launchMode, 9, true))
end

function TestPress:testAShowPressShowsAClipInLaunchModeOnly()
  lu.assertEquals(press.showButton(launchMode, 3, 6, true, true), { kind = "show", value = press.buttonIndex(3, 6) + 1 })
  lu.assertEquals(press.showButton(launchMode, 1, 1, true, true), { kind = "show", value = 1 })
  lu.assertEquals(press.showButton(launchMode, 8, 8, true, true), { kind = "show", value = 64 })
  -- an empty launch button shows nothing
  lu.assertNil(press.showButton(launchMode, 3, 6, false, true))
  lu.assertNil(press.showButton(clipPicking, 3, 6, true, true))
  lu.assertNil(press.showButton(editing, 3, 6, true, true))
  lu.assertNil(press.showButton(launchMode, 9, 6, true, true))
  -- letting go is passed on in every mode
  lu.assertEquals(press.showButton(clipPicking, 3, 6, false, false), { kind = "show", value = 0 })
end

function TestPress:testSceneButtonStopsTracksWithAnEmptyLaunchButton()
  local holdsClip = { true, false, false, true, false, false, false, true }
  local changes = press.sceneButton(press.setupLaunchMode, 8, holdsClip, sceneColours, 0)
  lu.assertEquals(#changes, 16)
  for track = 1, 8 do
    lu.assertEquals(changes[track], { kind = "selection", track = track, value = holdsClip[track] and 8 or 0 })
  end
end

function TestPress:testSceneButtonOfAnEmptySceneStopsEveryTrack()
  local holdsClip = { false, false, false, false, false, false, false, false }
  local changes = press.sceneButton(press.setupLaunchMode, 1, holdsClip, sceneColours, 0)
  lu.assertEquals(#changes, 16)
  for track = 1, 8 do
    lu.assertEquals(changes[track], { kind = "selection", track = track, value = 0 })
  end
end

function TestPress:testSceneButtonDoesNothingInClipEditing()
  local holdsClip = { true, true, true, true, true, true, true, true }
  lu.assertEquals(press.sceneButton(editing, 3, holdsClip, sceneColours, 0), {})
end

-- from the bottom: immediate, one beat, half a bar, 1, 2, 4, 8 and 16 bars
function TestPress:testSceneButtonInClipPickingChoosesItsLengthAndLeavesSetupMode()
  local holdsClip = { true, true, true, true, true, true, true, true }
  for scene = 1, 8 do
    lu.assertEquals(press.sceneButton(press.setupClipPicking, scene, holdsClip, sceneColours, 0), {
      { kind = "length", value = 8 - scene },
      { kind = "setup", value = press.setupLaunchMode },
    })
  end
end

function TestPress:testSetupNumbering()
  lu.assertEquals(press.setupFirstFillInEditing, 66)
  lu.assertFalse(press.isClipEditing(clipPicking))
  lu.assertTrue(press.isClipEditing(2))
  lu.assertTrue(press.isClipEditing(65))
  lu.assertFalse(press.isClipEditing(66))
  lu.assertFalse(press.isFillInEditing(65))
  lu.assertTrue(press.isFillInEditing(66))
  lu.assertTrue(press.isFillInEditing(129))
  lu.assertFalse(press.isFillInEditing(130))
  lu.assertEquals(press.setupFirstLandingEditing, 130)
  lu.assertFalse(press.isLandingEditing(129))
  lu.assertTrue(press.isLandingEditing(130))
  lu.assertTrue(press.isLandingEditing(193))
  lu.assertFalse(press.isLandingEditing(194))
  lu.assertEquals(press.setupClearMode, 322)
  lu.assertNil(press.pickedButton(press.setupClearMode))
  lu.assertNil(press.pickedButton(launchMode))
  lu.assertNil(press.pickedButton(clipPicking))
  lu.assertEquals(press.pickedButton(editing), picked)
  lu.assertEquals(press.pickedButton(fillInEditing), picked)
  lu.assertEquals(press.pickedButton(landingEditing), picked)
  lu.assertEquals(press.setupFirstIntroEditing, 194)
  lu.assertTrue(press.isIntroEditing(194))
  lu.assertTrue(press.isIntroEditing(257))
  lu.assertFalse(press.isIntroEditing(258))
  lu.assertEquals(press.setupFirstOutroEditing, 258)
  lu.assertTrue(press.isOutroEditing(258))
  lu.assertTrue(press.isOutroEditing(321))
  lu.assertFalse(press.isOutroEditing(322))
  lu.assertEquals(press.pickedButton(introEditing), picked)
  lu.assertEquals(press.pickedButton(outroEditing), picked)
end


function TestPress:testSetupButtonLeavesFillInEditing()
  lu.assertEquals(press.setupButton(fillInEditing), { kind = "setup", value = launchMode })
end

function TestPress:testForwardButtonGoesForwardOneStepWithAClip()
  lu.assertEquals(press.forwardButton(editing, true), { kind = "setup", value = fillInEditing })
  lu.assertNil(press.forwardButton(editing, false))
  lu.assertNil(press.forwardButton(launchMode, true))
  lu.assertNil(press.forwardButton(clipPicking, true))
  -- from fill-in editing on to landing editing, intro editing and outro
  -- editing, whether or not there is a fill-in, landing or intro, but not
  -- beyond
  lu.assertEquals(press.forwardButton(fillInEditing, true), { kind = "setup", value = landingEditing })
  lu.assertNil(press.forwardButton(fillInEditing, false))
  lu.assertEquals(press.forwardButton(landingEditing, true), { kind = "setup", value = introEditing })
  lu.assertEquals(press.forwardButton(introEditing, true), { kind = "setup", value = outroEditing })
  lu.assertNil(press.forwardButton(introEditing, false))
  lu.assertNil(press.forwardButton(outroEditing, true))
end

function TestPress:testFillInButtonFollowsTheButton()
  lu.assertEquals(press.fillInButton(true), { kind = "fillin", value = 1 })
  lu.assertEquals(press.fillInButton(false), { kind = "fillin", value = 0 })
end

function TestPress:testLaunchButtonDoesNothingInFillInEditing()
  lu.assertNil(press.launchButton(fillInEditing, 8, 1, false, press.edited(true)))
  lu.assertNil(press.launchButton(fillInEditing, 1, 2, false, press.edited(true)))
end

local someClipValues = {
  patterns = { 0, 1, 2, 3, 4, 5 },
  -- with quarter steps, which are copied too
  unipolar = { 24, 21, 18, 15, 8, 5 },
  bipolar = { 1, 6, 11, 12, 17, 22 },
}

function TestPress:testFillInEditingDoesNothingElsewhere()
  lu.assertEquals(press.fillInEditingLaunchButton(launchMode, 8, 1, press.edited(false), someClipValues), {})
  lu.assertEquals(press.fillInEditingLaunchButton(clipPicking, 8, 1, press.edited(false), someClipValues), {})
  lu.assertEquals(press.fillInEditingLaunchButton(editing, 8, 1, press.edited(false), someClipValues), {})
end

-- a new fill-in is a copy of its clip's values, with every transition off and
-- one-bar pattern on, in white
function TestPress:testFillInEditingToggleSetsUpANewFillIn()
  local expected = {
    { kind = "fillinswitches", index = picked, value = 1 + 28 + 56 },
  }
  for output = 1, 6 do
    table.insert(expected, { kind = "fillin" .. "output", index = picked, output = output, value = press.packOutputSettings(output - 1, someClipValues.unipolar[output], someClipValues.bipolar[output], 0) })
  end
  lu.assertEquals(press.fillInEditingLaunchButton(fillInEditing, 8, 1, mixedModes(false), someClipValues), expected)
  -- a clip's output with no pattern is copied as it is
  local silent = { patterns = { 0, press.noPattern, 2, 3, 4, 5 }, unipolar = someClipValues.unipolar, bipolar = someClipValues.bipolar }
  lu.assertEquals(press.fillInEditingLaunchButton(fillInEditing, 8, 1, mixedModes(false), silent)[3],
    { kind = "fillinoutput", index = picked, output = 2, value = press.packOutputSettings(press.noPattern, someClipValues.unipolar[2], someClipValues.bipolar[2], 0) })
  lu.assertEquals(press.fillInEditingLaunchButton(fillInEditing, 8, 1, mixedModes(true), someClipValues), {
    { kind = "fillinswitches", index = picked, value = 56 },
  })
end

function TestPress:testFillInEditingColourAndCVRows()
  for column = 1, 7 do
    lu.assertEquals(press.fillInEditingLaunchButton(fillInEditing, column, 1, mixedModes(true), someClipValues), { { kind = "fillinswitches", index = picked, value = 1 + 2 * (column - 1) } })
    lu.assertEquals(press.fillInEditingLaunchButton(fillInEditing, column, 2, mixedModes(true), someClipValues), { { kind = "fillinswitches", index = picked, value = 1 + 2 * (6 + column) } })
    lu.assertEquals(press.fillInEditingLaunchButton(fillInEditing, column, 4, mixedModes(true), someClipValues), { settingChange("fillin", "unipolar", 2, columnValue("unipolar", column)) })
    lu.assertEquals(press.fillInEditingLaunchButton(fillInEditing, column, 5, mixedModes(true), someClipValues), { settingChange("fillin", "bipolar", 3, columnValue("bipolar", column)) })
  end
  for column = 1, 8 do
    lu.assertEquals(press.fillInEditingLaunchButton(fillInEditing, column, 3, mixedModes(true), someClipValues), { settingChange("fillin", "pattern", 1, column == 1 and press.noPattern or column - 1) })
  end
  lu.assertEquals(press.fillInEditingLaunchButton(fillInEditing, 8, 5, mixedModes(true), someClipValues), { settingChange("fillin", "transition", 3, 3) })
  -- the last track of the second colour row is the one-bar pattern switch
  lu.assertEquals(press.fillInEditingLaunchButton(fillInEditing, 8, 2, mixedModes(true), someClipValues), { { kind = "fillinswitches", index = picked, value = 1 + 28 } })
end

function TestPress:testFillInEditingWithoutFillInHasNoColourOrCVControls()
  for row = 1, 8 do
    lu.assertEquals(press.fillInEditingLaunchButton(fillInEditing, 3, row, mixedModes(false), someClipValues), {})
  end
end

function TestPress:testSceneButtonDoesNothingInFillInEditing()
  local holdsClip = { true, true, true, true, true, true, true, true }
  lu.assertEquals(press.sceneButton(fillInEditing, 3, holdsClip, sceneColours, 0), {})
  lu.assertEquals(press.sceneButton(landingEditing, 3, holdsClip, sceneColours, 0), {})
end

function TestPress:testLandingEditingDoesNothingElsewhere()
  lu.assertEquals(press.landingEditingLaunchButton(clipPicking, 8, 1, press.edited(false), someClipValues), {})
  lu.assertEquals(press.landingEditingLaunchButton(fillInEditing, 8, 1, press.edited(false), someClipValues), {})
  lu.assertEquals(press.fillInEditingLaunchButton(landingEditing, 8, 1, press.edited(false), someClipValues), {})
  lu.assertNil(press.launchButton(landingEditing, 8, 1, false, press.edited(true)))
end

-- a new landing is a copy of its clip's values, with every transition off and
-- one-bar pattern on, in white, like a new fill-in
function TestPress:testLandingEditingToggleSetsUpANewLanding()
  local expected = {
    { kind = "landingswitches", index = picked, value = 1 + 28 + 56 },
  }
  for output = 1, 6 do
    table.insert(expected, { kind = "landing" .. "output", index = picked, output = output, value = press.packOutputSettings(output - 1, someClipValues.unipolar[output], someClipValues.bipolar[output], 0) })
  end
  lu.assertEquals(press.landingEditingLaunchButton(landingEditing, 8, 1, mixedModes(false), someClipValues), expected)
  lu.assertEquals(press.landingEditingLaunchButton(landingEditing, 8, 1, mixedModes(true), someClipValues), {
    { kind = "landingswitches", index = picked, value = 56 },
  })
end

function TestPress:testLandingEditingColourAndCVRows()
  lu.assertEquals(press.landingEditingLaunchButton(landingEditing, 3, 2, mixedModes(true), someClipValues), { { kind = "landingswitches", index = picked, value = 1 + 2 * (9) } })
  lu.assertEquals(press.landingEditingLaunchButton(landingEditing, 6, 3, mixedModes(true), someClipValues), { settingChange("landing", "pattern", 1, 5) })
  lu.assertEquals(press.landingEditingLaunchButton(landingEditing, 5, 4, mixedModes(true), someClipValues), { settingChange("landing", "unipolar", 2, 4 * step) })
  lu.assertEquals(press.landingEditingLaunchButton(landingEditing, 1, 5, mixedModes(true), someClipValues), { settingChange("landing", "bipolar", 3, 0) })
  lu.assertEquals(press.landingEditingLaunchButton(landingEditing, 8, 6, mixedModes(true), someClipValues), { settingChange("landing", "transition", 4, 0) })
  -- without a landing there is nothing but the toggle
  lu.assertEquals(press.landingEditingLaunchButton(landingEditing, 3, 2, mixedModes(false), someClipValues), {})
end

function TestPress:testOneBarPatternSwitchGoesOnAndOff()
  local landing = mixedModes(true)
  lu.assertEquals(press.landingEditingLaunchButton(landingEditing, 8, 2, landing, someClipValues), { { kind = "landingswitches", index = picked, value = 1 + 28 } })
  landing.oneBarPattern = true
  lu.assertEquals(press.landingEditingLaunchButton(landingEditing, 8, 2, landing, someClipValues), { { kind = "landingswitches", index = picked, value = 1 } })
  -- not there without a landing
  lu.assertEquals(press.landingEditingLaunchButton(landingEditing, 8, 2, mixedModes(false), someClipValues), {})
  -- in fill-in editing it is the fill-in's
  lu.assertEquals(press.fillInEditingLaunchButton(fillInEditing, 8, 2, mixedModes(true), someClipValues), { { kind = "fillinswitches", index = picked, value = 1 + 28 } })
  lu.assertEquals(press.fillInEditingLaunchButton(fillInEditing, 8, 2, mixedModes(false), someClipValues), {})
end

-- the cases of the clear mode tests of PressTest.cpp
local clearMode = press.setupClearMode

function TestPress:testClearButtonSwitchesBetweenLaunchModeAndClearMode()
  lu.assertEquals(press.clearButton(launchMode), { kind = "setup", value = clearMode })
  lu.assertEquals(press.clearButton(clearMode), { kind = "setup", value = launchMode })
  -- in setup mode it does nothing
  lu.assertNil(press.clearButton(clipPicking))
  lu.assertNil(press.clearButton(editing))
  lu.assertNil(press.clearButton(fillInEditing))
  lu.assertNil(press.clearButton(landingEditing))
end

function TestPress:testSetupAndBackButtonsLeaveClearMode()
  lu.assertEquals(press.setupButton(clearMode), { kind = "setup", value = launchMode })
  lu.assertEquals(press.backButton(clearMode), { kind = "setup", value = launchMode })
  lu.assertNil(press.forwardButton(clearMode, true))
end

function TestPress:testClearModeEmptiesThePressedLaunchButtonAndReturns()
  local current = press.clearOfButton(1, 2, 0)
  lu.assertEquals(press.clearModeLaunchButton(clearMode, 4, 6, true, 5, press.cvModePattern, 0, current), {
    { kind = "switches", index = press.buttonIndex(4, 6), value = 2 * 5 },
    { kind = "duplicate", value = press.clearOfButton(4, 6, current) },
    { kind = "setup", value = launchMode },
  })
end

function TestPress:testClearModeLeavesAnEmptyLaunchButtonEmpty()
  lu.assertEquals(press.clearModeLaunchButton(clearMode, 4, 6, false, 5, press.cvModePattern, 0, 0), { { kind = "setup", value = launchMode } })
end

function TestPress:testClearModeLaunchButtonDoesNothingElsewhere()
  lu.assertEquals(press.clearModeLaunchButton(launchMode, 4, 6, true, 5, press.cvModePattern, 0, 0), {})
  lu.assertEquals(press.clearModeLaunchButton(clipPicking, 4, 6, true, 5, press.cvModePattern, 0, 0), {})
  lu.assertEquals(press.clearModeLaunchButton(editing, 4, 6, true, 5, press.cvModePattern, 0, 0), {})
  -- and the ordinary rules do nothing in clear mode, not even a relaunch
  lu.assertNil(press.launchButton(clearMode, 4, 6, true, press.edited(false)))
  lu.assertNil(press.relaunchButton(clearMode, 4, true))
end

function TestPress:testSceneButtonInClearModeEmptiesItsSceneAndReturns()
  local holdsClip = { true, false, true, false, false, false, false, true }
  local current = press.duplicateOfScene(1, 2, 0)
  lu.assertEquals(press.sceneButton(clearMode, 5, holdsClip, sceneColours, current), {
    { kind = "switches", index = press.buttonIndex(1, 5), value = 2 * 5 },
    { kind = "switches", index = press.buttonIndex(3, 5), value = 2 * 5 },
    { kind = "switches", index = press.buttonIndex(8, 5), value = 2 * 5 },
    { kind = "duplicate", value = press.clearOfScene(5, current) },
    { kind = "setup", value = launchMode },
  })
  -- a scene without clips only returns to launch mode
  local none = { false, false, false, false, false, false, false, false }
  lu.assertEquals(press.sceneButton(clearMode, 5, none, sceneColours, 0), { { kind = "setup", value = launchMode } })
end

local sourcePicking = press.setupSourcePicking

function TestPress:testDuplicateModeStates()
  lu.assertEquals(sourcePicking, 323)
  lu.assertEquals(press.setupFirstClipDestinationPicking, 324)
  lu.assertEquals(press.setupFirstSceneDestinationPicking, 388)
  lu.assertEquals(press.setupQuantiseMode, 396)
  lu.assertEquals(press.setupQuantiseSetup, 397)
  lu.assertEquals(press.setupCount, 472)
  lu.assertFalse(press.isDuplicateMode(press.setupClearMode))
  lu.assertTrue(press.isDuplicateMode(sourcePicking))
  lu.assertTrue(press.isDuplicateMode(395))
  lu.assertFalse(press.isDuplicateMode(396))
  lu.assertFalse(press.isLandingEditing(sourcePicking))
  lu.assertNil(press.pickedButton(324))
  lu.assertEquals(press.sourceButton(324 + press.buttonIndex(4, 6)), press.buttonIndex(4, 6))
  lu.assertNil(press.sourceButton(sourcePicking))
  lu.assertNil(press.sourceButton(393))
  lu.assertEquals(press.sourceScene(393), 6)
  lu.assertNil(press.sourceScene(324))
end

function TestPress:testDuplicateButtonSwitchesBetweenLaunchModeAndDuplicateMode()
  lu.assertEquals(press.duplicateButton(launchMode), { kind = "setup", value = sourcePicking })
  -- from either step it returns to launch mode, copying nothing
  for _, step in ipairs({ sourcePicking, 324, 393 }) do
    lu.assertEquals(press.duplicateButton(step), { kind = "setup", value = launchMode })
  end
  -- in setup mode and clear mode it does nothing
  for _, step in ipairs({ clipPicking, editing, fillInEditing, landingEditing, press.setupClearMode }) do
    lu.assertNil(press.duplicateButton(step))
  end
  -- nor does the clear button in duplicate mode
  lu.assertNil(press.clearButton(sourcePicking))
  lu.assertNil(press.clearButton(324))
end

function TestPress:testSetupAndBackButtonsLeaveDuplicateMode()
  for _, step in ipairs({ sourcePicking, 324 + picked, 393 }) do
    lu.assertEquals(press.setupButton(step), { kind = "setup", value = launchMode })
    lu.assertEquals(press.backButton(step), { kind = "setup", value = launchMode })
    lu.assertNil(press.forwardButton(step, true))
    -- and the ordinary rules do nothing, not even a relaunch
    lu.assertNil(press.launchButton(step, 4, 6, true, press.edited(false)))
    lu.assertNil(press.relaunchButton(step, 4, true))
    lu.assertEquals(press.sceneButton(step, 6, { true, true, true, true, true, true, true, true }, sceneColours, 0), {})
  end
end

-- settings that differ from one another and from a new clip's, so that a
-- copy can be told from them; even seeds hold a clip, odd ones are empty
local function someSettings(seed)
  local settings = { present = seed % 2 == 0, colour = seed % 14, patterns = {}, unipolar = {}, bipolar = {}, transitions = {}, oneBarPattern = seed % 3 == 0, setUp = seed % 4 < 2 }
  for output = 1, press.outputCount do
    settings.patterns[output] = (seed + output) % 8
    settings.unipolar[output] = (seed + output + 1) % 25
    settings.bipolar[output] = (seed * 3 + output + 2) % 25
    settings.transitions[output] = (seed + output) % 5
  end
  return settings
end

local function someButton(seed)
  return { clip = someSettings(seed), fillIn = someSettings(seed + 5), landing = someSettings(seed + 10), intro = someSettings(seed + 15), outro = someSettings(seed + 20) }
end

-- the field of a button and of its settings that each kind of change sets
local copiedSettings = {}
for prefix, field in pairs({ [""] = "clip", fillin = "fillIn", landing = "landing", intro = "intro", outro = "outro" }) do
  copiedSettings[prefix .. "switches"] = { field, "switches" }
  copiedSettings[prefix .. "output"] = { field, "output" }
end

-- plays the changes to one launch button back into the shape of a button,
-- and counts them
local function replay(changes, index)
  local button = {}
  for _, field in ipairs({ "clip", "fillIn", "landing", "intro", "outro" }) do
    button[field] = { patterns = {}, unipolar = {}, bipolar = {}, transitions = {} }
  end
  local count = 0
  for _, change in ipairs(changes) do
    if change.kind ~= "setup" and change.index == index then
      count = count + 1
      local field, setting = unpack(copiedSettings[change.kind])
      local settings = button[field]
      if change.output then
        local pattern, unipolar, bipolar, transition = press.unpackOutputSettings(change.value)
        settings.patterns[change.output] = pattern
        settings.unipolar[change.output] = unipolar
        settings.bipolar[change.output] = bipolar
        settings.transitions[change.output] = transition
      else
        local present, colour, oneBarPattern, setUp = press.unpackSwitches(change.value)
        settings.present, settings.colour = present, colour
        if field ~= "clip" then
          settings.oneBarPattern = oneBarPattern
          settings.setUp = setUp
        end
      end
    end
  end
  return button, count
end

-- a clip has no one-bar pattern of its own, and is never set up, so the copy
-- leaves both out
local function withoutClipOneBarPattern(button)
  button.clip.oneBarPattern = nil
  button.clip.setUp = nil
  return button
end

function TestPress:testSourcePickingPicksALaunchButtonWithAClip()
  lu.assertEquals(press.duplicateModeLaunchButton(sourcePicking, 4, 6, true, someButton(1), press.cvModePattern, 0), { { kind = "setup", value = 324 + picked } })
  -- an empty launch button cannot be the source
  lu.assertEquals(press.duplicateModeLaunchButton(sourcePicking, 4, 6, false, someButton(1), press.cvModePattern, 0), {})
end

function TestPress:testClipDestinationPickingCopiesEverythingAndReturns()
  local source = someButton(2)
  -- the destination may be on another track, empty or not
  for _, held in ipairs({ false, true }) do
    local changes = press.duplicateModeLaunchButton(324 + picked, 6, 3, held, source, press.cvModePattern, 0)
    lu.assertEquals(#changes, 37)
    lu.assertEquals(changes[36], { kind = "duplicate", value = press.duplicateOfButton(6, 6, 3, 0) })
    lu.assertEquals(changes[37], { kind = "setup", value = launchMode })
    local copy, count = replay(changes, press.buttonIndex(6, 3))
    lu.assertEquals(count, 35)
    lu.assertEquals(copy, withoutClipOneBarPattern(someButton(2)))
  end
end

function TestPress:testClipDestinationPickingIgnoresTheSource()
  lu.assertEquals(press.duplicateModeLaunchButton(324 + picked, 4, 6, true, someButton(2), press.cvModePattern, 0), {})
end

function TestPress:testDuplicateModeLaunchButtonDoesNothingElsewhere()
  for _, step in ipairs({ launchMode, clipPicking, press.setupClearMode, 393 }) do
    lu.assertEquals(press.duplicateModeLaunchButton(step, 4, 3, true, someButton(2), press.cvModePattern, 0), {})
  end
end

function TestPress:testClipDestinationPickingStaysOnARecNRunTrack()
  local source = someButton(2)
  -- another track cannot be the destination
  lu.assertEquals(press.duplicateModeLaunchButton(324 + picked, 6, 3, true, source, press.cvModeRecNRun, 0), {})
  -- the same track can, and the duplicate item moves its count on
  local current = press.duplicateOfButton(2, 1, 2, 0)
  local changes = press.duplicateModeLaunchButton(324 + picked, 4, 3, false, source, press.cvModeRecNRun, current)
  lu.assertEquals(#changes, 37)
  lu.assertEquals(changes[36], { kind = "duplicate", value = press.duplicateOfButton(4, 6, 3, current) })
  local copy = replay(changes, press.buttonIndex(4, 3))
  lu.assertEquals(copy, withoutClipOneBarPattern(someButton(2)))
end

-- the same numbers as CLauncher::DuplicateOfButton and DuplicateOfScene
function TestPress:testDuplicateItem()
  -- 1 + 1231 times the count, plus 64 times the track or 8 for a scene, plus
  -- 8 times the source's row, plus the destination's, both from 0
  lu.assertEquals(press.duplicateOfButton(4, 6, 3, 0), 1 + 3 * 64 + 5 * 8 + 2)
  lu.assertEquals(press.duplicateOfScene(6, 1, 0), 1 + 8 * 64 + 5 * 8)
  -- a clear has the same row as source and destination
  lu.assertEquals(press.clearOfButton(4, 6, 0), 1 + 3 * 64 + 5 * 8 + 5)
  lu.assertEquals(press.clearOfScene(6, 0), 1 + 8 * 64 + 5 * 8 + 5)
  -- each duplicate moves the count on, going round after three
  local first = press.duplicateOfButton(4, 6, 3, 0)
  local second = press.duplicateOfButton(4, 6, 3, first)
  local third = press.duplicateOfButton(4, 6, 3, second)
  lu.assertEquals(second, first + 1231)
  lu.assertEquals(third, first + 2 * 1231)
  lu.assertEquals(press.duplicateOfButton(4, 6, 3, third), first)
  lu.assertEquals(press.duplicateOfScene(8, 7, second), 1 + 2 * 1231 + 8 * 64 + 7 * 8 + 6)
end

-- the same numbers as CLauncher::QuantiseOfButton and QuantiseOfScene: above
-- the 576 pairs, 8 times the track or 8 for a scene, plus the row, from 0
function TestPress:testQuantiseItem()
  lu.assertEquals(press.quantiseOfButton(4, 6, 0), 1 + 576 + 3 * 8 + 5)
  lu.assertEquals(press.quantiseOfScene(6, 0), 1 + 576 + 8 * 8 + 5)
  -- a quantise moves the count on like a duplicate, so the same again is a
  -- change
  local first = press.quantiseOfButton(4, 6, 0)
  lu.assertEquals(press.quantiseOfButton(4, 6, first), first + 1231)
  lu.assertEquals(press.quantiseOfScene(8, press.duplicateOfScene(1, 2, first)), 1 + 2 * 1231 + 576 + 8 * 8 + 7)
  lu.assertEquals(press.quantiseOfScene(8, press.quantiseOfScene(8, first)), 1 + 2 * 1231 + 647)
end

-- the same numbers as CLauncher::UndoOf: 648, above the quantises
function TestPress:testUndoItem()
  lu.assertEquals(press.undoOf(0), 1 + 648)
  lu.assertEquals(press.undoOf(press.undoOf(0)), 1 + 1231 + 648)
  lu.assertEquals(press.undoOf(press.undoOf(press.undoOf(0))), 1 + 2 * 1231 + 648)
end

-- the same numbers as CLauncher::RefusedRecordOf and RefusedQuantiseOf: 649
-- and 650, above the undo
function TestPress:testRefusedItems()
  lu.assertEquals(press.refusedRecordOf(0), 1 + 649)
  lu.assertEquals(press.refusedQuantiseOf(0), 1 + 650)
  lu.assertEquals(press.refusedRecordOf(press.refusedRecordOf(0)), 1 + 1231 + 649)
  lu.assertEquals(press.refusedQuantiseOf(press.refusedQuantiseOf(press.refusedQuantiseOf(0))), 1 + 2 * 1231 + 650)
end

-- the same numbers as CLauncher::BakeOf: 651, above the refused presses
function TestPress:testBakeItem()
  lu.assertEquals(press.bakeOf(0), 1 + 651)
  lu.assertEquals(press.bakeOf(press.bakeOf(0)), 1 + 1231 + 651)
  -- the largest value is the item's largest
  lu.assertEquals(press.bakeOf(press.bakeOf(press.bakeOf(0))), 1 + 2 * 1231 + 651)
end

-- the second tap of a double-tap leaves the quantise mode the first entered
-- and writes the bake; elsewhere it is a plain press
function TestPress:testQuantiseButtonDoubleTap()
  local launchMode, quantiseMode = press.setupLaunchMode, press.setupQuantiseMode
  lu.assertEquals(press.quantiseButtonDoubleTap(quantiseMode, true, 0), {
    { kind = "setup", value = launchMode },
    { kind = "duplicate", value = press.bakeOf(0) },
  })
  lu.assertEquals(press.quantiseButtonDoubleTap(launchMode, true, 5), { { kind = "setup", value = quantiseMode } })
  lu.assertEquals(press.quantiseButtonDoubleTap(launchMode, false, 5), { { kind = "duplicate", value = press.refusedQuantiseOf(5) } })
  lu.assertEquals(press.quantiseButtonDoubleTap(press.setupQuantiseSetup, true, 5), { { kind = "setup", value = press.setupClipPicking } })
  lu.assertEquals(press.quantiseButtonDoubleTap(press.setupClearMode, true, 5), {})
end

-- the second tap of a double-tap leaves the clear mode the first entered and
-- writes the undo; elsewhere it is a plain press
function TestPress:testClearButtonDoubleTap()
  local launchMode, clearMode = press.setupLaunchMode, press.setupClearMode
  lu.assertEquals(press.doubleTapMilliseconds, 400)
  lu.assertEquals(press.clearButtonDoubleTap(clearMode, 0), {
    { kind = "setup", value = launchMode },
    { kind = "duplicate", value = press.undoOf(0) },
  })
  lu.assertEquals(press.clearButtonDoubleTap(launchMode, 5), { { kind = "setup", value = clearMode } })
  lu.assertEquals(press.clearButtonDoubleTap(press.setupQuantiseMode, 5), {})
end

function TestPress:testQuantiseButtonSwitchesBetweenLaunchModeAndQuantiseMode()
  local quantiseMode = press.setupQuantiseMode
  lu.assertEquals(press.quantiseButton(0, true, 0), { kind = "setup", value = quantiseMode })
  lu.assertEquals(press.quantiseButton(quantiseMode, true, 0), { kind = "setup", value = 0 })
  -- without a track in Rec'n'Run mode it only writes a refused quantise, so
  -- that Launchnik shows an alert box, but quantise mode is always left
  lu.assertEquals(press.quantiseButton(0, false, 0), { kind = "duplicate", value = press.refusedQuantiseOf(0) })
  lu.assertEquals(press.quantiseButton(0, false, 7), { kind = "duplicate", value = press.refusedQuantiseOf(7) })
  lu.assertEquals(press.quantiseButton(quantiseMode, false, 0), { kind = "setup", value = 0 })
  for _, setup in ipairs({ 2, 258, press.setupClearMode, sourcePicking, 330, 393 }) do
    lu.assertNil(press.quantiseButton(setup, true, 0))
    lu.assertNil(press.quantiseButton(setup, false, 0))
  end
  lu.assertNil(press.clearButton(quantiseMode))
  lu.assertNil(press.duplicateButton(quantiseMode))
  lu.assertEquals(press.backButton(quantiseMode), { kind = "setup", value = 0 })
  lu.assertEquals(press.heldBackButton(quantiseMode), { kind = "setup", value = 0 })
end

-- from clip picking the quantise button opens quantise setup, and the quantise
-- button and the back button return to clip picking
function TestPress:testQuantiseButtonSwitchesBetweenClipPickingAndQuantiseSetup()
  local quantiseSetup = press.setupQuantiseSetup
  lu.assertEquals(press.quantiseButton(1, true, 0), { kind = "setup", value = quantiseSetup })
  -- without a track in Rec'n'Run mode it does nothing here, not even an alert
  lu.assertNil(press.quantiseButton(1, false, 0))
  lu.assertEquals(press.quantiseButton(quantiseSetup, false, 0), { kind = "setup", value = 1 })
  lu.assertEquals(press.backButton(quantiseSetup), { kind = "setup", value = 1 })
  lu.assertEquals(press.heldBackButton(quantiseSetup), { kind = "setup", value = 1 })
  lu.assertEquals(press.setupButton(quantiseSetup), { kind = "setup", value = 0 })
  lu.assertNil(press.clearButton(quantiseSetup))
  lu.assertNil(press.duplicateButton(quantiseSetup))
  lu.assertNil(press.forwardButton(quantiseSetup, true))
  lu.assertNil(press.pickedButton(quantiseSetup))
  lu.assertNil(press.launchButton(quantiseSetup, 8, 1, true, press.edited(true)))
  lu.assertTrue(press.hasLiveTrack({ false, true }))
  lu.assertFalse(press.hasLiveTrack({ false, false }))
end

-- the same rules as Launchnik's CPress::QuantiseSetupLaunchButton
function TestPress:testQuantiseSetupLaunchButtonsChangeTheQuantisation()
  local quantiseSetup = press.setupQuantiseSetup
  -- a new device has ON, 1/16, no triplets, shuffle off and 56%
  lu.assertEquals(press.defaultQuantisation, 76)
  lu.assertEquals(press.unpackQuantisation(press.defaultQuantisation), { setting = 1, grid = 1, triplets = false, shuffle = false, amount = 1 })
  local off = 75
  for packed = 0, 431 do
    lu.assertEquals(press.packQuantisation(press.unpackQuantisation(packed)), packed)
  end
  -- OFF/ON/AUTO steps through the setting, keeping the rest
  local on = press.quantiseSetupLaunchButton(quantiseSetup, 8, 1, off)
  lu.assertEquals(on, { kind = "quantisation", value = 76 })
  lu.assertEquals(press.quantiseSetupLaunchButton(quantiseSetup, 8, 1, 76).value, 77)
  lu.assertEquals(press.quantiseSetupLaunchButton(quantiseSetup, 8, 1, 77).value, 75)
  -- while OFF nothing else does anything
  lu.assertNil(press.quantiseSetupLaunchButton(quantiseSetup, 4, 1, off))
  lu.assertNil(press.quantiseSetupLaunchButton(quantiseSetup, 1, 1, off))
  lu.assertNil(press.quantiseSetupLaunchButton(quantiseSetup, 8, 2, off))
  -- a grid chooses itself; TRIPLETS and SHUFFLE switch
  local q = press.unpackQuantisation(press.quantiseSetupLaunchButton(quantiseSetup, 4, 1, 76).value)
  lu.assertEquals(q, { setting = 1, grid = 2, triplets = false, shuffle = false, amount = 1 })
  q = press.unpackQuantisation(press.quantiseSetupLaunchButton(quantiseSetup, 1, 1, press.packQuantisation(q)).value)
  lu.assertTrue(q.triplets)
  -- the amounts do nothing while shuffle is off
  lu.assertNil(press.quantiseSetupLaunchButton(quantiseSetup, 5, 2, press.packQuantisation(q)))
  q = press.unpackQuantisation(press.quantiseSetupLaunchButton(quantiseSetup, 8, 2, press.packQuantisation(q)).value)
  lu.assertTrue(q.shuffle)
  q = press.unpackQuantisation(press.quantiseSetupLaunchButton(quantiseSetup, 7, 2, press.packQuantisation(q)).value)
  lu.assertEquals(q.amount, 5)
  -- the first track of scene 2, the scenes below and the same grid again do
  -- nothing; outside quantise setup nothing does
  lu.assertNil(press.quantiseSetupLaunchButton(quantiseSetup, 1, 2, press.packQuantisation(q)))
  lu.assertNil(press.quantiseSetupLaunchButton(quantiseSetup, 4, 3, press.packQuantisation(q)))
  lu.assertNil(press.quantiseSetupLaunchButton(quantiseSetup, 4, 1, press.packQuantisation(q)))
  lu.assertNil(press.quantiseSetupLaunchButton(1, 8, 1, off))
end

function TestPress:testQuantiseModeQuantisesAndReturns()
  local quantiseMode = press.setupQuantiseMode
  -- a live track's clip with a Rec'n'Run pattern: its row in Rec'n'Run
  -- mode, its pattern in pattern mode
  lu.assertTrue(press.canQuantise(true, true, press.cvModeRecNRun, 6, press.noPattern))
  lu.assertTrue(press.canQuantise(true, true, press.cvModePattern, 6, 2))
  lu.assertFalse(press.canQuantise(false, true, press.cvModeRecNRun, 6, 0))
  lu.assertFalse(press.canQuantise(true, false, press.cvModeRecNRun, 6, 0))
  lu.assertFalse(press.canQuantise(true, true, press.cvModePattern, 6, press.noPattern))
  lu.assertFalse(press.canQuantise(true, true, press.cvModeUnipolar, 6, 2))
  lu.assertEquals(press.recNRunPattern(press.cvModeRecNRun, 6, 2), 6)
  lu.assertEquals(press.recNRunPattern(press.cvModePattern, 6, 2), 3)
  lu.assertEquals(press.recNRunPattern(press.cvModeBipolar, 6, 2), 0)
  local current = press.clearOfButton(1, 2, 0)
  local quantised = {
    { kind = "duplicate", value = press.quantiseOfButton(4, 6, current) },
    { kind = "setup", value = 0 },
  }
  lu.assertEquals(press.quantiseModeLaunchButton(quantiseMode, 4, 6, true, true, press.cvModeRecNRun, 0, current), quantised)
  lu.assertEquals(press.quantiseModeLaunchButton(quantiseMode, 4, 6, true, true, press.cvModePattern, 4, current), quantised)
  -- a clip of a live track without a Rec'n'Run pattern is refused, with an
  -- alert, and quantise mode stays
  local refused = { { kind = "duplicate", value = press.refusedQuantisePatternOf(current) } }
  lu.assertEquals(press.quantiseModeLaunchButton(quantiseMode, 4, 6, true, true, press.cvModeUnipolar, 0, current), refused)
  lu.assertEquals(press.quantiseModeLaunchButton(quantiseMode, 4, 6, true, true, press.cvModePattern, press.noPattern, current), refused)
  -- a track that is not live, or an empty launch button, does nothing
  lu.assertEquals(press.quantiseModeLaunchButton(quantiseMode, 4, 6, false, true, press.cvModeRecNRun, 0, current), {})
  lu.assertEquals(press.quantiseModeLaunchButton(quantiseMode, 4, 6, true, false, press.cvModeRecNRun, 0, current), {})
  lu.assertEquals(press.quantiseModeLaunchButton(0, 4, 6, true, true, press.cvModeRecNRun, 0, current), {})
  lu.assertEquals(press.quantiseModeSceneButton(quantiseMode, 5, true, true, current), {
    { kind = "duplicate", value = press.quantiseOfScene(5, current) },
    { kind = "setup", value = 0 },
  })
  lu.assertEquals(press.quantiseModeSceneButton(quantiseMode, 5, false, false, current), {})
  lu.assertEquals(press.quantiseModeSceneButton(quantiseMode, 5, false, true, current), refused)
  lu.assertEquals(press.quantiseModeSceneButton(press.setupClearMode, 5, true, true, current), {})
  -- the ordinary scene button does nothing in quantise mode
  lu.assertEquals(press.sceneButton(quantiseMode, 5, {}, {}, current), {})
end

function TestPress:testSourcePickingPicksASceneWithAClip()
  lu.assertEquals(press.duplicateModeSceneButton(sourcePicking, 6, true, {}, 0), { { kind = "setup", value = 393 } })
  -- a scene without clips cannot be the source
  lu.assertEquals(press.duplicateModeSceneButton(sourcePicking, 6, false, {}, 0), {})
end

function TestPress:testSceneDestinationPickingCopiesTheWholeSceneAndReturns()
  local sources = {}
  for track = 1, 8 do
    sources[track] = someButton(track)
  end
  -- odd tracks hold no clip here: the copy empties them in the destination
  lu.assertFalse(sources[1].clip.present)
  lu.assertTrue(sources[2].clip.present)
  -- with clips or without, any scene but the source is a destination
  local changes = press.duplicateModeSceneButton(393, 2, false, sources, 0)
  lu.assertEquals(#changes, 8 * 35 + 2)
  lu.assertEquals(changes[#changes - 1], { kind = "duplicate", value = press.duplicateOfScene(6, 2, 0) })
  lu.assertEquals(changes[#changes], { kind = "setup", value = launchMode })
  for track = 1, 8 do
    local copy, count = replay(changes, press.buttonIndex(track, 2))
    lu.assertEquals(count, 35)
    lu.assertEquals(copy, withoutClipOneBarPattern(someButton(track)))
  end
end

function TestPress:testDuplicateModeSceneButtonDoesNothingElsewhere()
  -- the source itself
  lu.assertEquals(press.duplicateModeSceneButton(393, 6, true, {}, 0), {})
  -- with a launch button as the source, scene buttons do nothing
  lu.assertEquals(press.duplicateModeSceneButton(324 + picked, 2, true, {}, 0), {})
  for _, step in ipairs({ launchMode, clipPicking, press.setupClearMode }) do
    lu.assertEquals(press.duplicateModeSceneButton(step, 2, true, {}, 0), {})
  end
end

-- the same cases as TestIntroAndOutroEditing of PressTest.cpp
function TestPress:testIntroAndOutroEditing()
  -- nothing changes outside its own step
  lu.assertEquals(press.introEditingLaunchButton(outroEditing, 8, 1, press.edited(false), someClipValues), {})
  lu.assertEquals(press.outroEditingLaunchButton(introEditing, 8, 1, press.edited(false), someClipValues), {})
  lu.assertEquals(press.landingEditingLaunchButton(introEditing, 8, 1, press.edited(false), someClipValues), {})
  lu.assertNil(press.launchButton(introEditing, 8, 1, false, press.edited(true)))
  lu.assertNil(press.launchButton(outroEditing, 8, 1, false, press.edited(true)))

  -- a new intro or outro is a copy of its clip's values, with every
  -- transition off and one-bar pattern on, in white
  for _, case in ipairs({ { "intro", introEditing, press.introEditingLaunchButton }, { "outro", outroEditing, press.outroEditingLaunchButton } }) do
    local prefix, setup, editLaunchButton = case[1], case[2], case[3]
    local expected = {
      { kind = prefix .. "switches", index = picked, value = 1 + 28 + 56 },
    }
    for output = 1, 6 do
      table.insert(expected, { kind = prefix .. "output", index = picked, output = output, value = press.packOutputSettings(output - 1, someClipValues.unipolar[output], someClipValues.bipolar[output], 0) })
    end
    lu.assertEquals(editLaunchButton(setup, 8, 1, mixedModes(false), someClipValues), expected)
    lu.assertEquals(editLaunchButton(setup, 8, 1, mixedModes(true), someClipValues), { { kind = prefix .. "switches", index = picked, value = 56 } })
    lu.assertEquals(editLaunchButton(setup, 3, 2, mixedModes(true), someClipValues), { { kind = prefix .. "switches", index = picked, value = 1 + 2 * 9 } })
    lu.assertEquals(editLaunchButton(setup, 5, 4, mixedModes(true), someClipValues), { settingChange(prefix, "unipolar", 2, 4 * step) })
    lu.assertEquals(editLaunchButton(setup, 8, 6, mixedModes(true), someClipValues), { settingChange(prefix, "transition", 4, 0) })
    lu.assertEquals(editLaunchButton(setup, 8, 2, mixedModes(true), someClipValues), { { kind = prefix .. "switches", index = picked, value = 1 + 28 } })
    lu.assertEquals(editLaunchButton(setup, 3, 2, mixedModes(false), someClipValues), {})
  end
end

-- the same cases as TestOutputSettingsPackIntoOneNumber of LauncherTest.cpp:
-- the four settings of a CV output are one number, every combination its own
function TestPress:testOutputSettingsPackIntoOneNumber()
  local seen = {}
  for pattern = press.noPattern, 7 do
    for unipolar = 0, 24 do
      for bipolar = 0, 24 do
        for transition = 0, 4 do
          local packed = press.packOutputSettings(pattern, unipolar, bipolar, transition)
          lu.assertTrue(packed >= 0 and packed < 62720 and not seen[packed])
          seen[packed] = true
          lu.assertEquals({ press.unpackOutputSettings(packed) }, { pattern, unipolar, bipolar, transition })
        end
      end
    end
  end
  -- what a new clip has in row 1
  lu.assertEquals(press.packOutputSettings(0, 0, 12, 0), 168)
  -- a number from before there were quarter steps reads as it did
  lu.assertEquals({ press.unpackOutputSettings(5 + 8 * 2 + 56 * 6 + 392 * 4) }, { 5, 2 * step, 6 * step, 4 })
  -- the quarter steps lie above that
  lu.assertEquals(press.packOutputSettings(5, 2 * step + 3, 1 * step + 2, 4), 5 + 8 * 2 + 56 * 1 + 392 * 4 + 1960 * 3 + 7840 * 2)
  -- the top step cannot be raised
  lu.assertEquals(({ press.unpackOutputSettings(8 * 6 + 1960 * 3) })[2], 24)
  lu.assertEquals(({ press.unpackOutputSettings(56 * 6 + 7840 * 3) })[3], 24)
  -- no pattern lies above that, and leaves the rest as it was
  lu.assertEquals({ press.unpackOutputSettings(31360 + 5 + 8 * 2 + 56 * 6 + 392 * 4 + 1960 * 3) }, { press.noPattern, 2 * step + 3, 6 * step, 4 })
  lu.assertEquals(press.packOutputSettings(press.noPattern, 0, 12, 0), 31360 + 168)
end

-- the same cases as TestEditingKeepsTheOtherSettingsOfTheOutput of
-- PressTest.cpp: a press changes one setting and hands on the other three
function TestPress:testEditingKeepsTheOtherSettingsOfTheOutput()
  local values = { patterns = { 0, 5, 0, 0, 0, 0 }, unipolar = { 0, 2 * step, 0, 0, 0, 0 }, bipolar = { 12, 6 * step, 12, 12, 12, 12 } }
  local settings = press.edited(true, { 2, 1, 0, 1, 1, 1 }, { 0, 2, 0, 0, 0, 0 }, false, values)
  -- output B is unipolar: column 4 sets the unipolar value 3
  lu.assertEquals(press.launchButton(editing, 4, 4, false, settings), { kind = "output", index = picked, output = 2, value = press.packOutputSettings(5, 3 * step, 6 * step, 2) })
  -- the transition button moves the transition on and keeps the values
  lu.assertEquals(press.launchButton(editing, 8, 4, false, settings), { kind = "output", index = picked, output = 2, value = press.packOutputSettings(5, 2 * step, 6 * step, 3) })
end

-- the same cases as TestSwitchesPackIntoOneNumber of LauncherTest.cpp
function TestPress:testSwitchesPackIntoOneNumber()
  local seen = {}
  for _, present in ipairs({ false, true }) do
    for colour = 0, 13 do
      for _, oneBarPattern in ipairs({ false, true }) do
        for _, setUp in ipairs({ false, true }) do
          local packed = press.packSwitches(present, colour, oneBarPattern, setUp)
          lu.assertTrue(packed >= 0 and packed < 112 and not seen[packed])
          seen[packed] = true
          lu.assertEquals({ press.unpackSwitches(packed) }, { present, colour, oneBarPattern, setUp })
        end
      end
    end
  end
  -- what Launchnik 1.0.0d21 saved, without the flag, reads as never set up
  lu.assertEquals({ press.unpackSwitches(55) }, { true, 13, true, false })
end

-- the same cases as TestSwitchesKeepEachOther of PressTest.cpp: a press
-- changes one switch and hands on the others
function TestPress:testSwitchesKeepEachOther()
  local clip = press.edited(true, nil, nil, false, { colour = 9, patterns = {}, unipolar = {}, bipolar = {} })
  lu.assertEquals(press.launchButton(editing, 8, 1, false, clip), { kind = "switches", index = picked, value = press.packSwitches(false, 9, false) })
  local landing = press.edited(true, nil, nil, true, { colour = 9, patterns = {}, unipolar = {}, bipolar = {} })
  lu.assertEquals(press.landingEditingLaunchButton(landingEditing, 3, 1, landing, someClipValues), { { kind = "landingswitches", index = picked, value = press.packSwitches(true, 2, true) } })
  lu.assertEquals(press.landingEditingLaunchButton(landingEditing, 8, 2, landing, someClipValues), { { kind = "landingswitches", index = picked, value = press.packSwitches(true, 9, false) } })
  lu.assertEquals(press.landingEditingLaunchButton(landingEditing, 8, 1, landing, someClipValues), { { kind = "landingswitches", index = picked, value = press.packSwitches(false, 9, true, true) } })
  lu.assertEquals(press.clearModeLaunchButton(clearMode, 4, 6, true, 11, press.cvModePattern, 0, 0)[1], { kind = "switches", index = picked, value = press.packSwitches(false, 11, false) })
end

-- the same cases as TestSwitchingAnOverlayOnAgainKeepsItsSettings of
-- PressTest.cpp: a fill-in, landing, intro or outro switched off and on again
-- keeps its settings; only the first time is it a copy of its clip
function TestPress:testSwitchingAnOverlayOnAgainKeepsItsSettings()
  local values = { colour = 9, setUp = true, patterns = {}, unipolar = {}, bipolar = {} }
  local fillIn = press.edited(true, nil, nil, true, values)
  lu.assertEquals(press.fillInEditingLaunchButton(fillInEditing, 8, 1, fillIn, someClipValues), { { kind = "fillinswitches", index = picked, value = press.packSwitches(false, 9, true, true) } })
  fillIn = press.edited(false, nil, nil, true, values)
  lu.assertEquals(press.fillInEditingLaunchButton(fillInEditing, 8, 1, fillIn, someClipValues), { { kind = "fillinswitches", index = picked, value = press.packSwitches(true, 9, true, true) } })
  values.setUp = false
  -- even one with one-bar pattern off starts with it on
  local first = press.fillInEditingLaunchButton(fillInEditing, 8, 1, press.edited(false, nil, nil, false, values), someClipValues)
  lu.assertEquals(#first, 7)
  lu.assertEquals(first[1], { kind = "fillinswitches", index = picked, value = press.packSwitches(true, 0, true, true) })
end

function TestPress:testRecordButton()
  local off, on = { kind = "recordmode", value = 0 }, { kind = "recordmode", value = 1 }
  lu.assertEquals(press.recordButton(false, press.recordOff, true, 0), { on })
  lu.assertEquals(press.recordButton(true, press.recordOn, true, 0), { off })
  -- while a track is recording, whether or not record mode is still on
  lu.assertEquals(press.recordButton(true, press.recordRecording, true, 0), { off })
  lu.assertEquals(press.recordButton(false, press.recordRecording, true, 0), { on })
  -- without a live track it switches on all the same, and Launchnik shows an
  -- alert box; switching off shows none
  lu.assertEquals(press.recordButton(false, press.recordOff, false, 5), { on, { kind = "duplicate", value = press.refusedRecordOf(5) } })
  lu.assertEquals(press.recordButton(true, press.recordOn, false, 5), { off })
  -- while the length is under one bar it does nothing
  lu.assertEquals(press.recordButton(false, press.recordInactive, true, 0), {})
  lu.assertEquals(press.recordButton(true, press.recordInactive, true, 0), {})
end

-- every pick moves the count on, from 0 to 2 and round again, so that it is a
-- change whatever was picked before
function TestPress:testRecordPick()
  lu.assertEquals(press.recordPick(6, 0), 6)
  lu.assertEquals(press.recordPick(6, 6), 14)
  lu.assertEquals(press.recordPick(6, 14), 22)
  lu.assertEquals(press.recordPick(6, 22), 6)
  lu.assertEquals(press.recordPick(1, 8), 9)
  lu.assertEquals(press.recordPick(8, 16), 24)
  lu.assertEquals(press.recordPick(8, 24), 8)
end

function TestPress:testRecordLaunchButton()
  local index = press.buttonIndex(3, 6)
  -- output A in Rec'n'Run mode, B in pattern mode, C bipolar, the others as
  -- on a new device; settings that are not the pattern's are kept
  local cvModes = { press.cvModeRecNRun, press.cvModePattern, press.cvModeBipolar }
  local transitions = { 0, 3, 2 }
  local values = { colour = 9, patterns = { 0, 0, 0, 0, 0, 0 }, unipolar = { 1, 4, 0, 0, 0, 0 }, bipolar = { 12, 5, 8, 12, 12, 12 } }
  local held = press.edited(true, cvModes, transitions, false, values)
  local empty = press.edited(false, cvModes, transitions, false, values)
  -- a launch button that holds a clip is launched and armed, its settings
  -- left as they are, and the setup state too
  lu.assertEquals(press.recordLaunchButton(launchMode, true, 3, 6, held, 0), {
    { kind = "selection", track = 3, value = 6 },
    { kind = "relaunch", track = 3, value = 1 },
    { kind = "record", track = 3, value = 6 },
  })
  -- picking again is a change
  lu.assertEquals(press.recordLaunchButton(launchMode, true, 3, 6, held, 6)[3], { kind = "record", track = 3, value = 14 })
  -- an empty one is turned on first, keeping its colour, with the pattern of
  -- its row, 6, on output B, the one in pattern mode
  lu.assertEquals(press.recordLaunchButton(launchMode, true, 3, 6, empty, 0), {
    { kind = "switches", index = index, value = press.packSwitches(true, 9, false, false) },
    { kind = "output", index = index, output = 2, value = press.packOutputSettings(5, 4, 5, 3) },
    { kind = "selection", track = 3, value = 6 },
    { kind = "relaunch", track = 3, value = 1 },
    { kind = "record", track = 3, value = 6 },
  })
  -- in row 1, pattern 1
  lu.assertEquals(press.recordLaunchButton(launchMode, true, 3, 1, empty, 0)[2].value, press.packOutputSettings(0, 4, 5, 3))
  -- not on a track that does not record, nor outside launch mode
  lu.assertEquals(press.recordLaunchButton(launchMode, false, 3, 6, held, 0), {})
  lu.assertEquals(press.recordLaunchButton(press.setupClearMode, true, 3, 6, held, 0), {})
  lu.assertEquals(press.recordLaunchButton(clipPicking, true, 3, 6, held, 0), {})
end
