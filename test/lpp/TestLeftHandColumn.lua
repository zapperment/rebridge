local test = require "test.lib._"
local lu = test.luaUnit
local items = require "src.lpcommon.config.items"
local colours = require "src.lpcommon.lib.colour.config"
local launchnik = require "src.lpcommon.lib.launchnik._"
local device = require "src.lpp.device"
local makeHarness = require "test.lpcommon.surfaceHarness"

-- The buttons of the Launchpad Pro that the other Launchpads lack or have
-- elsewhere, as the user guide describes them
-- (docs/launchnik-manuals/launchpad-pro.md): Undo and Click in the left-hand
-- column, which tell Launchnik to undo the last recording and switch
-- Reason's metronome on and off, and the arrows up and down in the top row,
-- which are the play button and the fill-in button.
TestLeftHandColumnLPP = {}

local state = launchnik.state
local press = launchnik.press
local makeColourEvent = device.midi.makeColourEvent
local surface = makeHarness(device)
local c = device.controls

local undo, click = 60, 70

-- whether the events hold the one given
local function holds(events, event)
  for _, e in ipairs(events) do
    if e == event then
      return true
    end
  end
  return false
end

function TestLeftHandColumnLPP:setUp()
  surface.reset()
end

function TestLeftHandColumnLPP:tearDown()
  surface.reset()
end

-- in launch mode, with a track whose output A is in Rec'n'Run mode, a tap
-- on Undo tells Launchnik to undo, and each tap after that once more
function TestLeftHandColumnLPP:testUndoUndoesInLaunchMode()
  surface.report { setup = 0, track2cvmodea = 3, duplicate = 5 }
  lu.assertTrue(surface.button(undo, 127))
  lu.assertEquals(surface.handledInputs(), { { time_stamp = 0, item = items.duplicate.index, value = press.undoOf(5) } })
  remote.clearMocks()
  surface.button(undo, 0)
  lu.assertEquals(surface.handledInputs(), {})
  surface.report { duplicate = press.undoOf(5) }
  remote.clearMocks()
  surface.button(undo, 127)
  lu.assertEquals(surface.handledInputs(), { { time_stamp = 0, item = items.duplicate.index, value = press.undoOf(press.undoOf(5)) } })
end

-- without such a track, Launchnik shows the alert box of the quantise button
function TestLeftHandColumnLPP:testUndoWithoutRecNRunTrackShowsTheAlert()
  surface.report { setup = 0, duplicate = 5 }
  surface.button(undo, 127)
  lu.assertEquals(surface.handledInputs(), { { time_stamp = 0, item = items.duplicate.index, value = press.refusedQuantiseOf(5) } })
end

-- outside launch mode it does nothing
function TestLeftHandColumnLPP:testUndoDoesNothingOutsideLaunchMode()
  for _, setup in ipairs({ press.setupClipPicking, press.setupClearMode, press.setupSourcePicking, press.setupRecordMode, press.setupQuantiseMode, 2 }) do
    surface.report { setup = setup, track2cvmodea = 3 }
    remote.clearMocks()
    lu.assertTrue(surface.button(undo, 127))
    lu.assertEquals(surface.handledInputs(), {}, "setup " .. setup)
    surface.button(undo, 0)
  end
end

-- Undo is dim white where a tap undoes, and dark elsewhere
function TestLeftHandColumnLPP:testUndoLightsWhereItUndoes()
  surface.deliver()
  lu.assertEquals(state.undoButtonColour, colours.off)
  surface.report { setup = 0, track2cvmodea = 3 }
  lu.assertTrue(holds(surface.deliver(), makeColourEvent(undo, colours.white.dim)))
  surface.report { setup = press.setupClearMode }
  lu.assertTrue(holds(surface.deliver(), makeColourEvent(undo, colours.off)))
  surface.report { setup = 0 }
  lu.assertTrue(holds(surface.deliver(), makeColourEvent(undo, colours.white.dim)))
  surface.report { track2cvmodea = 2 }
  lu.assertTrue(holds(surface.deliver(), makeColourEvent(undo, colours.off)))
end

-- a double-tap on Delete only enters clear mode and leaves it again: Undo
-- is the button for undoing
function TestLeftHandColumnLPP:testDoubleTapOnDeleteDoesNotUndo()
  surface.report { setup = 0, track2cvmodea = 3, duplicate = 5 }
  remote.mock "get_time_ms":impl(function() return 1000 end)
  surface.button(c.clear, 127)
  surface.button(c.clear, 0)
  surface.report { setup = press.setupClearMode }
  remote.clearMocks()
  remote.mock "get_time_ms":impl(function() return 1100 end)
  surface.button(c.clear, 127)
  lu.assertEquals(surface.handledInputs(), { { time_stamp = 0, item = items.setup.index, value = press.setupLaunchMode } })
end

-- Click switches Reason's metronome on and off, with or without Shift, in
-- any mode
function TestLeftHandColumnLPP:testClickTogglesTheMetronome()
  local toggle = { { time_stamp = 0, item = items.clickButton.index, value = 1 } }
  for _, setup in ipairs({ 0, press.setupClipPicking, press.setupClearMode }) do
    surface.report { setup = setup }
    remote.clearMocks()
    lu.assertTrue(surface.button(click, 127))
    lu.assertEquals(surface.handledInputs(), toggle)
    remote.clearMocks()
    lu.assertTrue(surface.button(click, 0))
    lu.assertEquals(surface.handledInputs(), {})
  end
  surface.holdShift(true)
  remote.clearMocks()
  surface.button(click, 127)
  lu.assertEquals(surface.handledInputs(), toggle)
end

-- Click is dim white while the metronome is off, vibrant yellow while it is
-- on, and stands still either way
function TestLeftHandColumnLPP:testClickShowsTheMetronome()
  -- the reset delivered nothing yet for the metronome being off
  local stateManager = require "src.lpcommon.lib.state._"
  stateManager.set("transport.click", nil)
  stateManager.update "transport.click"
  stateManager.set("transport.click", false)
  lu.assertTrue(holds(surface.deliver(), makeColourEvent(click, colours.white.dim)))
  surface.report { clickButton = 1 }
  local events = surface.deliver()
  lu.assertTrue(holds(events, makeColourEvent(click, colours.yellow.vibrant)))
  lu.assertEquals(#events, 1)
  lu.assertEquals(surface.deliver(), {})
  surface.report { clickButton = 0 }
  lu.assertEquals(surface.deliver(), { makeColourEvent(click, colours.white.dim) })
end

-- the arrow up starts and stops Reason's transport, the arrow down is the
-- fill-in button, and Double, formerly the play button, does nothing
function TestLeftHandColumnLPP:testArrowsUpAndDownArePlayAndFillIn()
  surface.report { setup = 0 }
  remote.clearMocks()
  surface.button(91, 127)
  lu.assertEquals(surface.handledInputs(), { { time_stamp = 0, item = items.playButton.index, value = 1 } })
  remote.clearMocks()
  surface.button(92, 127)
  lu.assertEquals(surface.handledInputs(), { { time_stamp = 0, item = items.fillin.index, value = 1 } })
  surface.button(92, 0)
  remote.clearMocks()
  surface.button(20, 127)
  surface.button(20, 0)
  lu.assertEquals(surface.handledInputs(), {})
end

-- Record is Launchnik's record button, not Reason's
function TestLeftHandColumnLPP:testRecordIsLaunchniksRecordButton()
  surface.report { setup = 0, recordstate = press.recordReady }
  remote.clearMocks()
  surface.button(10, 127)
  lu.assertEquals(surface.handledInputs(), { { time_stamp = 0, item = items.setup.index, value = press.setupRecordMode } })
end

-- Session, the setup button, shows the mode colour along with the logo
function TestLeftHandColumnLPP:testSessionShowsTheModeColour()
  surface.report { setup = 0 }
  local events = surface.deliver()
  lu.assertTrue(holds(events, makeColourEvent(99, colours.white.bright)))
  lu.assertTrue(holds(events, makeColourEvent(95, colours.white.bright)))
  surface.report { setup = press.setupClearMode }
  events = surface.deliver()
  lu.assertTrue(holds(events, makeColourEvent(99, colours.red.vibrant)))
  lu.assertTrue(holds(events, makeColourEvent(95, colours.red.vibrant)))
end
