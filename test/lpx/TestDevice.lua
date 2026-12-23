local test = require "test.lib._"
local lu = test.luaUnit
local press = require "src.lpcommon.lib.launchnik.press"
local device = require "src.lpx.device"

TestDeviceLPX = {}

local c = device.controls

-- the codec switches the surface to programmer mode and back to live mode
function TestDeviceLPX:testSwitchesToProgrammerModeAndBack()
  lu.assertEquals(device.prepareForUse(), { "f0 00 20 29 02 0c 0e 01 f7" })
  lu.assertEquals(device.releaseFromUse(), { "f0 00 20 29 02 0c 0e 00 f7" })
end

function TestDeviceLPX:testLightsByControlChange()
  lu.assertEquals(device.midi.makeColourEvent(11, 5), "B0 0B 05")
  lu.assertEquals(device.midi.makeColourEvent(99, 3, device.const.colourBehaviour.pulsing), "B2 63 03")
end

-- the top row, from the left: Up, Down, Left, Right, Session, Note, Custom
-- and Capture MIDI; Note does nothing
function TestDeviceLPX:testTheTopRow()
  lu.assertEquals({ c.play, c.fillIn, c.back, c.forward, c.setup, c.shift, c.launchnikRecord },
    { 91, 92, 93, 94, 95, 97, 98 })
  lu.assertEquals(c.unused, { 96 })
  lu.assertEquals(c.logo, 99)
  -- the setup button shows the mode colour as well as the logo
  lu.assertTrue(c.setupShowsMode)
end

-- with Shift held, the scene buttons are, from the top: nothing, clear,
-- duplicate, quantise, stop, mute, solo and nothing
function TestDeviceLPX:testTheShiftLayer()
  local layer = c.shiftLayer
  lu.assertEquals({ layer[89], layer[79], layer[69], layer[59], layer[19] },
    { false, c.clear, c.duplicate, c.quantise, false })
  lu.assertEquals(c.functionSelectButtons[layer[49]], press.functionStop)
  lu.assertEquals(c.functionSelectButtons[layer[39]], press.functionMute)
  lu.assertEquals(c.functionSelectButtons[layer[29]], press.functionSolo)
  for track = 1, 8 do
    lu.assertEquals(layer[10 + track], c.firstFunctionButton + track - 1)
  end
  -- every control of the Shift layer has a place and a number of its own,
  -- which nothing on the surface sends
  local used = {}
  for _, control in pairs(layer) do
    if control then
      lu.assertNil(used[control], control)
      used[control] = true
      lu.assertTrue(control > 99 and control <= 127, control)
    end
  end
end
