local const = require "src.lpcommon.config.constants"
local colours = require "src.lpm.config.colours"
local launchnik = require "src.lpcommon.lib.launchnik._"
local surface = require "src.lpcommon.lib.surface._"
local recordLight = require "src.lpcommon.remote.deliverMidi.recordLight"

-- What the pads and buttons of the Launchpad Mini show. The surface has red,
-- amber and green only, too few to stand for Launchnik's colours, so here a
-- colour says what a light means rather than which colour it has on
-- Launchnik's panel:
--
--   amber dim       a clip that is not playing, or a button that can be
--                   pressed
--   amber vibrant   a clip that is playing, or what is chosen or going on
--   red             recording, clearing, stopping, or a switch that is off
--   green           playing, duplicating, muting, or a switch that is on
--
-- A flashing light alternates between vibrant and dark.

local press = launchnik.press
local makeLight = surface.makeLight

local function still(colour)
  return makeLight(nil, colour)
end

-- what a hue shows, by brightness as Launchnik counts it: dim, vibrant,
-- flashing
local function looks(hue)
  return {
    [0] = still(hue.dim),
    [1] = still(hue.vibrant),
    [2] = makeLight(nil, hue.vibrant, const.colourBehaviour.pulsing),
  }
end

local dim, vibrant, flashing = 0, 1, 2
local off = still(colours.off)
local red, amber, green = looks(colours.red), looks(colours.amber), looks(colours.green)

-- Launchnik's colours, in its order
local white, launchnikRed, orange, yellow, lime, launchnikGreen, turquoise, cyan, lightBlue, blue, darkBlue, purple, fuchsia, pink =
  0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13

-- the colour and the brightness of a light that is not 0, which is unlit
local function decode(light)
  return math.floor((light - 1) / 3), (light - 1) % 3
end

-- the switches of setup mode (SET/CLEAR, one-bar pattern, and those of
-- quantise setup) are red while off and green while on, everything else in
-- the same place is amber
local switchHues = { [launchnikRed] = red, [launchnikGreen] = green }

-- the rows of the CV outputs, which Launchnik tells apart by their colours:
-- the patterns are orange, or yellow in Rec'n'Run mode, the unipolar values
-- cyan, the bipolar values fuchsia, and the transition is red while off and
-- otherwise lime, light blue, purple or pink
local outputHues = {
  [orange] = green, [yellow] = green,
  [cyan] = amber, [fuchsia] = amber,
  [launchnikRed] = red,
  [lime] = green, [lightBlue] = green, [purple] = green, [pink] = green,
}

-- the interval meter
local meterHues = { [launchnikRed] = red, [yellow] = amber, [launchnikGreen] = green }

-- the hue of each function: of its function buttons, and of its function
-- select button while it is chosen; live has no button of its own
local functionHues = {
  [press.functionStop] = red,
  [press.functionMute] = green,
  [press.functionSolo] = amber,
  [press.functionLive] = green,
}

-- the light of a function button in live function that is vibrant red: the
-- track is live in record mode
local functionLightRecordMode = 4

local lastColourRow = 2
local switchTrack = 8

local function launchModePad(state, index, light)
  local recording = state.recordLights[index]
  if recording == launchnik.state.recordLightArmed then
    return red[flashing]
  end
  if recording == launchnik.state.recordLightRecording then
    return red[vibrant]
  end
  local _, brightness = decode(light)
  return amber[brightness]
end

local function editingPad(track, row, light)
  local colour, brightness = decode(light)
  if row > lastColourRow then
    return (outputHues[colour] or amber)[brightness]
  end
  -- the clip colours, of which red and green are no switches
  if track ~= switchTrack then
    return amber[brightness]
  end
  return (switchHues[colour] or amber)[brightness]
end

-- what the pad of the launch button with the index given shows
local function padLook(state, index)
  local light = state.lights[index]
  if light == 0 then
    return off
  end
  local setup = state.setup
  if setup == press.setupLaunchMode then
    return launchModePad(state, index, light)
  end
  if setup == press.setupClipPicking then
    return state.present[index] and amber[flashing] or green[flashing]
  end
  if press.isClearMode(setup) then
    return red[flashing]
  end
  if press.isDuplicateMode(setup) then
    if press.sourceButton(setup) == index then
      return green[vibrant]
    end
    return state.present[index] and green[flashing] or amber[flashing]
  end
  if setup == press.setupQuantiseMode then
    return amber[flashing]
  end
  if setup == press.setupQuantiseSetup then
    local colour, brightness = decode(light)
    return (switchHues[colour] or amber)[brightness]
  end
  return editingPad(math.floor(index / 8) + 1, index % 8 + 1, light)
end

local function sceneHoldsClip(state, scene)
  for track = 1, 8 do
    if state.present[press.buttonIndex(track, scene)] then
      return true
    end
  end
  return false
end

-- what a scene button shows: its part of the interval meter, the length it
-- stands for, or whether there is something in the scene to clear, duplicate
-- or quantise
local function sceneLook(state, scene)
  local light = state.sceneLights[scene]
  if light == 0 then
    return off
  end
  local setup = state.setup
  local colour = decode(light)
  if setup == press.setupClipPicking then
    -- the current length is green, the others are white
    return amber[colour == launchnikGreen and vibrant or dim]
  end
  if press.isClearMode(setup) then
    return red[flashing]
  end
  if press.isDuplicateMode(setup) then
    if press.sourceScene(setup) == scene then
      return green[vibrant]
    end
    return sceneHoldsClip(state, scene) and green[flashing] or amber[flashing]
  end
  if setup == press.setupQuantiseMode then
    return amber[flashing]
  end
  return (meterHues[colour] or amber)[vibrant]
end

local function functionLook(state, track)
  local func, light = state["function"], state.functionLights[track]
  if light == 0 then
    return off
  end
  if func == press.functionLive then
    if light == functionLightRecordMode then
      return red[vibrant]
    end
    if light - 1 == flashing then
      return red[flashing]
    end
  end
  -- a change of function may arrive before the lights that go with it
  return (functionHues[func] or amber)[light - 1] or off
end

local function functionSelectLook(state, func)
  if state["function"] == func then
    return functionHues[func][vibrant]
  end
  return amber[dim]
end

local function quantiseLook(state)
  if state.setup == press.setupQuantiseSetup then
    return amber[vibrant]
  end
  local opens = state.setup == press.setupLaunchMode or state.setup == press.setupClipPicking
  return opens and press.hasLiveTrack(state.live) and amber[dim] or off
end

local recordLooks = {
  off = off,
  ready = amber[dim],
  red = red[vibrant],
  flashing = red[flashing],
}

local function clipIsArmed(state)
  for index = 0, 63 do
    if state.recordLights[index] == launchnik.state.recordLightArmed then
      return true
    end
  end
  return false
end

-- the play button: green, dim while stopped; in record mode red instead,
-- vibrant also while a clip is queued for recording, and flashing while one
-- is being recorded
local function playLook(state, playing)
  if recordLight.isRed(state) then
    if recordLight.key(state) == "flashing" then
      return red[flashing]
    end
    return red[(playing or clipIsArmed(state)) and vibrant or dim]
  end
  return green[playing and vibrant or dim]
end

-- the control of a scene button, 89 at the top to 19 at the bottom
local function sceneButton(scene)
  return (9 - scene) * 10 + 9
end

-- makes the function that says what every control of the device given shows,
-- each as a light without a control (see lib/surface/makeLight.lua in
-- src/lpcommon), by control, for the state of Launchnik given and whether
-- Reason is playing; while no Launchnik is mapped, only the play button is
-- lit
return function(controls)
  -- by scene, the control that shares the scene button's place on the Shift
  -- layer
  local shiftControls = {}
  for scene = 1, 8 do
    shiftControls[scene] = controls.shiftLayer[sceneButton(scene)]
  end

  return function(state, playing)
    local shown = {}
    shown[controls.play] = playLook(state, playing)
    if not state.mapped then
      return shown
    end

    for index = 0, 63 do
      local track, row = math.floor(index / 8) + 1, index % 8 + 1
      shown[(9 - row) * 10 + track] = padLook(state, index)
    end
    -- in clear mode, duplicate mode and quantise mode the scene buttons show
    -- their scenes and the pads of the bottom row their clips with Shift held,
    -- too (controls.clipsShowWithShift)
    local withShift = press.actsOnScenes(state.setup)
    for track = 1, 8 do
      shown[controls.firstFunctionButton + track - 1] = withShift and padLook(state, press.buttonIndex(track, 8)) or functionLook(state, track)
    end

    local inLaunchMode = state.setup == press.setupLaunchMode
    shown[controls.setup] = amber[inLaunchMode and dim or vibrant]
    shown[controls.back] = inLaunchMode and off or amber[dim]
    shown[controls.forward] = state.forwardLight ~= 0 and amber[dim] or off
    if state.fillInLight ~= 0 then
      local _, brightness = decode(state.fillInLight)
      shown[controls.fillIn] = amber[brightness]
    end
    shown[controls.launchnikRecord] = recordLooks[recordLight.key(state)]

    shown[controls.clear] = inLaunchMode and amber[dim] or off
    shown[controls.duplicate] = inLaunchMode and amber[dim] or off
    shown[controls.quantise] = quantiseLook(state)
    for control, func in pairs(controls.functionSelectButtons) do
      shown[control] = functionSelectLook(state, func)
    end

    for scene = 1, 8 do
      local look = sceneLook(state, scene)
      shown[sceneButton(scene)] = look
      if withShift then
        shown[shiftControls[scene]] = look
      end
    end
    return shown
  end
end
