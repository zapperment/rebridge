local test = require "test.lib._"
local lu = test.luaUnit
local device = require "src.lppmk3.device"

TestDeviceLPPMK3 = {}

local c = device.controls

-- the buttons that do nothing are turned off, so that none stays lit from
-- what lit it before
function TestDeviceLPPMK3:testUnusedButtonsAreTheOnesThatDoNothing()
  lu.assertEquals(c.unused, { 80, 30, 94, 95, 96, 97, 98, 1, 4, 5, 6, 7 })
end

-- every control the codec uses is a different one, and none of them unused
function TestDeviceLPPMK3:testControlsDoNotOverlap()
  local used = {}
  local function use(control)
    lu.assertNil(used[control], "control " .. control .. " used twice")
    used[control] = true
  end
  for _, name in ipairs({ "shift", "back", "forward", "clear", "duplicate", "quantise", "fillIn", "setup", "logo", "play", "launchnikRecord" }) do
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

-- Session stands for Launchnik's setup button and shows the mode colour, as
-- on the Launchpad Pro
function TestDeviceLPPMK3:testSessionIsTheSetupButton()
  lu.assertEquals(c.setup, 93)
  lu.assertTrue(c.setupShowsMode)
end

-- the arrow pointing down is the fill-in button, as on the other Launchpads
function TestDeviceLPPMK3:testArrowDownIsTheFillInButton()
  lu.assertEquals(c.fillIn, 70)
end
