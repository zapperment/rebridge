-- What the codec knows about the Launchnik device the surface is mapped to.
-- The host owns all of it; the codec keeps copies only to decide what a press
-- means and to deliver the lights.

local buttonCount = 64
local outputCount = 6

local state = {}

-- what recording does to the clip of a launch button (state.recordLights):
-- nothing, it is queued for recording (armed), or it is being recorded into
state.recordLightNone = 0
state.recordLightArmed = 1
state.recordLightRecording = 2

-- puts everything back to what a new device has, with nothing to deliver
function state.reset()
  -- 0 = launch mode, 1 = clip picking, 2..65 = clip editing, 66..129 =
  -- fill-in editing, 130..193 = landing editing, 194..257 = intro editing,
  -- 258..321 = outro editing, 322 = clear mode, 323 = source picking,
  -- 324..387 and 388..395 = destination picking, 396 = quantise mode, 397 =
  -- quantise setup, 398..471 = clear mode and duplicate mode with patterns
  state.setup = 0
  state.setupChanged = false
  -- 0 = stop, 1 = mute, 2 = solo, 3 = live, which a song opens with
  state["function"] = 3
  state.functionChanged = false
  -- the colours last delivered to the function select buttons, by their
  -- control, which are dark to begin with
  state.functionSelectColours = {}
  -- the same for the function cycle button, on surfaces that have one
  state.functionCycleColour = 0
  -- the kind of change, "mute" or "solo", that a function button held down on
  -- the surface has made, by track, so that letting go of it lets go of the
  -- same button of Launchnik
  state.heldFunctionButtons = {}
  -- the tracks whose relaunch press a pad or scene button on the surface
  -- holds down, so that letting go of it lets go of the press
  state.heldRelaunches = {}
  -- the pad on the surface that holds a show press down, so that letting go
  -- of it lets go of the press; nil while there is none
  state.heldShow = nil
  -- whether a Launchnik is mapped, which the setup item tells
  state.mapped = false
  -- the colour last delivered to the logo, which is dark to begin with
  state.logoColour = 0
  -- the colours last delivered to the back button, the clear button, the
  -- duplicate button, the quantise button and the undo button, which are
  -- dark to begin with
  state.backButtonColour = 0
  state.clearButtonColour = 0
  state.duplicateButtonColour = 0
  state.quantiseButtonColour = 0
  state.undoButtonColour = 0
  -- whether record mode is on; the record state, which says whether a press
  -- of the record button does anything and what the button shows; and the
  -- record items by track, 1..8, which every pick of a record clip moves on
  -- (see launchnik.press.recordPick)
  state.recordMode = false
  state.recordState = 0
  state.recordPicks = {}
  -- the duplicate item, which every duplicate moves on (see
  -- launchnik.press.duplicateOfButton)
  state.duplicate = 0
  -- the quantisation item: Launchnik's default quantisation and quantise
  -- setting (see launchnik.press.packQuantisation)
  state.quantisation = 76
  -- what the record button last showed (see
  -- remote/deliverMidi/recordLight.lua), which is dark to begin with; and,
  -- on a surface whose play button shows the record button's light while
  -- record mode is on or a track is recording, what that last
  -- showed: the record button's light, or nil for the play button's
  state.recordButtonLight = "off"
  state.playButtonRecordLight = nil
  -- the colours last delivered to the fill-in button and the forward button,
  -- which are dark to begin with
  state.fillInButtonColour = 0
  state.forwardButtonColour = 0
  -- the lights of the fill-in button and the forward button
  state.fillInLight = 0
  state.forwardLight = 0
  -- by launch button index, 0..63; the settings of the CV outputs by index
  -- and then by output, 1..6
  state.present = {}
  state.colours = {}
  state.patterns = {}
  state.unipolar = {}
  state.bipolar = {}
  state.transitions = {}
  state.fillInPresent = {}
  state.fillInColours = {}
  state.fillInPatterns = {}
  state.fillInUnipolar = {}
  state.fillInBipolar = {}
  state.fillInTransitions = {}
  state.landingPresent = {}
  state.landingColours = {}
  state.landingPatterns = {}
  state.landingUnipolar = {}
  state.landingBipolar = {}
  state.landingTransitions = {}
  state.landingOneBarPattern = {}
  state.fillInOneBarPattern = {}
  -- whether a fill-in or landing has been set up before, which it keeps
  -- when it is switched on again
  state.fillInSetUp = {}
  state.landingSetUp = {}
  for _, overlay in ipairs({ "intro", "outro" }) do
    state[overlay .. "Present"] = {}
    state[overlay .. "Colours"] = {}
    state[overlay .. "Patterns"] = {}
    state[overlay .. "Unipolar"] = {}
    state[overlay .. "Bipolar"] = {}
    state[overlay .. "Transitions"] = {}
    state[overlay .. "OneBarPattern"] = {}
    state[overlay .. "SetUp"] = {}
  end
  -- the CV modes by track, 1..8, and then by output: 0 = bipolar, 1 =
  -- unipolar, 2 = pattern
  state.cvModes = {}
  state.lights = {}
  state.recordLights = {}
  -- what every control last showed, by control, on surfaces with rules of
  -- their own for their lights (see remote/deliverMidi/ownLights.lua), which
  -- is dark to begin with
  state.shownLights = {}
  state.changedLights = {}
  -- whether each track is live, by track, 1..8
  state.live = {}
  -- the lights of the function buttons, by track, 1..8
  state.functionLights = {}
  state.changedFunctionLights = {}
  -- the lights of the scene buttons, by scene, 1..8 from the top
  state.sceneLights = {}
  state.changedSceneLights = {}
  for track = 1, 8 do
    state.functionLights[track] = 0
    state.live[track] = false
    state.recordPicks[track] = 0
    state.cvModes[track] = {}
    for output = 1, outputCount do
      state.cvModes[track][output] = output == 1 and 2 or 1
    end
  end
  for scene = 1, 8 do
    state.sceneLights[scene] = 0
  end
  for index = 0, buttonCount - 1 do
    state.present[index] = false
    state.patterns[index] = {}
    state.unipolar[index] = {}
    state.bipolar[index] = {}
    state.transitions[index] = {}
    state.fillInPatterns[index] = {}
    state.fillInUnipolar[index] = {}
    state.fillInBipolar[index] = {}
    state.fillInTransitions[index] = {}
    state.landingPatterns[index] = {}
    state.landingUnipolar[index] = {}
    state.landingBipolar[index] = {}
    state.landingTransitions[index] = {}
    for _, overlay in ipairs({ "intro", "outro" }) do
      state[overlay .. "Patterns"][index] = {}
      state[overlay .. "Unipolar"][index] = {}
      state[overlay .. "Bipolar"][index] = {}
      state[overlay .. "Transitions"][index] = {}
      state[overlay .. "Colours"][index] = 0
      state[overlay .. "Present"][index] = false
      state[overlay .. "OneBarPattern"][index] = false
      state[overlay .. "SetUp"][index] = false
      for output = 1, outputCount do
        state[overlay .. "Patterns"][index][output] = index % 8
        state[overlay .. "Unipolar"][index][output] = 0
        state[overlay .. "Bipolar"][index][output] = 12
        state[overlay .. "Transitions"][index][output] = 0
      end
    end
    -- a new clip plays the pattern of its row, at unipolar and bipolar 0
    -- (values are counted in quarter steps, so bipolar 0 is 12), in
    -- the colour of its track; a new device's fill-ins, landings, intros and
    -- outros are the same, in white
    local trackColours = { 1, 2, 3, 5, 7, 9, 11, 13 }
    state.colours[index] = trackColours[math.floor(index / 8) + 1]
    state.fillInColours[index] = 0
    state.landingColours[index] = 0
    for output = 1, outputCount do
      state.patterns[index][output] = index % 8
      state.unipolar[index][output] = 0
      state.bipolar[index][output] = 12
      state.transitions[index][output] = 0
      state.fillInPatterns[index][output] = index % 8
      state.fillInUnipolar[index][output] = 0
      state.fillInBipolar[index][output] = 12
      state.fillInTransitions[index][output] = 0
      state.landingPatterns[index][output] = index % 8
      state.landingUnipolar[index][output] = 0
      state.landingBipolar[index][output] = 12
      state.landingTransitions[index][output] = 0
    end
    state.fillInPresent[index] = false
    state.landingPresent[index] = false
    state.landingOneBarPattern[index] = false
    state.fillInOneBarPattern[index] = false
    state.fillInSetUp[index] = false
    state.landingSetUp[index] = false
    state.lights[index] = 0
    state.recordLights[index] = state.recordLightNone
  end
  -- when the surface's back button went down, so that letting it go can
  -- tell a hold from a click
  state.backPressedAt = nil
  -- when the surface's clear button last entered clear mode, and its
  -- quantise button quantise mode, so that a second tap soon after can be
  -- told as a double-tap
  state.clearPressedAt = nil
  state.quantisePressedAt = nil
end

-- whether launching a clip on a track records into it: record mode is on, the
-- length is a bar or more, which the record state says, and the track is live
function state.records(track)
  return state.recordMode and state.recordState ~= 0 and state.live[track]
end

-- everything a launch button holds, as press.copyButton takes it
function state.button(index)
  return {
    clip = {
      present = state.present[index], colour = state.colours[index], patterns = state.patterns[index],
      unipolar = state.unipolar[index], bipolar = state.bipolar[index], transitions = state.transitions[index],
    },
    fillIn = {
      present = state.fillInPresent[index], colour = state.fillInColours[index], patterns = state.fillInPatterns[index],
      unipolar = state.fillInUnipolar[index], bipolar = state.fillInBipolar[index], transitions = state.fillInTransitions[index],
      oneBarPattern = state.fillInOneBarPattern[index],
      setUp = state.fillInSetUp[index],
    },
    landing = {
      present = state.landingPresent[index], colour = state.landingColours[index], patterns = state.landingPatterns[index],
      unipolar = state.landingUnipolar[index], bipolar = state.landingBipolar[index], transitions = state.landingTransitions[index],
      oneBarPattern = state.landingOneBarPattern[index],
      setUp = state.landingSetUp[index],
    },
    intro = {
      present = state.introPresent[index], colour = state.introColours[index], patterns = state.introPatterns[index],
      unipolar = state.introUnipolar[index], bipolar = state.introBipolar[index], transitions = state.introTransitions[index],
      oneBarPattern = state.introOneBarPattern[index],
      setUp = state.introSetUp[index],
    },
    outro = {
      present = state.outroPresent[index], colour = state.outroColours[index], patterns = state.outroPatterns[index],
      unipolar = state.outroUnipolar[index], bipolar = state.outroBipolar[index], transitions = state.outroTransitions[index],
      oneBarPattern = state.outroOneBarPattern[index],
      setUp = state.outroSetUp[index],
    },
  }
end

state.reset()

return state
