local test = require "test.lib._"
local lu = test.luaUnit
local const = require "src.lpp.config.constants"
local items = require "src.lpcommon.config.items"
local launchnik = require "src.lpcommon.lib.launchnik._"
local makeProcessSurface = require "src.lpcommon.remote.processMidi.surface"
local device = require "src.lpp.device"
local defineItemIndices = require "test.lpcommon.defineItemIndices"

-- the user picks the MIDI channel of the programmer layout on the surface's
-- setup page, so its pads and buttons may send on any channel; the codec
-- lights them by SysEx message, which has none
TestMidiChannelLPP = {}

local processSurface = makeProcessSurface(device)
local state = launchnik.state
local channel8 = 7

local function receive(status, data1, data2)
  remote.mock "match_midi":impl(function(midi)
    if midi == "xx yy zz" then
      return { x = status, y = data1, z = data2 }
    end
    return nil
  end)
  return processSurface({ time_stamp = 0, port = const.ports.surface })
end

function TestMidiChannelLPP:setUp()
  remote.clearMocks()
  defineItemIndices()
  state.reset()
end

function TestMidiChannelLPP:tearDown()
  state.reset()
end

function TestMidiChannelLPP:testButtonsSendOnAnyChannel()
  lu.assertTrue(receive(176 + channel8, 95, 127))
  lu.assertTrue(receive(176 + channel8, 95, 0))
  local calls = remote.mock "handle_input".calls
  lu.assertEquals(#calls, 1)
  lu.assertEquals(calls[1][1].item, items.setup.index)
end

function TestMidiChannelLPP:testPadsSendOnAnyChannel()
  lu.assertTrue(receive(144 + channel8, 11, 127))
  lu.assertTrue(#remote.mock "handle_input".calls > 0)
end

-- a pad let go may send a note off on that channel, which counts as on
-- channel 1
function TestMidiChannelLPP:testNoteOffOnAnyChannelLetsGo()
  receive(144, 11, 127)
  receive(144, 11, 0)
  local onChannel1 = remote.mock "handle_input".calls
  lu.assertTrue(#onChannel1 > 0)
  remote.clearMocks()
  defineItemIndices()
  state.reset()
  receive(144 + channel8, 11, 127)
  receive(128 + channel8, 11, 64)
  lu.assertEquals(remote.mock "handle_input".calls, onChannel1)
end
