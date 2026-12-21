local test = require "test.lib._"
local lu = test.luaUnit
local const = require "src.lppmk3.config.constants"
local items = require "src.lpcommon.config.items"
local launchnik = require "src.lpcommon.lib.launchnik._"
local makeProcessSurface = require "src.lpcommon.remote.processMidi.surface"
local device = require "src.lppmk3.device"
local defineItemIndices = require "test.lpcommon.defineItemIndices"

-- the Session button, control change 93, stands for Launchnik's setup
-- button, as on the Launchpad Pro and the Launchpad MK2; the surface's own
-- Setup button does nothing
TestProcessSetupButtonLPPMK3 = {}

local processSurface = makeProcessSurface(device)
local state = launchnik.state
local controlChange = 176

local function receive(status, data1, data2)
  remote.mock "match_midi":impl(function(midi)
    if midi == "xx yy zz" then
      return { x = status, y = data1, z = data2 }
    end
    return nil
  end)
  return processSurface({ time_stamp = 0, port = const.ports.surface })
end

function TestProcessSetupButtonLPPMK3:setUp()
  remote.clearMocks()
  defineItemIndices()
  state.reset()
end

function TestProcessSetupButtonLPPMK3:tearDown()
  state.reset()
end

-- it acts when it is let go
function TestProcessSetupButtonLPPMK3:testReleasingSetupEntersClipPicking()
  lu.assertTrue(receive(controlChange, 93, 127))
  lu.assertEquals(#remote.mock "handle_input".calls, 0)
  lu.assertTrue(receive(controlChange, 93, 0))
  local calls = remote.mock "handle_input".calls
  lu.assertEquals(#calls, 1)
  lu.assertEquals(calls[1][1].item, items.setup.index)
  lu.assertEquals(calls[1][1].value, launchnik.press.setupClipPicking)
end

function TestProcessSetupButtonLPPMK3:testReleasingSetupInSetupModeReturnsToLaunchMode()
  state.setup = 17
  receive(controlChange, 93, 127)
  receive(controlChange, 93, 0)
  lu.assertEquals(remote.mock "handle_input".calls[1][1].value, launchnik.press.setupLaunchMode)
end

-- there is no other port it could arrive on
function TestProcessSetupButtonLPPMK3:testMidiFromAnotherPortIsSwallowed()
  remote.mock "match_midi":impl(function()
    return { x = controlChange, y = 93, z = 0 }
  end)
  lu.assertTrue(processSurface({ time_stamp = 0, port = const.ports.log }))
  lu.assertEquals(#remote.mock "handle_input".calls, 0)
end
