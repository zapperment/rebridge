local test = require "test.lib._"
local lu = test.luaUnit
local const = require "src.lpcommon.config.constants"
local items = require "src.lpcommon.config.items"
local colours = require "src.lpcommon.lib.colour.config"
local launchnik = require "src.lpcommon.lib.launchnik._"
local surface = require "src.lpcommon.lib.surface._"
local setLaunchnik = require "src.lpcommon.remote.setState.launchnik"
local makeDeliverLaunchnik = require "src.lpcommon.remote.deliverMidi.launchnik"
local defineItemIndices = require "test.lpcommon.defineItemIndices"

-- defines the test class TestLaunchnikLights<suffix> for the device given
-- (see src/lppmk3/device.lua)
return function(device, suffix)
  -- what the host reports about Launchnik, and what the surface is made to show
  local TestLaunchnikLights = {}
  _G["TestLaunchnikLights" .. suffix] = TestLaunchnikLights

  local c = device.controls
  -- the codec works out lights, which only become MIDI events on their way
  -- through the Shift layer
  local makeColourEvent = surface.makeLight
  local deliverLaunchnik = makeDeliverLaunchnik(device)

  -- the function button of a track
  local function functionButton(track)
    return c.firstFunctionButton + track - 1
  end

  -- the control change of the function select button of a function
  local function functionSelectButton(func)
    for control, f in pairs(c.functionSelectButtons) do
      if f == func then
        return control
      end
    end
  end

  -- the events of the lists given, one after the other
  local function concat(...)
    local events = {}
    for _, list in ipairs({ ... }) do
      for _, event in ipairs(list) do
        table.insert(events, event)
      end
    end
    return events
  end

  local state = launchnik.state
  local flashing = const.colourBehaviour.flashing
  local pulsing = const.colourBehaviour.pulsing

  -- the settings of a CV output as the host reports them, all four in one
  -- value: those of a new clip in row 1, unless given
  local function packed(settings)
    return launchnik.press.packOutputSettings(settings.pattern or 0, settings.unipolar or 0, settings.bipolar or 12, settings.transition or 0)
  end

  -- the switches of a clip, fill-in, landing, intro or outro as the host
  -- reports them, all in one value: present and oneBarPattern 1 or 0, empty,
  -- white and off unless given
  local function switches(given)
    return launchnik.press.packSwitches(given.present == 1, given.colour or 0, given.oneBarPattern == 1)
  end

  -- simulates the host reporting new values for the named items
  local function report(values, isEnabled)
    local byIndex = {}
    local changed = {}
    for name, value in pairs(values) do
      byIndex[items[name].index] = value
      table.insert(changed, items[name].index)
    end
    remote.mock "get_item_state":impl(function(index)
      return { is_enabled = isEnabled ~= false, value = byIndex[index] }
    end)
    setLaunchnik.setState(changed)
  end

  -- the events with which the function select buttons light up when a
  -- Launchnik is mapped: all dim white in live function, which is the
  -- function a song opens with, but for the one for live, on a surface that
  -- has one, or the function cycle button, which are vibrant cyan
  local function functionSelect()
    local events = {}
    for control, func in pairs(c.functionSelectButtons) do
      local colour = func == launchnik.press.functionLive and colours.cyan.vibrant or colours.white.dim
      events[control] = makeColourEvent(control, colour)
    end
    if c.functionCycle then
      events[c.functionCycle] = makeColourEvent(c.functionCycle, colours.cyan.vibrant)
    end
    local ordered = {}
    for control = 1, 127 do
      if events[control] then
        table.insert(ordered, events[control])
      end
    end
    return ordered
  end

  -- the events with which they go dark when it is no longer mapped
  local function functionSelectOff()
    local events = {}
    for control = 1, 127 do
      if c.functionSelectButtons[control] or control == c.functionCycle then
        table.insert(events, makeColourEvent(control, colours.off))
      end
    end
    return events
  end

  -- the event that lights the undo button in the colour given, on surfaces
  -- with a button of its own for undo (the Launchpad Pro), as a list, which
  -- is empty on the others
  local function undoLight(colour)
    if not c.undo then
      return {}
    end
    return { makeColourEvent(c.undo, colour) }
  end

  -- the events with which the function select buttons light up when a
  -- Launchnik is mapped, followed by the given ones
  local function mappedFunctionSelect(...)
    return concat(functionSelect(), { ... })
  end

  -- the events with which they go dark when it is no longer mapped, followed
  -- by the given ones
  local function unmappedFunctionSelect(...)
    return concat(functionSelectOff(), { ... })
  end

  function TestLaunchnikLights:setUp()
    remote.clearMocks()
    defineItemIndices()
    setLaunchnik.forgetItemIndices()
    state.reset()
  end

  function TestLaunchnikLights:tearDown()
    state.reset()
    setLaunchnik.forgetItemIndices()
  end

  function TestLaunchnikLights:testNothingToDeliverAtFirst()
    lu.assertEquals(deliverLaunchnik(), {})
  end

  function TestLaunchnikLights:testKeepsWhichLaunchButtonsHoldAClip()
    report { track2clip3switches = switches { present = 1 } }
    lu.assertTrue(state.present[launchnik.press.buttonIndex(2, 3)])
    report { track2clip3switches = switches { present = 0 } }
    lu.assertFalse(state.present[launchnik.press.buttonIndex(2, 3)])
  end

  -- light 4 is dim red; track 1 row 1 is the top left pad, 81
  function TestLaunchnikLights:testDimLightIsDeliveredOnceAsStaticDimColour()
    report { track1clip1light = 4 }
    lu.assertEquals(deliverLaunchnik(), { makeColourEvent(81, colours.red.dim) })
    lu.assertEquals(deliverLaunchnik(), {})
  end

  -- light 42 is flashing pink; track 8 row 8 is the bottom right pad, 18
  function TestLaunchnikLights:testFlashingLightAlternatesBetweenDimAndVibrant()
    report { track8clip8light = 42 }
    lu.assertEquals(deliverLaunchnik(), {
      makeColourEvent(18, colours.pink.dim),
      makeColourEvent(18, colours.pink.vibrant, flashing),
    })
  end

  function TestLaunchnikLights:testVibrantWhiteUsesBrightWhite()
    report { track3clip2light = 2 }
    lu.assertEquals(deliverLaunchnik(), { makeColourEvent(73, colours.white.bright, pulsing) })
  end

  -- light 5 is vibrant red: in launch mode, the light of a clip that is playing
  function TestLaunchnikLights:testPadOfAPlayingClipPulses()
    report { track1clip1light = 5 }
    lu.assertEquals(deliverLaunchnik(), { makeColourEvent(81, colours.red.vibrant, pulsing) })
    lu.assertEquals(deliverLaunchnik(), {})
  end

  function TestLaunchnikLights:testPadStopsPulsingWhenItsClipStops()
    report { track1clip1light = 5 }
    deliverLaunchnik()
    report { track1clip1light = 4 }
    lu.assertEquals(deliverLaunchnik(), { makeColourEvent(81, colours.red.dim) })
  end

  -- in setup mode vibrant marks a chosen setting, which stands still
  function TestLaunchnikLights:testVibrantPadStandsStillInSetupMode()
    report { setup = 2 }
    deliverLaunchnik()
    report { track1clip1light = 5 }
    lu.assertEquals(deliverLaunchnik(), { makeColourEvent(81, colours.red.vibrant) })
  end

  -- a pad whose light is vibrant in both modes gets no new light from the host
  function TestLaunchnikLights:testVibrantPadIsDeliveredAgainWhenTheModeChanges()
    report { track1clip1light = 5 }
    deliverLaunchnik()

    report { setup = 2 }
    local events = deliverLaunchnik()
    lu.assertItemsEquals(events, mappedFunctionSelect(
      makeColourEvent(81, colours.red.vibrant),
      makeColourEvent(c.logo, colours.yellow.vibrant),
      makeColourEvent(c.back, colours.green.vibrant)
    ))

    report { setup = 0 }
    events = deliverLaunchnik()
    lu.assertItemsEquals(events, {
      makeColourEvent(81, colours.red.vibrant, pulsing),
      makeColourEvent(c.logo, colours.white.bright),
      makeColourEvent(c.back, colours.off),
      makeColourEvent(c.clear, colours.white.dim),
      makeColourEvent(c.duplicate, colours.white.dim),
    })
  end

  function TestLaunchnikLights:testTrackAndSceneButtonsDoNotPulse()
    -- in stop function, whose function buttons are red
    state["function"] = launchnik.press.functionStop
    report { track8functionlight = 2, scene1light = 5 }
    lu.assertItemsEquals(deliverLaunchnik(), {
      makeColourEvent(functionButton(8), colours.red.vibrant),
      makeColourEvent(0x59, colours.red.vibrant),
    })
  end

  function TestLaunchnikLights:testEveryLightHasAPaletteEntry()
    for light = 1, 42 do
      report { track1clip1light = light }
      local events = deliverLaunchnik()
      lu.assertTrue(#events >= 1)
      for _, event in ipairs(events) do
        lu.assertNotNil(event)
      end
    end
  end

  function TestLaunchnikLights:testUnlitTurnsThePadOff()
    report { track1clip1light = 5 }
    deliverLaunchnik()
    report { track1clip1light = 0 }
    lu.assertEquals(deliverLaunchnik(), { makeColourEvent(81, colours.off) })
  end

  function TestLaunchnikLights:testUnchangedLightIsNotDeliveredAgain()
    report { track1clip1light = 5 }
    deliverLaunchnik()
    report { track1clip1light = 5 }
    lu.assertEquals(deliverLaunchnik(), {})
  end

  -- the function buttons are in the row beneath the grid; in live function,
  -- which a song opens with, they are cyan
  function TestLaunchnikLights:testFunctionLightsShowInCyanInLiveFunction()
    report { track1functionlight = 1, track2functionlight = 2 }
    lu.assertEquals(deliverLaunchnik(), {
      makeColourEvent(functionButton(1), colours.cyan.dim),
      makeColourEvent(functionButton(2), colours.cyan.vibrant),
    })
    lu.assertEquals(deliverLaunchnik(), {})
  end

  -- the codec keeps whether each track is live, to tell what a press of its
  -- live button means
  function TestLaunchnikLights:testTheCodecKeepsWhetherATrackIsLive()
    report { track3live = 1 }
    lu.assertTrue(state.live[3])
    lu.assertFalse(state.live[4])
    report { track3live = 0 }
    lu.assertFalse(state.live[3])
    deliverLaunchnik()
  end

  -- in stop function they are red
  function TestLaunchnikLights:testFunctionLightsShowInRedInStopFunction()
    report { ["function"] = 0 }
    deliverLaunchnik()
    report { track1functionlight = 1 }
    lu.assertEquals(deliverLaunchnik(), { makeColourEvent(functionButton(1), colours.red.dim) })
    report { track8functionlight = 2 }
    lu.assertEquals(deliverLaunchnik(), { makeColourEvent(functionButton(8), colours.red.vibrant) })
    report { track3functionlight = 3 }
    lu.assertEquals(deliverLaunchnik(), {
      makeColourEvent(functionButton(3), colours.red.dim),
      makeColourEvent(functionButton(3), colours.red.vibrant, flashing),
    })
    report { track3functionlight = 0 }
    lu.assertEquals(deliverLaunchnik(), { makeColourEvent(functionButton(3), colours.off) })
    lu.assertEquals(deliverLaunchnik(), {})
  end

  function TestLaunchnikLights:testFunctionItemRangesAreThoseOfLaunchniksRemoteItems()
    lu.assertEquals({ items["function"].min, items["function"].max }, { 0, 3 })
    for track = 1, 8 do
      local item = items["track" .. track .. "functionlight"]
      lu.assertEquals({ item.min, item.max }, { 0, 4 })
      lu.assertEquals({ items["track" .. track .. "mute"].min, items["track" .. track .. "mute"].max }, { 0, 1 })
      lu.assertEquals({ items["track" .. track .. "solo"].min, items["track" .. track .. "solo"].max }, { 0, 1 })
      lu.assertEquals({ items["track" .. track .. "live"].min, items["track" .. track .. "live"].max }, { 0, 1 })
    end
  end

  -- in mute function the function buttons are yellow, in solo function blue; a
  -- change of function delivers every function button again in its new colour
  -- (no Launchnik is mapped here, so the function select buttons stay dark)
  function TestLaunchnikLights:testFunctionLightsTakeTheColourOfTheFunction()
    report { track1functionlight = 2, track2functionlight = 1, track3functionlight = 0 }
    deliverLaunchnik()
    report { ["function"] = 1 }
    lu.assertEquals(deliverLaunchnik(), {
      makeColourEvent(functionButton(1), colours.yellow.vibrant),
      makeColourEvent(functionButton(2), colours.yellow.dim),
      makeColourEvent(functionButton(3), colours.off),
      makeColourEvent(functionButton(4), colours.off),
      makeColourEvent(functionButton(5), colours.off),
      makeColourEvent(functionButton(6), colours.off),
      makeColourEvent(functionButton(7), colours.off),
      makeColourEvent(functionButton(8), colours.off),
    })
    report { ["function"] = 2, track1functionlight = 1, track2functionlight = 2 }
    local events = deliverLaunchnik()
    lu.assertEquals(events[1], makeColourEvent(functionButton(1), colours.blue.dim))
    lu.assertEquals(events[2], makeColourEvent(functionButton(2), colours.blue.vibrant))
    lu.assertEquals(deliverLaunchnik(), {})
  end

  -- the function select buttons are vibrant in the
  -- colour of their function while it is chosen, dim white otherwise; a
  -- function cycle button is vibrant in the colour of the function chosen
  if c.functionCycle then
    function TestLaunchnikLights:testFunctionCycleButtonShowsTheFunction()
      report { setup = 0 }
      deliverLaunchnik()
      for func, colour in pairs({ [0] = colours.red, [1] = colours.yellow, [2] = colours.blue }) do
        report { ["function"] = func }
        local events = deliverLaunchnik()
        lu.assertEquals(events[#events], makeColourEvent(c.functionCycle, colour.vibrant))
        lu.assertEquals(deliverLaunchnik(), {})
      end
    end
  else
    function TestLaunchnikLights:testFunctionSelectButtonsShowTheFunction()
      -- in stop function, whose function buttons are red
      state["function"] = launchnik.press.functionStop
      report { setup = 0 }
      deliverLaunchnik()
      report { ["function"] = 2 }
      local events = deliverLaunchnik()
      lu.assertItemsEquals({ events[#events - 1], events[#events] }, {
        makeColourEvent(functionSelectButton(launchnik.press.functionSolo), colours.blue.vibrant),
        makeColourEvent(functionSelectButton(launchnik.press.functionStop), colours.white.dim),
      })
      report { ["function"] = 0 }
      events = deliverLaunchnik()
      lu.assertItemsEquals({ events[#events - 1], events[#events] }, {
        makeColourEvent(functionSelectButton(launchnik.press.functionSolo), colours.white.dim),
        makeColourEvent(functionSelectButton(launchnik.press.functionStop), colours.red.vibrant),
      })
    end
  end

  -- the logo shows Launchnik's mode colour: white in launch mode, green in clip
  -- picking, yellow in clip editing, orange in fill-in editing, blue in landing
  -- editing, red in clear mode, and the back button the light of Launchnik's
  -- back button: vibrant white in clip picking and clear mode, vibrant green in
  -- clip editing, vibrant yellow in fill-in editing, vibrant orange in landing
  -- editing, dark in launch mode; the clear button is
  -- dim white in launch mode, vibrant white in clear mode and dark in setup mode
  function TestLaunchnikLights:testLogoAndBackButtonShowTheSetupState()
    report { setup = 1 }
    lu.assertEquals(deliverLaunchnik(), mappedFunctionSelect(
      makeColourEvent(c.logo, colours.green.vibrant),
      makeColourEvent(c.back, colours.white.bright)
    ))
    report { setup = 12 }
    lu.assertEquals(deliverLaunchnik(), {
      makeColourEvent(c.logo, colours.yellow.vibrant),
      makeColourEvent(c.back, colours.green.vibrant),
    })
    -- in fill-in editing the logo is orange, the back button yellow
    report { setup = 76 }
    lu.assertEquals(deliverLaunchnik(), {
      makeColourEvent(c.logo, colours.orange.vibrant),
      makeColourEvent(c.back, colours.yellow.vibrant),
    })
    -- in landing editing the logo is blue, the back button orange
    report { setup = 140 }
    lu.assertEquals(deliverLaunchnik(), {
      makeColourEvent(c.logo, colours.blue.vibrant),
      makeColourEvent(c.back, colours.orange.vibrant),
    })
    -- in intro editing the logo is pink, the back button blue
    report { setup = 204 }
    lu.assertEquals(deliverLaunchnik(), {
      makeColourEvent(c.logo, colours.pink.vibrant),
      makeColourEvent(c.back, colours.blue.vibrant),
    })
    -- in outro editing the logo is turquoise, the back button pink
    report { setup = 268 }
    lu.assertEquals(deliverLaunchnik(), {
      makeColourEvent(c.logo, colours.turquoise.vibrant),
      makeColourEvent(c.back, colours.pink.vibrant),
    })
    report { setup = 12 }
    lu.assertEquals(deliverLaunchnik(), {
      makeColourEvent(c.logo, colours.yellow.vibrant),
      makeColourEvent(c.back, colours.green.vibrant),
    })
    -- editing another launch button keeps the colours
    report { setup = 13 }
    lu.assertEquals(deliverLaunchnik(), {})
    report { setup = 0 }
    lu.assertEquals(deliverLaunchnik(), {
      makeColourEvent(c.logo, colours.white.bright),
      makeColourEvent(c.back, colours.off),
      makeColourEvent(c.clear, colours.white.dim),
      makeColourEvent(c.duplicate, colours.white.dim),
    })
    -- in clear mode the logo and the clear button are red, the back button
    -- vibrant white and the duplicate button dark
    report { setup = 322 }
    lu.assertEquals(deliverLaunchnik(), {
      makeColourEvent(c.logo, colours.red.vibrant),
      makeColourEvent(c.back, colours.white.bright),
      makeColourEvent(c.clear, colours.red.vibrant),
      makeColourEvent(c.duplicate, colours.off),
    })
    report { setup = 0 }
    lu.assertEquals(deliverLaunchnik(), {
      makeColourEvent(c.logo, colours.white.bright),
      makeColourEvent(c.back, colours.off),
      makeColourEvent(c.clear, colours.white.dim),
      makeColourEvent(c.duplicate, colours.white.dim),
    })
  end

  -- a Launchnik in launch mode has the setup state the codec starts with, so it
  -- is being mapped that lights the logo
  function TestLaunchnikLights:testLogoTurnsWhiteWhenLaunchnikIsMapped()
    lu.assertEquals(deliverLaunchnik(), {})
    report { setup = 0, track1live = 1 }
    lu.assertEquals(deliverLaunchnik(), concat(mappedFunctionSelect(
      makeColourEvent(c.logo, colours.white.bright),
      makeColourEvent(c.clear, colours.white.dim),
      makeColourEvent(c.duplicate, colours.white.dim),
      makeColourEvent(c.quantise, colours.white.dim)
    ), undoLight(colours.white.dim)))
    report { setup = 0 }
    lu.assertEquals(deliverLaunchnik(), {})
    report({ setup = 0 }, false)
    lu.assertEquals(deliverLaunchnik(), concat(unmappedFunctionSelect(
      makeColourEvent(c.logo, colours.off),
      makeColourEvent(c.clear, colours.off),
      makeColourEvent(c.duplicate, colours.off),
      makeColourEvent(c.quantise, colours.off)
    ), undoLight(colours.off)))
  end

  -- while no Launchnik is mapped, its items are disabled
  function TestLaunchnikLights:testPadsLogoAndBackButtonGoDarkWhenLaunchnikIsNoLongerMapped()
    report { track1clip1light = 5, track1clip1switches = switches { present = 1 }, track1functionlight = 2, setup = 1 }
    deliverLaunchnik()
    report({ track1clip1light = 5, track1clip1switches = switches { present = 1 }, track1functionlight = 2, setup = 1 }, false)
    lu.assertEquals(deliverLaunchnik(), concat(
      { makeColourEvent(81, colours.off), makeColourEvent(functionButton(1), colours.off) },
      functionSelectOff(),
      { makeColourEvent(c.logo, colours.off), makeColourEvent(c.back, colours.off) }
    ))
    lu.assertFalse(state.present[0])
    lu.assertEquals(state.setup, 0)
  end

  -- the scene buttons take control changes 89 at the top to 19 at the bottom;
  -- light 16 is dim green, 10 dim yellow, 4 dim red
  function TestLaunchnikLights:testSceneLightsAreDeliveredOnceToTheSceneButtons()
    report { scene8light = 16 }
    lu.assertEquals(deliverLaunchnik(), { makeColourEvent(0x13, colours.green.dim) })
    lu.assertEquals(deliverLaunchnik(), {})

    report { scene3light = 10 }
    lu.assertEquals(deliverLaunchnik(), { makeColourEvent(0x45, colours.yellow.dim) })

    report { scene1light = 4 }
    lu.assertEquals(deliverLaunchnik(), { makeColourEvent(0x59, colours.red.dim) })
  end

  function TestLaunchnikLights:testEverySceneButtonHasItsControlChange()
    local controllers = { 0x59, 0x4f, 0x45, 0x3b, 0x31, 0x27, 0x1d, 0x13 }
    for scene, controller in ipairs(controllers) do
      report { ["scene" .. scene .. "light"] = 16 }
      lu.assertEquals(deliverLaunchnik(), { makeColourEvent(controller, colours.green.dim) })
    end
  end

  function TestLaunchnikLights:testSceneLightGoesOutWhenTheIntervalMeterStartsAgain()
    report { scene1light = 4 }
    deliverLaunchnik()
    report { scene1light = 0 }
    lu.assertEquals(deliverLaunchnik(), { makeColourEvent(0x59, colours.off) })
  end

  function TestLaunchnikLights:testSceneLightsGoOutWhileNoLaunchnikIsMapped()
    report { scene8light = 16 }
    deliverLaunchnik()
    report({ scene8light = 16 }, false)
    lu.assertEquals(deliverLaunchnik(), { makeColourEvent(0x13, colours.off) })
  end

  -- in clip picking the scene buttons flash: light 3 is flashing white, 18
  -- flashing green
  function TestLaunchnikLights:testFlashingSceneLightsAreDeliveredAsDimPlusFlashingVibrant()
    report { scene3light = 18 }
    lu.assertEquals(deliverLaunchnik(), {
      makeColourEvent(0x45, colours.green.dim),
      makeColourEvent(0x45, colours.green.vibrant, flashing),
    })
    report { scene1light = 3 }
    lu.assertEquals(deliverLaunchnik(), {
      makeColourEvent(0x59, colours.white.dim),
      makeColourEvent(0x59, colours.white.bright, flashing),
    })
  end

  function TestLaunchnikLights:testKeepsLandings()
    report { track2clip3landingswitches = switches { present = 1 }, track2clip3landingc = packed { transition = 4 } }
    lu.assertTrue(state.landingPresent[launchnik.press.buttonIndex(2, 3)])
    lu.assertEquals(state.landingTransitions[launchnik.press.buttonIndex(2, 3)][3], 4)
    report { track2clip3landingswitches = switches { present = 0 } }
    lu.assertFalse(state.landingPresent[launchnik.press.buttonIndex(2, 3)])
    report { track2clip3landingswitches = switches { oneBarPattern = 1 } }
    lu.assertTrue(state.landingOneBarPattern[launchnik.press.buttonIndex(2, 3)])
    report { track2clip3fillinswitches = switches { oneBarPattern = 1 } }
    lu.assertTrue(state.fillInOneBarPattern[launchnik.press.buttonIndex(2, 3)])
  end

  function TestLaunchnikLights:testKeepsIntrosAndOutros()
    local index = launchnik.press.buttonIndex(2, 3)
    report { track2clip3introswitches = switches { present = 1, colour = 4, oneBarPattern = 1 }, track2clip3introb = packed { pattern = 5 } }
    lu.assertTrue(state.introPresent[index])
    lu.assertEquals(state.introColours[index], 4)
    lu.assertTrue(state.introOneBarPattern[index])
    lu.assertEquals(state.introPatterns[index][2], 5)
    report { track2clip3outroswitches = switches { present = 1, colour = 6 }, track2clip3outroc = packed { transition = 3 }, track2clip3outrod = packed { unipolar = 2 } }
    lu.assertTrue(state.outroPresent[index])
    lu.assertEquals(state.outroColours[index], 6)
    lu.assertEquals(state.outroTransitions[index][3], 3)
    lu.assertEquals(state.outroUnipolar[index][4], 2)
    local button = state.button(index)
    lu.assertEquals(button.intro.colour, 4)
    lu.assertEquals(button.outro.transitions[3], 3)
    report { track2clip3introswitches = switches { present = 0 } }
    lu.assertFalse(state.introPresent[index])
  end

  function TestLaunchnikLights:testKeepsCVSettingsAndFillIns()
    report { track2clip3b = packed { pattern = 5 }, track2clip3fillinswitches = switches { present = 1 } }
    lu.assertEquals(state.patterns[launchnik.press.buttonIndex(2, 3)][2], 5)
    report { track2clip3c = packed { unipolar = 4 }, track2clip3d = packed { bipolar = 1 }, track2clip3e = packed { transition = 2 }, track2clip3fillinf = packed { transition = 3 }, track2cvmodec = 0 }
    lu.assertEquals(state.unipolar[launchnik.press.buttonIndex(2, 3)][3], 4)
    lu.assertEquals(state.bipolar[launchnik.press.buttonIndex(2, 3)][4], 1)
    lu.assertEquals(state.transitions[launchnik.press.buttonIndex(2, 3)][5], 2)
    lu.assertEquals(state.fillInTransitions[launchnik.press.buttonIndex(2, 3)][6], 3)
    lu.assertEquals(state.cvModes[2][3], 0)
    lu.assertTrue(state.fillInPresent[launchnik.press.buttonIndex(2, 3)])
    report { track2clip3fillinswitches = switches { present = 0 } }
    lu.assertFalse(state.fillInPresent[launchnik.press.buttonIndex(2, 3)])
  end

  -- the fill-in button's light is 1 (dim white) or 8 (vibrant orange); the
  -- forward button's is 0 (unlit), 8 (vibrant orange) or 29 (vibrant blue)
  function TestLaunchnikLights:testFillInAndForwardButtonsShowTheirLights()
    report { setup = 0, fillinlight = 1, forwardlight = 0 }
    lu.assertEquals(deliverLaunchnik(), mappedFunctionSelect(
      makeColourEvent(c.logo, colours.white.bright),
      makeColourEvent(c.clear, colours.white.dim),
      makeColourEvent(c.duplicate, colours.white.dim),
      makeColourEvent(c.fillIn, colours.white.dim)
    ))
    report { fillinlight = 8 }
    lu.assertEquals(deliverLaunchnik(), { makeColourEvent(c.fillIn, colours.orange.vibrant) })
    lu.assertEquals(deliverLaunchnik(), {})
    report { forwardlight = 8 }
    lu.assertEquals(deliverLaunchnik(), { makeColourEvent(c.forward, colours.orange.vibrant) })
    report { forwardlight = 29 }
    lu.assertEquals(deliverLaunchnik(), { makeColourEvent(c.forward, colours.blue.vibrant) })
    report { forwardlight = 0, fillinlight = 1 }
    lu.assertEquals(deliverLaunchnik(), {
      makeColourEvent(c.fillIn, colours.white.dim),
      makeColourEvent(c.forward, colours.off),
    })
  end

  function TestLaunchnikLights:testFillInButtonsGoDarkWhenLaunchnikIsNoLongerMapped()
    report { setup = 0, fillinlight = 8, forwardlight = 8, track1live = 1 }
    deliverLaunchnik()
    report({ setup = 0, fillinlight = 8, forwardlight = 8 }, false)
    lu.assertEquals(deliverLaunchnik(), concat(unmappedFunctionSelect(
      makeColourEvent(c.logo, colours.off),
      makeColourEvent(c.clear, colours.off),
      makeColourEvent(c.duplicate, colours.off),
      makeColourEvent(c.quantise, colours.off)
    ), undoLight(colours.off), {
      makeColourEvent(c.fillIn, colours.off),
      makeColourEvent(c.forward, colours.off),
    }))
  end

  -- in clear mode every launch button with something to clear flashes in its
  -- clip's colour, here red (light 6), and every scene button with something
  -- to clear flashes red, which shows as dim red plus flashing vibrant red,
  -- without pulsing; the clear button is red, the duplicate button dark
  function TestLaunchnikLights:testClearModeFlashesRed()
    report { setup = 322, track1clip1light = 6, scene1light = 6 }
    lu.assertEquals(deliverLaunchnik(), concat(
      { makeColourEvent(81, colours.red.dim), makeColourEvent(81, colours.red.vibrant, flashing) },
      functionSelect(),
      {
        makeColourEvent(0x59, colours.red.dim),
        makeColourEvent(0x59, colours.red.vibrant, flashing),
        makeColourEvent(c.logo, colours.red.vibrant),
        makeColourEvent(c.back, colours.white.bright),
        makeColourEvent(c.clear, colours.red.vibrant),
      }
    ))
  end

  -- in duplicate mode the logo and the duplicate button are fuchsia, the back
  -- button vibrant white and the clear button dark
  function TestLaunchnikLights:testDuplicateModeWearsFuchsia()
    report { setup = 0 }
    deliverLaunchnik()
    report { setup = 323 }
    lu.assertEquals(deliverLaunchnik(), {
      makeColourEvent(c.logo, colours.fuchsia.vibrant),
      makeColourEvent(c.back, colours.white.bright),
      makeColourEvent(c.clear, colours.off),
      makeColourEvent(c.duplicate, colours.fuchsia.vibrant),
    })
    -- destination picking looks the same
    report { setup = 330 }
    lu.assertEquals(deliverLaunchnik(), {})
    report { setup = 393 }
    lu.assertEquals(deliverLaunchnik(), {})
    report { setup = 0 }
    lu.assertEquals(deliverLaunchnik(), {
      makeColourEvent(c.logo, colours.white.bright),
      makeColourEvent(c.back, colours.off),
      makeColourEvent(c.clear, colours.white.dim),
      makeColourEvent(c.duplicate, colours.white.dim),
    })
  end

  -- in quantise mode the logo and the quantise button are turquoise, the back
  -- button vibrant white and the clear and duplicate buttons dark
  function TestLaunchnikLights:testQuantiseModeWearsTurquoise()
    report { setup = 0, track4live = 1 }
    deliverLaunchnik()
    report { setup = launchnik.press.setupQuantiseMode }
    -- the undo button, which only works in launch mode, goes dark
    lu.assertEquals(deliverLaunchnik(), concat({
      makeColourEvent(c.logo, colours.turquoise.vibrant),
      makeColourEvent(c.back, colours.white.bright),
      makeColourEvent(c.clear, colours.off),
      makeColourEvent(c.duplicate, colours.off),
      makeColourEvent(c.quantise, colours.turquoise.vibrant),
    }, undoLight(colours.off)))
    -- in clear mode, duplicate mode and the editing steps it is
    -- dark; in clip picking dim white
    for _, setup in ipairs({ 322, 323, 2 }) do
      report { setup = setup }
      deliverLaunchnik()
      lu.assertEquals(state.quantiseButtonColour, colours.off)
    end
    report { setup = 1 }
    deliverLaunchnik()
    lu.assertEquals(state.quantiseButtonColour, colours.white.dim)
    report { setup = 0 }
    deliverLaunchnik()
    lu.assertEquals(state.quantiseButtonColour, colours.white.dim)
    -- without a live track it is dark
    report { track4live = 0 }
    deliverLaunchnik()
    lu.assertEquals(state.quantiseButtonColour, colours.off)
  end

  -- in quantise setup the logo and the quantise button are cyan, the back
  -- button green, as it goes back to clip picking
  function TestLaunchnikLights:testQuantiseSetupWearsCyan()
    report { setup = 0, track2live = 1 }
    deliverLaunchnik()
    report { setup = launchnik.press.setupQuantiseSetup }
    deliverLaunchnik()
    lu.assertEquals(state.logoColour, colours.cyan.vibrant)
    lu.assertEquals(state.backButtonColour, colours.green.vibrant)
    lu.assertEquals(state.clearButtonColour, colours.off)
    lu.assertEquals(state.duplicateButtonColour, colours.off)
    lu.assertEquals(state.quantiseButtonColour, colours.cyan.vibrant)
  end

  -- the host reports the colours, values and transitions of every clip,
  -- fill-in and landing, which a duplicate copies
  function TestLaunchnikLights:testStateKeepsWhatADuplicateCopies()
    report { track2clip3switches = switches { colour = 9 }, track2clip3fillinswitches = switches { colour = 4 }, track2clip3landingswitches = switches { colour = 11 }, track2clip3fillinb = packed { pattern = 5 }, track2clip3landingc = packed { unipolar = 2 }, track2clip3fillind = packed { bipolar = 1 } }
    local index = launchnik.press.buttonIndex(2, 3)
    lu.assertEquals(state.colours[index], 9)
    lu.assertEquals(state.fillInColours[index], 4)
    lu.assertEquals(state.landingColours[index], 11)
    lu.assertEquals(state.fillInPatterns[index][2], 5)
    lu.assertEquals(state.landingUnipolar[index][3], 2)
    lu.assertEquals(state.fillInBipolar[index][4], 1)
    local button = state.button(index)
    lu.assertEquals(button.clip.colour, 9)
    lu.assertEquals(button.fillIn.patterns[2], 5)
    lu.assertEquals(button.landing.colour, 11)
  end

  -- record mode is no setup state: it leaves the logo and the back button
  -- alone
  function TestLaunchnikLights:testRecordModeLeavesTheModeColourAlone()
    report { setup = 0, recordstate = 1 }
    deliverLaunchnik()
    report { recordmode = 1, recordstate = 2 }
    deliverLaunchnik()
    lu.assertEquals(state.logoColour, colours.white.bright)
    lu.assertEquals(state.backButtonColour, colours.off)
  end

  -- in live function the button of a live track is vibrant red while record
  -- mode is on, and flashes red while the track records; those of the other
  -- tracks stay cyan
  function TestLaunchnikLights:testLiveButtonsAreRedInRecordMode()
    report { setup = 0, ["function"] = launchnik.press.functionLive }
    deliverLaunchnik()
    local button = c.firstFunctionButton + 1
    report { track2functionlight = 3 }
    lu.assertEquals(deliverLaunchnik(), {
      makeColourEvent(button, colours.red.dim),
      makeColourEvent(button, colours.red.vibrant, const.colourBehaviour.flashing),
    })
    report { track2functionlight = 4 }
    lu.assertEquals(deliverLaunchnik(), { makeColourEvent(button, colours.red.vibrant) })
    report { track2functionlight = 2 }
    lu.assertEquals(deliverLaunchnik(), { makeColourEvent(button, colours.cyan.vibrant) })
    report { track2functionlight = 1 }
    lu.assertEquals(deliverLaunchnik(), { makeColourEvent(button, colours.cyan.dim) })
  end

  -- only surfaces with a button for it have Launchnik's record button, which
  -- shows what the record state says
  if c.launchnikRecord then
    function TestLaunchnikLights:testRecordButtonShowsTheRecordState()
      report { setup = 0 }
      deliverLaunchnik()
      -- dim white while record mode is off
      report { recordstate = 1 }
      lu.assertEquals(deliverLaunchnik(), { makeColourEvent(c.launchnikRecord, colours.white.dim) })
      -- vibrant red while it is on
      report { recordstate = 2 }
      lu.assertEquals(deliverLaunchnik(), { makeColourEvent(c.launchnikRecord, colours.red.vibrant) })
      -- flashing red while a track is recording
      report { recordstate = 3 }
      lu.assertEquals(deliverLaunchnik(), {
        makeColourEvent(c.launchnikRecord, colours.red.dim),
        makeColourEvent(c.launchnikRecord, colours.red.vibrant, const.colourBehaviour.flashing),
      })
      -- dark while the length is under one bar
      report { recordstate = 0 }
      lu.assertEquals(deliverLaunchnik(), { makeColourEvent(c.launchnikRecord, colours.off) })
    end
  end

  -- what recording does to a clip comes on top of its light, which these
  -- surfaces show as it is
  function TestLaunchnikLights:testTheLightOfARecordedClipStaysAsItIs()
    -- red and vibrant, then the same while the clip is armed and recorded
    local light = 1 * 3 + 1 + 1
    report { setup = 0, track1clip1light = light }
    deliverLaunchnik()
    for _, recording in ipairs { state.recordLightArmed, state.recordLightRecording, state.recordLightNone } do
      report { track1clip1light = light + const.launchButtonLightCount * recording }
      lu.assertEquals(state.lights[0], light)
      lu.assertEquals(state.recordLights[0], recording)
      lu.assertEquals(deliverLaunchnik(), {})
    end
  end
end
