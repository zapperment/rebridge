local test = require "test.lib._"
local lu = test.luaUnit
local launchnik = require "src.lpcommon.lib.launchnik._"
local device = require "src.lpm.device"
local makeHarness = require "test.lpcommon.surfaceHarness"

-- What the pads and buttons of the Launchpad Mini show (see
-- src/lpm/remote/deliverMidi/lights.lua): the tests play the host and read
-- from the MIDI the surface gets what each of its LEDs shows.
TestLightsLPM = {}

local state = launchnik.state
local press = launchnik.press
local surface = makeHarness(device)
local addressOf = device.midi.addressOf

-- Launchnik's colours
local white, red, orange, yellow, lime, green, turquoise, cyan, lightBlue, blue, purple, fuchsia, pink = 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 11, 12, 13
local dim, vibrant, flashing = 0, 1, 2

-- a light as Launchnik counts them
local function light(colour, brightness)
  return 1 + 3 * colour + brightness
end

local armed, recording = 43, 86

local names = {
  ["0C"] = "dark",
  ["0D"] = "red dim", ["0F"] = "red vibrant", ["0B"] = "red flashing",
  ["1D"] = "amber dim", ["3F"] = "amber vibrant", ["3B"] = "amber flashing",
  ["1C"] = "green dim", ["3C"] = "green vibrant", ["38"] = "green flashing",
}

-- what the LEDs show, by the status and number of their messages
local leds = {}

local function show()
  for _, event in ipairs(surface.deliver()) do
    local name = names[string.sub(event, 7, 8)]
    lu.assertNotNil(name, event)
    leds[string.sub(event, 1, 5)] = name
  end
end

-- the host reports the values given
local function report(values)
  surface.report(values)
  show()
end

local function shift(held)
  surface.holdShift(held)
  show()
end

-- what the LED at the place given shows
local function at(place)
  local status, number = addressOf(place)
  return leds[string.format("%02X %02X", status, number)] or "dark"
end

-- what the pad of a launch button shows, and what a scene button shows
local function pad(track, row)
  return at((9 - row) * 10 + track)
end
local function scene(row)
  return at((9 - row) * 10 + 9)
end
local function scenes()
  local shown = {}
  for row = 1, 8 do
    shown[row] = scene(row)
  end
  return shown
end

-- the same for the pads of a row
local function row(number)
  local shown = {}
  for track = 1, 8 do
    shown[track] = pad(track, number)
  end
  return shown
end

local play, fillIn, back, forward, session, user1, user2, mixer = 91, 92, 93, 94, 95, 96, 97, 98

local function clip(present)
  return press.packSwitches(present, 0, false, false)
end

local function eachScene(prefix)
  local values = {}
  for number = 1, 8 do
    values["scene" .. number .. "light"] = prefix
  end
  return values
end

function TestLightsLPM:setUp()
  surface.reset()
  leds = {}
end

function TestLightsLPM:tearDown()
  surface.reset()
end

function TestLightsLPM:testThePlayButtonIsGreen()
  report { setup = 0, recordstate = press.recordOff }
  lu.assertEquals(at(play), "green dim")
  report { playButton = 1 }
  lu.assertEquals(at(play), "green vibrant")
  report { playButton = 0 }
  lu.assertEquals(at(play), "green dim")
end

function TestLightsLPM:testThePlayButtonIsRedInRecordMode()
  report { setup = 0, recordmode = 1, recordstate = press.recordOn }
  lu.assertEquals(at(play), "red dim")
  report { playButton = 1 }
  lu.assertEquals(at(play), "red vibrant")
  report { recordstate = press.recordRecording }
  lu.assertEquals(at(play), "red flashing")
  report { recordstate = press.recordOn, playButton = 0 }
  lu.assertEquals(at(play), "red dim")
  -- a clip queued for recording
  report { track1clip1light = armed + light(red, flashing) }
  lu.assertEquals(at(play), "red vibrant")
  -- the length is under a bar, so that nothing can be recorded
  report { recordstate = press.recordInactive }
  lu.assertEquals(at(play), "green dim")
end

function TestLightsLPM:testARecordedClipIsRed()
  report { setup = 0, track2clip3light = armed + light(blue, flashing), track2clip4light = light(blue, vibrant) }
  lu.assertEquals(pad(2, 3), "red flashing")
  lu.assertEquals(pad(2, 4), "amber vibrant")
  report { track2clip3light = recording + light(blue, vibrant), track2clip4light = light(blue, dim) }
  lu.assertEquals(pad(2, 3), "red vibrant")
  -- a fill-in changes nothing while it is recorded
  report { track2clip3light = recording + light(white, flashing) }
  lu.assertEquals(pad(2, 3), "red vibrant")
  report { track2clip3light = light(blue, vibrant) }
  lu.assertEquals(pad(2, 3), "amber vibrant")
end

-- whatever the colour of the clip
function TestLightsLPM:testLaunchButtonsAreAmber()
  for colour = 0, 13 do
    report {
      setup = 0,
      track1clip1light = 0,
      track1clip2light = light(colour, dim),
      track1clip3light = light(colour, vibrant),
      track1clip4light = light(colour, flashing),
    }
    lu.assertEquals({ pad(1, 1), pad(1, 2), pad(1, 3), pad(1, 4) },
      { "dark", "amber dim", "amber vibrant", "amber flashing" })
  end
end

function TestLightsLPM:testTheFillInButton()
  report { setup = 0, fillinlight = light(white, dim) }
  lu.assertEquals(at(fillIn), "amber dim")
  report { fillinlight = light(orange, vibrant) }
  lu.assertEquals(at(fillIn), "amber vibrant")
end

-- dim in launch mode only
function TestLightsLPM:testTheSetupButton()
  report { setup = press.setupLaunchMode }
  lu.assertEquals(at(session), "amber dim")
  for setup = 1, 471 do
    report { setup = setup }
    lu.assertEquals(at(session), "amber vibrant", setup)
  end
end

function TestLightsLPM:testTheBackAndForwardButtonsAreLitWhileTheyLeadSomewhere()
  report { setup = press.setupLaunchMode }
  lu.assertEquals({ at(back), at(forward) }, { "dark", "dark" })
  report { setup = press.setupClipPicking }
  lu.assertEquals({ at(back), at(forward) }, { "amber dim", "dark" })
  report { setup = 2, forwardlight = light(orange, vibrant) }
  lu.assertEquals({ at(back), at(forward) }, { "amber dim", "amber dim" })
end

function TestLightsLPM:testUserButtonsAndMixerAreDark()
  for _, setup in ipairs { 0, 1, 2, press.setupClearMode, press.setupQuantiseMode } do
    report { setup = setup }
    for _, held in ipairs { true, false } do
      shift(held)
      lu.assertEquals({ at(user1), at(user2), at(mixer) }, { "dark", "dark", "dark" })
    end
  end
end

function TestLightsLPM:testClipPicking()
  local values = eachScene(light(white, flashing))
  values.setup = press.setupClipPicking
  values.scene3light = light(green, flashing)
  -- a white clip looks like an empty launch button on Launchnik's panel
  values.track1clip1switches = clip(true)
  values.track1clip1light = light(white, flashing)
  values.track1clip2light = light(white, flashing)
  report(values)
  lu.assertEquals({ pad(1, 1), pad(1, 2) }, { "amber flashing", "green flashing" })
  lu.assertEquals(scenes(), { "amber dim", "amber dim", "amber vibrant", "amber dim", "amber dim", "amber dim", "amber dim", "amber dim" })
end

-- the steps from clip editing to outro editing look the same, but for the
-- one-bar pattern switch, which clip editing does not have
function TestLightsLPM:testEditing()
  for _, setup in ipairs { 2, 66, 130, 194, 258 } do
    surface.reset()
    leds = {}
    local values = { setup = setup }
    -- the colours, of which orange is chosen
    for colour = 0, 13 do
      values["track" .. colour % 7 + 1 .. "clip" .. math.floor(colour / 7) + 1 .. "light"] = light(colour, colour == orange and vibrant or dim)
    end
    values.track8clip1light = light(green, vibrant)
    values.track8clip2light = light(red, dim)
    -- output A in pattern mode, B in Rec'n'Run mode's colour, C unipolar and D
    -- bipolar
    for track = 1, 8 do
      values["track" .. track .. "clip3light"] = light(orange, track == 2 and vibrant or dim)
      values["track" .. track .. "clip4light"] = light(yellow, track == 1 and vibrant or dim)
    end
    values.track1clip5light = light(cyan, dim)
    values.track2clip5light = light(cyan, vibrant)
    values.track8clip5light = light(red, dim)
    values.track3clip6light = light(fuchsia, vibrant)
    values.track4clip6light = light(fuchsia, dim)
    report(values)
    local off, on = "amber dim", "amber vibrant"
    lu.assertEquals(row(1), { off, off, on, off, off, off, off, "green vibrant" })
    lu.assertEquals(row(2), { off, off, off, off, off, off, off, "red dim" })
    off, on = "green dim", "green vibrant"
    lu.assertEquals(row(3), { off, on, off, off, off, off, off, off })
    lu.assertEquals(row(4), { on, off, off, off, off, off, off, off })
    lu.assertEquals(row(5), { "amber dim", "amber vibrant", "dark", "dark", "dark", "dark", "dark", "red dim" })
    lu.assertEquals(row(6), { "dark", "dark", "amber vibrant", "amber dim", "dark", "dark", "dark", "dark" })
    -- any transition
    for _, colour in ipairs { lime, lightBlue, purple, pink } do
      report { track8clip5light = light(colour, vibrant) }
      lu.assertEquals(pad(8, 5), "green vibrant")
    end
    -- the switches the other way round
    report { track8clip1light = light(red, dim), track8clip2light = light(green, vibrant) }
    lu.assertEquals({ pad(8, 1), pad(8, 2) }, { "red dim", "green vibrant" })
  end
end

-- also while the tracks play on in the steps of setup mode
function TestLightsLPM:testTheIntervalMeter()
  for _, setup in ipairs { 0, 2, 66 } do
    report {
      setup = setup,
      scene1light = light(red, dim), scene2light = light(yellow, dim), scene3light = light(yellow, dim),
      scene4light = light(green, dim), scene5light = light(green, dim), scene6light = light(green, dim),
      scene7light = light(green, dim), scene8light = light(green, dim),
    }
    local on = "green vibrant"
    lu.assertEquals(scenes(), { "red vibrant", "amber vibrant", "amber vibrant", on, on, on, on, on })
  end
  report { scene1light = 0, scene2light = 0 }
  lu.assertEquals({ scene(1), scene(2), scene(3) }, { "dark", "dark", "amber vibrant" })
end

function TestLightsLPM:testShiftShowsWhatTheSceneButtonsDo()
  local values = eachScene(light(green, dim))
  values.setup = 0
  values.track1live = 1
  report(values)
  shift(true)
  local on = "amber dim"
  lu.assertEquals(scenes(), { "dark", on, on, on, on, on, on, "dark" })
  -- without a live track there is nothing to quantise
  report { track1live = 0 }
  lu.assertEquals(scene(4), "dark")
  -- in clip editing, clear, duplicate and quantise do nothing
  report { setup = 2, track1live = 1 }
  lu.assertEquals(scenes(), { "dark", "dark", "dark", "dark", on, on, on, "dark" })
  -- in clip picking, quantise leads to quantise setup
  report { setup = press.setupClipPicking }
  lu.assertEquals({ scene(2), scene(3), scene(4) }, { "dark", "dark", on })
  report { setup = press.setupQuantiseSetup }
  lu.assertEquals(scene(4), "amber vibrant")
  report { setup = 0 }
  shift(false)
  lu.assertEquals(scene(1), "green vibrant")
end

function TestLightsLPM:testUpWithShiftIsTheRecordButton()
  report { setup = 0, playButton = 0, recordstate = press.recordOff }
  shift(true)
  lu.assertEquals(at(play), "amber dim")
  -- steady red, also while the transport is stopped
  report { recordmode = 1, recordstate = press.recordOn }
  lu.assertEquals(at(play), "red vibrant")
  shift(false)
  lu.assertEquals(at(play), "red dim")
  shift(true)
  report { recordstate = press.recordRecording }
  lu.assertEquals(at(play), "red flashing")
  report { recordstate = press.recordInactive }
  lu.assertEquals(at(play), "dark")
end

-- the scenes show with Shift held, too: scene 2 on the clear button, scene 3
-- on the duplicate button and scene 4 on the quantise button
function TestLightsLPM:testClearMode()
  for _, setup in ipairs { press.setupClearMode, press.setupClearModeWithPatterns } do
    for _, held in ipairs { true, false } do
      shift(held)
      report {
        setup = setup,
        track1clip2light = light(blue, flashing), track1clip3light = 0,
        scene1light = light(red, flashing), scene2light = light(red, flashing), scene3light = 0,
        scene8light = light(red, flashing),
      }
      lu.assertEquals({ pad(1, 2), pad(1, 3) }, { "red flashing", "dark" })
      lu.assertEquals({ scene(1), scene(2), scene(3), scene(8) }, { "red flashing", "red flashing", "dark", "red flashing" })
      report { scene2light = 0 }
      lu.assertEquals(scene(2), "dark")
    end
  end
end

function TestLightsLPM:testSourcePicking()
  for _, held in ipairs { true, false } do
    shift(held)
    report {
      setup = press.setupSourcePicking,
      track1clip3switches = clip(true),
      track1clip3light = light(red, flashing), track1clip4light = 0,
      scene3light = light(fuchsia, flashing), scene4light = 0,
    }
    lu.assertEquals({ pad(1, 3), pad(1, 4), scene(3), scene(4) }, { "green flashing", "dark", "green flashing", "dark" })
  end
end

-- the source stands still; the clips are green, empty launch buttons amber
function TestLightsLPM:testDestinationPickingOfAClip()
  report {
    setup = press.setupFirstClipDestinationPicking + press.buttonIndex(1, 3),
    track1clip3switches = clip(true), track2clip3switches = clip(true),
    track1clip3light = light(white, vibrant), track2clip3light = light(white, flashing),
    track3clip3light = light(white, flashing), track4clip3light = 0,
  }
  lu.assertEquals({ pad(1, 3), pad(2, 3), pad(3, 3), pad(4, 3) },
    { "green vibrant", "green flashing", "amber flashing", "dark" })
end

function TestLightsLPM:testDestinationPickingOfAScene()
  local values = eachScene(light(fuchsia, flashing))
  values.setup = press.setupFirstSceneDestinationPicking + 1
  values.scene2light = light(fuchsia, vibrant)
  values.track1clip2switches = clip(true)
  values.track5clip4switches = clip(true)
  report(values)
  local empty = "amber flashing"
  lu.assertEquals(scenes(), { empty, "green vibrant", empty, "green flashing", empty, empty, empty, empty })
end

function TestLightsLPM:testQuantiseMode()
  for _, held in ipairs { true, false } do
    shift(held)
    report {
      setup = press.setupQuantiseMode,
      track1clip4light = light(blue, flashing), track1clip5light = 0,
      scene4light = light(turquoise, flashing), scene5light = 0,
    }
    lu.assertEquals({ pad(1, 4), pad(1, 5), scene(4), scene(5) }, { "amber flashing", "dark", "amber flashing", "dark" })
  end
end

function TestLightsLPM:testQuantiseSetup()
  report {
    setup = press.setupQuantiseSetup,
    track1clip1light = light(red, dim), track2clip1light = light(cyan, dim), track3clip1light = light(cyan, vibrant),
    track8clip1light = light(green, vibrant),
    track2clip2light = light(pink, dim), track3clip2light = light(pink, vibrant), track8clip2light = light(green, vibrant),
  }
  lu.assertEquals({ pad(1, 1), pad(2, 1), pad(3, 1), pad(8, 1) }, { "red dim", "amber dim", "amber vibrant", "green vibrant" })
  lu.assertEquals({ pad(2, 2), pad(3, 2), pad(8, 2) }, { "amber dim", "amber vibrant", "green vibrant" })
  -- AUTO, and OFF
  report { track8clip1light = light(orange, vibrant) }
  lu.assertEquals(pad(8, 1), "amber vibrant")
  report { track8clip1light = light(red, dim) }
  lu.assertEquals(pad(8, 1), "red dim")
end

-- with Shift held, the bottom row shows its clips in clear mode, duplicate mode
-- and quantise mode, and the function buttons again after that
function TestLightsLPM:testTheBottomRowShowsItsClipsWithShift()
  shift(true)
  for setup, expected in pairs {
    [press.setupClearMode] = "red flashing",
    [press.setupSourcePicking] = "green flashing",
    [press.setupQuantiseMode] = "amber flashing",
  } do
    report {
      setup = setup, ["function"] = press.functionStop,
      track1clip8switches = clip(true), track1clip8light = light(blue, flashing),
      track1functionlight = 1, track2functionlight = 2,
    }
    lu.assertEquals({ pad(1, 8), pad(2, 8) }, { expected, "dark" })
    report { setup = 0 }
    lu.assertEquals({ pad(1, 8), pad(2, 8) }, { "red dim", "red vibrant" })
  end
end

-- the function select buttons for stop, mute and solo, then the function
-- buttons of four tracks, the bottom row
local function functions()
  return { scene(5), scene(6), scene(7), pad(1, 8), pad(2, 8), pad(3, 8), pad(4, 8) }
end

function TestLightsLPM:testTheFunctions()
  local on = "amber dim"
  report {
    setup = 0, track1clip8light = light(blue, vibrant),
    track1functionlight = 0, track2functionlight = 1, track3functionlight = 2, track4functionlight = 3,
    ["function"] = press.functionStop,
  }
  shift(true)
  lu.assertEquals(functions(), { "red vibrant", on, on, "dark", "red dim", "red vibrant", "red flashing" })
  report { ["function"] = press.functionMute, track4functionlight = 0 }
  lu.assertEquals(functions(), { on, "green vibrant", on, "dark", "green dim", "green vibrant", "dark" })
  report { ["function"] = press.functionSolo }
  lu.assertEquals(functions(), { on, on, "amber vibrant", "dark", "amber dim", "amber vibrant", "dark" })
  -- in live, 3 is a track that is recording, 4 a live one in record mode
  report { ["function"] = press.functionLive, track1functionlight = 3, track4functionlight = 4 }
  lu.assertEquals(functions(), { on, on, on, "red flashing", "green dim", "green vibrant", "red vibrant" })
  -- the launch buttons are back once Shift is let go
  shift(false)
  lu.assertEquals(pad(1, 8), "amber vibrant")
  lu.assertEquals(pad(2, 8), "dark")
end

-- what every function button shows for any light the host may report before
-- the function that goes with it
function TestLightsLPM:testAnyFunctionLightIsShown()
  shift(true)
  for func = 0, 3 do
    for functionLight = 0, 4 do
      report { setup = 0, ["function"] = func, track1functionlight = functionLight }
      lu.assertNotNil(pad(1, 8))
    end
  end
end

function TestLightsLPM:testOnlyChangesAreDelivered()
  report { setup = 0, track1clip1light = light(red, dim) }
  lu.assertEquals(surface.deliver(), {})
  -- another colour looks the same here
  surface.report { track1clip1light = light(blue, dim) }
  lu.assertEquals(surface.deliver(), {})
  surface.report { track1clip1light = light(blue, vibrant) }
  lu.assertEquals(surface.deliver(), { "90 00 3F" })
end

-- while no Launchnik is mapped, only the play button is lit
function TestLightsLPM:testEverythingGoesDarkWithoutLaunchnik()
  local values = eachScene(light(green, dim))
  values.setup = 0
  values.track1clip1light = light(red, vibrant)
  values.fillinlight = light(white, dim)
  report(values)
  state.mapped = false
  show()
  for place = 11, 98 do
    if place ~= play and addressOf(place) then
      lu.assertEquals(at(place), "dark", place)
    end
  end
  lu.assertEquals(at(play), "green dim")
end
