local test = require "test.lib._"
local lu = test.luaUnit
local press = require "src.lpcommon.lib.launchnik.press"
local device = require "src.lpp.device"

TestDeviceLPP = {}

local c = device.controls

-- the codec switches the surface to standalone mode and its programmer
-- layout, in which the pads and round buttons send what the codec expects,
-- and back to the note layout when it is done
function TestDeviceLPP:testSwitchesToTheProgrammerLayoutAndBack()
  lu.assertEquals(device.prepareForUse(), {
    "f0 00 20 29 02 10 21 01 f7",
    "f0 00 20 29 02 10 2c 03 f7",
  })
  lu.assertEquals(device.releaseFromUse(), { "f0 00 20 29 02 10 2c 00 f7" })
end

-- the buttons are laid out as the user guide describes them
-- (docs/launchnik-manuals/launchpad-pro.md)
function TestDeviceLPP:testButtonsAreThoseOfTheUserGuide()
  lu.assertEquals(c.shift, 80)
  -- the arrows of the top row: play, fill-in, back and forward
  lu.assertEquals({ c.play, c.fillIn, c.back, c.forward }, { 91, 92, 93, 94 })
  lu.assertEquals(c.setup, 95)
  -- the left-hand column below Shift: Click, Undo, Delete, Quantise,
  -- Duplicate and Record
  lu.assertEquals({ c.click, c.undo, c.clear, c.quantise, c.duplicate, c.launchnikRecord }, { 70, 60, 50, 40, 30, 10 })
  -- there is no button for Reason's recording
  lu.assertNil(c.record)
  -- Double, Note, Device and User do nothing
  lu.assertEquals(c.unused, { 20, 96, 97, 98 })
  lu.assertEquals(c.logo, 99)
  lu.assertEquals(c.firstFunctionButton, 1)
end

-- with Shift held, the function buttons printed Track Select (2), Mute (3),
-- Solo (4) and Stop Clip (8) are the function select buttons, and the rest of
-- the row nothing
function TestDeviceLPP:testFunctionSelectButtonsAreOnTheShiftLayer()
  local functions = {}
  for place = 1, 8 do
    local control = c.shiftLayer[place]
    lu.assertNotNil(control)
    functions[place] = control and c.functionSelectButtons[control]
  end
  lu.assertEquals(functions, { false, press.functionLive, press.functionMute, press.functionSolo, false, false, false, press.functionStop })
end

-- every control the codec uses is a different one
function TestDeviceLPP:testControlsDoNotOverlap()
  local used = {}
  local function use(control)
    lu.assertNil(used[control], "control " .. control .. " used twice")
    used[control] = true
  end
  for _, name in ipairs({ "shift", "back", "forward", "clear", "duplicate", "quantise", "fillIn", "setup", "logo", "play", "click", "undo", "launchnikRecord" }) do
    use(c[name])
  end
  for control = c.firstFunctionButton, c.firstFunctionButton + 7 do
    use(control)
  end
  for row = 1, 8 do
    use(row * 10 + 9)
  end
  for control in pairs(c.functionSelectButtons) do
    use(control)
  end
  for _, control in ipairs(c.unused) do
    use(control)
  end
end
