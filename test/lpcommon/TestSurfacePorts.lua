local test = require "test.lib._"
local lu = test.luaUnit
local const = require "src.lpcommon.config.constants"
local items = require "src.lpcommon.config.items"
local state = require "src.lpcommon.lib.state._"
local colours = require "src.lpcommon.lib.colour.config"
local makeProcessSurface = require "src.lpcommon.remote.processMidi.surface"
local makeDeliverSurface = require "src.lpcommon.remote.deliverMidi.surface"
local launchnik = require "src.lpcommon.lib.launchnik._"
local surface = require "src.lpcommon.lib.surface._"
local defineItemIndices = require "test.lpcommon.defineItemIndices"
local receiveMidi = require "test.lpcommon.receiveMidi"
local sendOf = require "test.lpcommon.sendOf"

-- defines the test class TestSurfacePorts<suffix> for the device given (see
-- src/lppmk3/device.lua)
return function(device, suffix)
  local TestSurfacePorts = {}
  _G["TestSurfacePorts" .. suffix] = TestSurfacePorts

  local makeColourEvent = device.midi.makeColourEvent
  local processSurface = makeProcessSurface(device)
  local deliverSurface = makeDeliverSurface(device)

  local c = device.controls

  -- a device with rules of its own for its lights has colours of its own
  local dimGreen = device.lightsOf and require "src.lpm.config.colours".green.dim or colours.green.dim

  -- a port that is not the surface's
  local otherPort = const.ports.log

  -- simulates the play button's control change arriving on the given port;
  -- on the Launchpads of the [MK3] generation it is also the colour event
  -- that lights the button while the transport is stopped
  local function receivePlayButtonMidi(port)
    local status, number = sendOf(device, c.play)
    return receiveMidi(processSurface, status, number, colours.green.dim, port)
  end

  -- the transport's lights as the surface gets them from the start: the play
  -- button's
  local function transportEvents()
    return { makeColourEvent(c.play, dimGreen) }
  end

  -- makes the play button count as changed, as it does when the codec is
  -- loaded
  local function markTransportAsChanged()
    state.set("transport.playing", true)
    state.update "transport.playing"
    state.set("transport.playing", false)
  end

  function TestSurfacePorts:setUp()
    remote.clearMocks()
    defineItemIndices()
    launchnik.state.reset()
    state.setShifted(false)
    surface.makeShiftLayer(device).reset()
    markTransportAsChanged()
  end

  function TestSurfacePorts:tearDown()
    state.update "transport.playing"
  end

  function TestSurfacePorts:testProcessesMidiFromSurfacePort()
    lu.assertTrue(receivePlayButtonMidi(const.ports.surface))
    local calls = remote.mock "handle_input".calls
    lu.assertEquals(#calls, 1)
    lu.assertEquals(calls[1][1].item, items.playButton.index)
  end

  function TestSurfacePorts:testSwallowsMidiFromOtherPort()
    lu.assertTrue(receivePlayButtonMidi(otherPort))
    lu.assertEquals(#remote.mock "handle_input".calls, 0)
  end

  function TestSurfacePorts:testDeliversTransportToSurfacePort()
    lu.assertEquals(deliverSurface(const.ports.surface), transportEvents())
  end

  function TestSurfacePorts:testDeliversNothingToOtherPort()
    lu.assertEquals(deliverSurface(otherPort), {})
  end

  function TestSurfacePorts:testOtherPortLeavesTransportToBeDelivered()
    deliverSurface(otherPort)
    lu.assertEquals(deliverSurface(const.ports.surface), transportEvents())
  end
end
