local test = require "test.lib._"
local lu = test.luaUnit
local colours = require "src.lpm.config.colours"
local items = require "src.lpcommon.config.items"
local launchnik = require "src.lpcommon.lib.launchnik._"
local makeProcessSurface = require "src.lpcommon.remote.processMidi.surface"
local device = require "src.lpm.device"
local makeHarness = require "test.lpcommon.surfaceHarness"
local receiveMidi = require "test.lpcommon.receiveMidi"

-- The Launchpad Mini through the whole codec: what it sends and gets is
-- in its own numbers and colours.
TestDeviceLPM = {}

local c = device.controls
local state = launchnik.state
local press = launchnik.press
local makeColourEvent = device.midi.makeColourEvent
local surface = makeHarness(device)
local processSurface = makeProcessSurface(device)
local noteOn = 144
local controlChange = 176

function TestDeviceLPM:setUp()
  surface.reset()
end

function TestDeviceLPM:tearDown()
  surface.reset()
end

-- the codec resets the surface, which turns every LED off and puts it in
-- the X-Y layout, and has it flash; when done, it resets it again
function TestDeviceLPM:testResetsTheSurfaceAndHasItFlash()
  lu.assertEquals(device.prepareForUse(), { "B0 00 00", "B0 00 28" })
  lu.assertEquals(device.releaseFromUse(), { "B0 00 00" })
end

-- the top row, from the left: Up, Down, Left, Right, Session, User 1,
-- User 2 and Mixer (see src/lpm/GLOSSARY.md); User 1 and User 2 do nothing
function TestDeviceLPM:testTheTopRow()
  lu.assertEquals({ c.play, c.fillIn, c.back, c.forward, c.setup, c.shift },
    { 91, 92, 93, 94, 95, 98 })
  lu.assertEquals(c.unused, { 96, 97, 98 })
end

-- it has no logo that lights up
function TestDeviceLPM:testTheSetupButtonStandsInForTheLogo()
  lu.assertEquals(c.logo, c.setup)
  lu.assertNotNil(makeColourEvent(c.logo, colours.amber.dim))
end

function TestDeviceLPM:testAPadLaunchesItsClip()
  state.present[press.buttonIndex(3, 5)] = true
  -- the third pad of the fifth row from the top
  lu.assertTrue(receiveMidi(processSurface, noteOn, 4 * 16 + 2, 127))
  lu.assertEquals(surface.handledInputs()[1], { time_stamp = 0, item = items.track3selection.index, value = 5 })
end

-- the scene buttons send notes, as the pads do
function TestDeviceLPM:testASceneButtonSendsANote()
  for track = 1, 8 do
    state.present[press.buttonIndex(track, 2)] = true
  end
  lu.assertTrue(receiveMidi(processSurface, noteOn, 1 * 16 + 8, 127))
  lu.assertEquals(surface.handledInputs()[1], { time_stamp = 0, item = items.track1selection.index, value = 2 })
end

function TestDeviceLPM:testTheTopRowSendsControlChanges()
  -- Down, the fill-in button
  lu.assertTrue(receiveMidi(processSurface, controlChange, 105, 127))
  lu.assertEquals(surface.handledInputs(), { { time_stamp = 0, item = items.fillin.index, value = 1 } })
end

-- Session acts when it is let go
function TestDeviceLPM:testSessionIsTheSetupButton()
  lu.assertTrue(receiveMidi(processSurface, controlChange, 108, 127))
  lu.assertEquals(surface.handledInputs(), {})
  lu.assertTrue(receiveMidi(processSurface, controlChange, 108, 0))
  lu.assertEquals(surface.handledInputs(), { { time_stamp = 0, item = items.setup.index, value = press.setupClipPicking } })
end

-- with Mixer held, the pads of the bottom row are the function buttons
function TestDeviceLPM:testMixerIsShift()
  state.present[press.buttonIndex(3, 1)] = true
  state["function"] = press.functionMute
  lu.assertTrue(receiveMidi(processSurface, controlChange, 111, 127))
  lu.assertTrue(receiveMidi(processSurface, noteOn, 7 * 16 + 2, 127))
  lu.assertEquals(surface.handledInputs(), { { time_stamp = 0, item = items.track3mute.index, value = 1 } })
end

function TestDeviceLPM:testOtherMidiIsLeftAlone()
  -- a control change with the number of a pad, and those the codec sends
  lu.assertFalse(receiveMidi(processSurface, controlChange, 4 * 16 + 2, 127))
  lu.assertFalse(receiveMidi(processSurface, controlChange, 0, 40))
  -- a note with the number of a button of the top row
  lu.assertFalse(receiveMidi(processSurface, noteOn, 105, 127))
  lu.assertEquals(surface.handledInputs(), {})
end

-- the whole way from what Launchnik reports to the MIDI the surface gets
function TestDeviceLPM:testLightsAreInTheSurfacesColours()
  surface.report {
    setup = 0,
    -- red and vibrant: the clip is playing
    track1clip1light = 1 * 3 + 1 + 1,
    -- green and flashing: the clip is queued
    track2clip1light = 5 * 3 + 2 + 1,
  }
  local events = surface.deliver()
  lu.assertItemsEquals(events, {
    "90 00 3F",
    "90 01 3B",
    -- Session and the play button
    "B0 6C 1D",
    "B0 68 1C",
  })
  lu.assertEquals(surface.deliver(), {})
end
