-- What pressing a button of Launchnik changes; the same rules the device's own
-- panel follows (Press.cpp in the Launchnik repository, see its ADR 0002), so
-- the cases of test/lpcommon/TestPress.lua mirror the device's tests.
--
-- Tracks and rows are numbered from 1. A launch button's index is 0..63,
-- counted down track 1 first. A change names one property and its new value:
--   { kind = "selection", track = 1..8, value = 0..8 }
--   { kind = "setup", value = 0..471 }
--   { kind = "length", value = 0..7 }
--   { kind = "switches", index = 0..63, value = 0..55 }
--   { kind = "output", index = 0..63, output = 1..6, value = 0..31359 }
--   { kind = "fillinswitches", index = 0..63, value = 0..55 }
--   { kind = "fillinoutput", index = 0..63, output = 1..6, value = 0..31359 }
--   { kind = "landingswitches", index = 0..63, value = 0..55 }
--   { kind = "landingoutput", index = 0..63, output = 1..6, value = 0..31359 }
--   and the same with "intro" and "outro" in place of "landing"
-- The value of an output is all four of its settings in one number, see
-- packOutputSettings; that of the switches is whether there is a clip,
-- fill-in, landing, intro or outro, its colour and one-bar pattern, see
-- packSwitches.
--   { kind = "fillin", value = 0..1 }
--   { kind = "function", value = 0..3 }
--   { kind = "mute" | "solo" | "relaunch" | "live", track = 1..8, value = 0..1 }
--   { kind = "show", value = 0..64 }
--   { kind = "recordmode", value = 0..1 }
--   { kind = "record", track = 1..8, value = 0..24 }
--   { kind = "duplicate", value = 0..1956 }
--   { kind = "quantisation", value = 0..431 }
-- A press of a launch button outside fill-in editing, landing editing, intro
-- editing, outro editing, clear mode and duplicate mode, a function button, a function select button, the
-- setup button, the clear button, the duplicate button, the back button, the
-- forward button or the fill-in button changes one property at most; a press
-- of a scene button, or of a launch button in fill-in editing, landing
-- editing, intro editing, outro editing, clear mode or duplicate mode, yields
-- a list of changes.

local selectionStop = 0

-- what the function buttons do; the first three have a function select
-- button each, live is chosen by pressing the one of the function already
-- chosen, and is what a song opens with
local functionStop = 0
local functionMute = 1
local functionSolo = 2
local functionLive = 3

local setupLaunchMode = 0
local setupClipPicking = 1
local setupFirstClipEditing = 2
local setupFirstFillInEditing = 66
local setupFirstLandingEditing = 130
local setupFirstIntroEditing = 194
local setupFirstOutroEditing = 258
-- clear mode, duplicate mode and quantise mode are not part of
-- setup mode; quantise setup is, reached from clip picking with the quantise
-- button;
-- duplicate mode is source picking, then destination picking for a launch
-- button or a scene as the source
local setupClearMode = 322
local setupSourcePicking = 323
local setupFirstClipDestinationPicking = 324
local setupFirstSceneDestinationPicking = 388
local setupQuantiseMode = 396
local setupQuantiseSetup = 397
-- clear mode and duplicate mode once more, with patterns, entered with Shift
-- held (see ADR 0023 of the Launchnik repository)
local setupClearModeWithPatterns = 398
local setupSourcePickingWithPatterns = 399
local setupFirstClipDestinationPickingWithPatterns = 400
local setupFirstSceneDestinationPickingWithPatterns = 464
local setupCount = 472

-- what Launchnik's record button shows, its Remote item Record State (see
-- CLauncher::ERecordState); record mode itself is a switch beside the setup
-- state, the Remote item Record Mode (see ADR 0024 of the Launchnik
-- repository)
-- the length is under one bar, so that nothing can be recorded and a press
-- does nothing
local recordInactive = 0
local recordOff = 1
local recordOn = 2
-- a track is recording, whether or not record mode is still on
local recordRecording = 3

-- the pick of a record clip counts from 0 to 2 (see recordPick)
local rowCount = 8
local recordPickCount = 3

local colourWhite = 0

-- each track has six CV outputs, A to F, numbered from 1 here; a CV mode is
-- 0 = bipolar, 1 = unipolar, 2 = pattern, and for output A also 3 =
-- Rec'n'Run, in which it emits the pattern of the clip's row, which cannot
-- be changed; a new device has output A in pattern mode and the others in
-- unipolar mode
local outputCount = 6
local cvModeBipolar = 0
local cvModeUnipolar = 1
local cvModePattern = 2
local cvModeRecNRun = 3
-- transitions: 0 = off, then A, B, C and D
local transitionOff = 0
local transitionCount = 5
local patternCount = 8
-- the pattern of an output that has no pattern and emits 0
local noPattern = -1
local valueCount = 7
-- a unipolar or bipolar value is counted in quarter steps, four to each of
-- the six steps between the seven buttons of an output: 0..24, with bipolar
-- 0 in the middle
local quarterStepCount = 4
local topValue = (valueCount - 1) * quarterStepCount
local bipolarZero = 3 * quarterStepCount
-- how many numbers the settings have without quarter steps
local stepSettingsCount = patternCount * valueCount * valueCount * transitionCount
-- how many numbers the settings have with quarter steps, but without no pattern
local quarterStepSettingsCount = stepSettingsCount * quarterStepCount * quarterStepCount

-- the value that a press of a step's button, 0..6, gives an output whose
-- value is value: the step itself, or, if that is the value's step already,
-- the value raised by a quarter step, going back to the step after three;
-- the top step stays as it is
local function pressedValue(value, step)
  local stepValue = step * quarterStepCount
  if math.floor(value / quarterStepCount) ~= step or stepValue >= topValue then
    return stepValue
  end
  return stepValue + (value - stepValue + 1) % quarterStepCount
end

-- the four settings of a CV output as one number, as Launchnik keeps them
-- (see its ADRs 0008, 0010 and 0012): the pattern, plus 8 times the step of
-- the unipolar value, plus 56 times the step of the bipolar value, plus 392
-- times the transition, plus 1960 times the quarter steps of the unipolar
-- value, plus 7840 times those of the bipolar value, plus 31360 if there is
-- no pattern
local function packOutputSettings(pattern, unipolar, bipolar, transition)
  local none = pattern == noPattern
  local steps = (none and 0 or pattern) + patternCount * (math.floor(unipolar / quarterStepCount) + valueCount * (math.floor(bipolar / quarterStepCount) + valueCount * transition))
  local quarterSteps = unipolar % quarterStepCount + quarterStepCount * (bipolar % quarterStepCount)
  return steps + stepSettingsCount * quarterSteps + (none and quarterStepSettingsCount or 0)
end

-- whether there is a clip, fill-in, landing, intro or outro, its colour, its
-- one-bar pattern and whether it has been set up before as one number, as
-- Launchnik keeps them (see its ADR 0008): 1 if it is there, plus 2 times
-- the colour, plus 28 if one-bar pattern is on, plus 56 if it has been set
-- up
local function packSwitches(present, colour, oneBarPattern, setUp)
  return (present and 1 or 0) + 2 * colour + (oneBarPattern and 28 or 0) + (setUp and 56 or 0)
end

-- the other way round: present, colour, oneBarPattern, setUp
local function unpackSwitches(packed)
  return packed % 2 == 1, math.floor(packed / 2) % 14, math.floor(packed / 28) % 2 == 1, packed >= 56
end

-- the other way round: pattern, unipolar, bipolar, transition
local function unpackOutputSettings(packed)
  local none = packed >= quarterStepSettingsCount
  packed = packed % quarterStepSettingsCount
  local quarterSteps = math.floor(packed / stepSettingsCount)
  packed = packed % stepSettingsCount
  local pattern = none and noPattern or packed % patternCount
  packed = math.floor(packed / patternCount)
  local unipolar = packed % valueCount * quarterStepCount + quarterSteps % quarterStepCount
  packed = math.floor(packed / valueCount)
  local bipolar = packed % valueCount * quarterStepCount + math.floor(quarterSteps / quarterStepCount)
  -- the top step cannot be raised
  return pattern, math.min(unipolar, topValue), math.min(bipolar, topValue), math.floor(packed / valueCount)
end

-- where the controls of clip editing sit on the grid: the colours fill the
-- first seven tracks of rows 1 and 2, and rows 3 to 8 stand for the CV outputs
-- A to F, with the transition in the last track
local toggle = { track = 8, row = 1 }
local firstColourRow = 1
local coloursPerRow = 7
local firstOutputRow = 3
local transitionTrack = 8
-- in fill-in editing, landing editing, intro editing and outro editing only,
-- the one-bar pattern switch
-- sits in the last track of the second colour row
local oneBarPattern = { track = 8, row = 2 }

local function defaultCVMode(output)
  return output == 1 and cvModePattern or cvModeUnipolar
end

-- what a press in clip editing, fill-in editing, landing editing, intro
-- editing or outro editing needs to know of the settings being edited: whether there are any, the CV modes of the picked
-- launch button's track and the transitions, by output; with present alone,
-- the CV modes of a new device and every transition off; oneBarPattern says
-- of a fill-in, a landing, an intro or an outro whether one-bar pattern is on;
-- values holds the colour, whether a fill-in, landing, intro or outro has
-- been set up before, and the other settings by output, { colour = ...,
-- setUp = ..., patterns = {}, unipolar = {}, bipolar = {} }, which a press
-- keeps, since the switches are one item, and all four settings of an output
-- another; without it, white, never set up, pattern 1 and unipolar and
-- bipolar 0
local function edited(present, cvModes, transitions, oneBarPattern, values)
  local result = { present = present, colour = values and values.colour or colourWhite, setUp = values and values.setUp or false, cvModes = {}, transitions = {}, patterns = {}, unipolar = {}, bipolar = {}, oneBarPattern = oneBarPattern or false }
  for output = 1, outputCount do
    result.cvModes[output] = cvModes and cvModes[output] or defaultCVMode(output)
    result.transitions[output] = transitions and transitions[output] or transitionOff
    result.patterns[output] = values and values.patterns[output] or 0
    result.unipolar[output] = values and values.unipolar[output] or 0
    result.bipolar[output] = values and values.bipolar[output] or bipolarZero
  end
  return result
end

-- what a press changes among the colours and the CV outputs of the settings
-- being edited, the clip's or, with prefix "fillin", "landing", "intro" or
-- "outro", the fill-in's, the landing's, the intro's or the outro's, which
-- must be there; nil if nothing
local function editSetting(prefix, picked, track, row, settings)
  local isColourRow = row == firstColourRow or row == firstColourRow + 1
  if isColourRow and track <= coloursPerRow then
    local colour = (row - firstColourRow) * coloursPerRow + track - 1
    return { kind = prefix .. "switches", index = picked, value = packSwitches(settings.present, colour, settings.oneBarPattern, settings.setUp) }
  end
  if prefix ~= "" and track == oneBarPattern.track and row == oneBarPattern.row then
    return { kind = prefix .. "switches", index = picked, value = packSwitches(settings.present, settings.colour, not settings.oneBarPattern, settings.setUp) }
  end
  local output = row - firstOutputRow + 1
  if output < 1 or output > outputCount or track < 1 or track > 8 then
    return nil
  end
  -- a press changes one of the output's settings and keeps the others
  local pattern, unipolar, bipolar, transition = settings.patterns[output], settings.unipolar[output], settings.bipolar[output], settings.transitions[output]
  local cvMode = settings.cvModes[output]
  -- in Rec'n'Run mode the pattern is the row's and cannot be changed
  if cvMode == cvModeRecNRun then
    return nil
  end
  -- clicking the pattern chosen leaves the output with no pattern
  if cvMode == cvModePattern then
    pattern = pattern == track - 1 and noPattern or track - 1
  -- the transition button goes round from off through A to D
  elseif track == transitionTrack then
    transition = (transition + 1) % transitionCount
  -- the button of another step sets that step; the button of the value's
  -- own step raises it by a quarter step
  elseif cvMode == cvModeUnipolar then
    unipolar = pressedValue(unipolar, track - 1)
  else
    bipolar = pressedValue(bipolar, track - 1)
  end
  return { kind = prefix .. "output", index = picked, output = output, value = packOutputSettings(pattern, unipolar, bipolar, transition) }
end

local function buttonIndex(track, row)
  return (track - 1) * 8 + (row - 1)
end

local function isClipEditing(setup)
  return setup >= setupFirstClipEditing and setup < setupFirstFillInEditing
end

local function isFillInEditing(setup)
  return setup >= setupFirstFillInEditing and setup < setupFirstLandingEditing
end

local function isLandingEditing(setup)
  return setup >= setupFirstLandingEditing and setup < setupFirstIntroEditing
end

local function isIntroEditing(setup)
  return setup >= setupFirstIntroEditing and setup < setupFirstOutroEditing
end

local function isOutroEditing(setup)
  return setup >= setupFirstOutroEditing and setup < setupClearMode
end

-- whether a setup state is clear mode, with or without patterns
local function isClearMode(setup)
  return setup == setupClearMode or setup == setupClearModeWithPatterns
end

-- whether a setup state is one of duplicate mode: source picking or
-- destination picking, with or without patterns
local function isDuplicateMode(setup)
  return (setup >= setupSourcePicking and setup < setupQuantiseMode) or (setup >= setupSourcePickingWithPatterns and setup < setupCount)
end

-- whether a setup state is clear mode, duplicate mode or quantise mode, in
-- which the scene buttons stand for the scenes there is something to do with
local function actsOnScenes(setup)
  return isClearMode(setup) or isDuplicateMode(setup) or setup == setupQuantiseMode
end

-- whether a setup state is source picking, with or without patterns
local function isSourcePicking(setup)
  return setup == setupSourcePicking or setup == setupSourcePickingWithPatterns
end

-- whether a setup state is clear mode or duplicate mode with patterns
local function withPatterns(setup)
  return setup >= setupClearModeWithPatterns and setup < setupCount
end

-- the index of the launch button that is the source in destination picking,
-- or nil if there is none
local function sourceButton(setup)
  if setup >= setupFirstClipDestinationPicking and setup < setupFirstSceneDestinationPicking then
    return setup - setupFirstClipDestinationPicking
  end
  if setup >= setupFirstClipDestinationPickingWithPatterns and setup < setupFirstSceneDestinationPickingWithPatterns then
    return setup - setupFirstClipDestinationPickingWithPatterns
  end
  return nil
end

-- the scene that is the source in destination picking, or nil if there is
-- none
local function sourceScene(setup)
  if setup >= setupFirstSceneDestinationPicking and setup < setupQuantiseMode then
    return setup - setupFirstSceneDestinationPicking + 1
  end
  if setup >= setupFirstSceneDestinationPickingWithPatterns and setup < setupCount then
    return setup - setupFirstSceneDestinationPickingWithPatterns + 1
  end
  return nil
end

-- the index of the launch button being edited in clip editing, fill-in
-- editing, landing editing, intro editing or outro editing, or nil in launch
-- mode, clip picking, clear mode and duplicate mode; the editing steps follow
-- one another, each with every launch button in turn
local function pickedButton(setup)
  if setup >= setupFirstClipEditing and setup < setupClearMode then
    return (setup - setupFirstClipEditing) % 64
  end
  return nil
end

-- pressedHoldsClip says whether the pressed launch button holds a clip;
-- pickedClip, made by edited(), describes the clip being edited and only
-- matters in clip editing; returns nil if the press changes nothing, as in
-- fill-in editing and landing editing, which fillInEditingLaunchButton and
-- landingEditingLaunchButton handle
local function launchButton(setup, track, row, pressedHoldsClip, pickedClip)
  if setup == setupLaunchMode then
    -- an empty launch button stands in for the stop button
    return { kind = "selection", track = track, value = pressedHoldsClip and row or selectionStop }
  end
  if setup == setupClipPicking then
    return { kind = "setup", value = setupFirstClipEditing + buttonIndex(track, row) }
  end

  if not isClipEditing(setup) then
    return nil
  end

  local picked = pickedButton(setup)
  if track == toggle.track and row == toggle.row then
    return { kind = "switches", index = picked, value = packSwitches(not pickedClip.present, pickedClip.colour, false, false) }
  end
  -- the colour and CV controls are not there without a clip
  if not pickedClip.present then
    return nil
  end
  return editSetting("", picked, track, row, pickedClip)
end

-- a press of a launch button in fill-in editing or landing editing, with
-- prefix "fillin" or "landing", where the grid stands for the fill-in or the
-- landing of the picked launch button as it stands for its clip in clip
-- editing; settings, made by edited(), describes the fill-in or landing,
-- clipValues the values of its clip by output, { patterns = {}, unipolar =
-- {}, bipolar = {} }, which one that has never been set up starts as a copy
-- of, with every transition off and one-bar pattern on, in white; returns a
-- list of changes
local function editOverlay(prefix, setup, track, row, settings, clipValues)
  local picked = pickedButton(setup)
  if track == toggle.track and row == toggle.row then
    -- switched off and on again, it keeps its settings, like a clip
    if settings.present or settings.setUp then
      return { { kind = prefix .. "switches", index = picked, value = packSwitches(not settings.present, settings.colour, settings.oneBarPattern, true) } }
    end
    -- the first time, it starts as a copy of its clip, with one-bar pattern on,
    -- which is what a fill-in, landing, intro or outro is mostly wanted for
    local changes = {
      { kind = prefix .. "switches", index = picked, value = packSwitches(true, colourWhite, true, true) },
    }
    for output = 1, outputCount do
      local value = packOutputSettings(clipValues.patterns[output], clipValues.unipolar[output], clipValues.bipolar[output], transitionOff)
      table.insert(changes, { kind = prefix .. "output", index = picked, output = output, value = value })
    end
    return changes
  end
  -- the colour and CV controls are not there without a fill-in or landing
  if not settings.present then
    return {}
  end
  local change = editSetting(prefix, picked, track, row, settings)
  return change and { change } or {}
end

-- a press of a launch button in fill-in editing; returns a list of changes,
-- empty outside fill-in editing
local function fillInEditingLaunchButton(setup, track, row, fillIn, clipValues)
  if not isFillInEditing(setup) then
    return {}
  end
  return editOverlay("fillin", setup, track, row, fillIn, clipValues)
end

-- the same in landing editing, for the landing
local function landingEditingLaunchButton(setup, track, row, landing, clipValues)
  if not isLandingEditing(setup) then
    return {}
  end
  return editOverlay("landing", setup, track, row, landing, clipValues)
end

-- the same in intro editing, for the intro
local function introEditingLaunchButton(setup, track, row, intro, clipValues)
  if not isIntroEditing(setup) then
    return {}
  end
  return editOverlay("intro", setup, track, row, intro, clipValues)
end

-- the same in outro editing, for the outro
local function outroEditingLaunchButton(setup, track, row, outro, clipValues)
  if not isOutroEditing(setup) then
    return {}
  end
  return editOverlay("outro", setup, track, row, outro, clipValues)
end

-- the duplicate item, which every duplicate writes so that Launchnik can
-- tell Rec'n'Run to copy patterns (see CLauncher::SetDuplicate): 0 for none,
-- otherwise 1 + 651 times a count, 0..2, that each duplicate moves on by
-- one, from 0 after none, plus 64 times the track of a launch button that
-- was copied (0..7), or 8 for a scene, plus 8 times the source's row (0..7),
-- plus the destination's (0..7); undo takes the count back, which Launchnik
-- ignores; above those 576 pairs lie the quantises of quantise mode, 576
-- plus 8 times the track (0..7), or 8 for a scene, plus the row (0..7) (see
-- ADR 0018 of the Launchnik repository), and above those 648 lies 648
-- itself, a double-tap on the clear button, which tells Launchnik to send
-- the undo message (see ADR 0020 of the Launchnik repository); above that,
-- 649 and 650, a press of the record button or the quantise button that
-- could not do what it does, which tells Launchnik to show an alert box (see
-- ADR 0021 of the Launchnik repository); and 651, a double-tap on the
-- quantise button, which tells Launchnik to send the bake message (see ADR
-- 0022 of the Launchnik repository); above that, from 652, the duplicates
-- and clears with patterns, laid out as those from 0, and 1228, 1229 and
-- 1230, a pick refused for want of a Rec'n'Run pattern in quantise mode, and
-- in clear mode and duplicate mode with patterns (see ADR 0023 of the
-- Launchnik repository)
local quantiseFirst = 9 * 64
local undoPair = quantiseFirst + 9 * 8
local refusedRecordPair = undoPair + 1
local refusedQuantisePair = refusedRecordPair + 1
local bakePair = refusedQuantisePair + 1
local withPatternsFirst = bakePair + 1
local refusedQuantisePatternPair = withPatternsFirst + quantiseFirst
local refusedClearPatternPair = refusedQuantisePatternPair + 1
local refusedDuplicatePatternPair = refusedClearPatternPair + 1
local duplicatePairCount = refusedDuplicatePatternPair + 1
local duplicateCounts = 3
local duplicateMax = duplicateCounts * duplicatePairCount
local function withNextCount(pair, current)
  local count = 0
  if current >= 1 and current <= duplicateMax then
    count = (math.floor((current - 1) / duplicatePairCount) + 1) % duplicateCounts
  end
  return 1 + count * duplicatePairCount + pair
end

local function duplicateItem(target, sourceRow, destinationRow, current, patterns)
  local first = patterns and withPatternsFirst or 0
  return withNextCount(first + target * 64 + (sourceRow - 1) * 8 + (destinationRow - 1), current)
end

-- the duplicate item that copying the launch button of track in sourceRow
-- onto the one in destinationRow writes, and copying the scene sourceScene
-- onto destinationScene, while the item holds current; with patterns if
-- patterns is true
local function duplicateOfButton(track, sourceRow, destinationRow, current, patterns)
  return duplicateItem(track - 1, sourceRow, destinationRow, current, patterns)
end

local function duplicateOfScene(sourceScene, destinationScene, current, patterns)
  return duplicateItem(8, sourceScene, destinationScene, current, patterns)
end

-- the duplicate item that clearing the launch button of track in row writes,
-- and clearing the scene, while the item holds current: the row as both the
-- source's and the destination's, which no duplicate can be (see ADR 0017 of
-- the Launchnik repository)
local function clearOfButton(track, row, current, patterns)
  return duplicateItem(track - 1, row, row, current, patterns)
end

local function clearOfScene(scene, current, patterns)
  return duplicateItem(8, scene, scene, current, patterns)
end

-- the duplicate item that quantising the launch button of track in row
-- writes, and quantising the scene, while the item holds current
local function quantiseOfButton(track, row, current)
  return withNextCount(quantiseFirst + (track - 1) * 8 + (row - 1), current)
end

local function quantiseOfScene(scene, current)
  return withNextCount(quantiseFirst + 8 * 8 + (scene - 1), current)
end

-- the duplicate item that a double-tap on the clear button writes while the
-- item holds current
local function undoOf(current)
  return withNextCount(undoPair, current)
end

-- the duplicate item that a refused press of the record button, or of the
-- quantise button, writes while the item holds current
local function refusedRecordOf(current)
  return withNextCount(refusedRecordPair, current)
end

local function refusedQuantiseOf(current)
  return withNextCount(refusedQuantisePair, current)
end

-- the duplicate item that a pick refused for want of a Rec'n'Run pattern
-- writes while the item holds current: in quantise mode, and in clear mode
-- and duplicate mode with patterns
local function refusedQuantisePatternOf(current)
  return withNextCount(refusedQuantisePatternPair, current)
end

local function refusedClearPatternOf(current)
  return withNextCount(refusedClearPatternPair, current)
end

local function refusedDuplicatePatternOf(current)
  return withNextCount(refusedDuplicatePatternPair, current)
end

-- the duplicate item that a double-tap on the quantise button writes while
-- the item holds current
local function bakeOf(current)
  return withNextCount(bakePair, current)
end

-- the Rec'n'Run pattern of a clip in row, whose track's output A is in
-- cvMode and which holds pattern for it (0..7 or noPattern): its row in
-- Rec'n'Run mode, its pattern, 1..8, in pattern mode, and 0 for none, with
-- no pattern or in another CV mode; quantising, baking, and clearing and
-- duplicating with patterns act on it
local function recNRunPattern(cvMode, row, pattern)
  if cvMode == cvModeRecNRun then
    return row
  end
  if cvMode == cvModePattern and pattern ~= nil and pattern >= 0 and pattern < patternCount then
    return pattern + 1
  end
  return 0
end

-- whether quantise mode can pick a launch button: its track is live, isLive,
-- it holds a clip, and the clip has a Rec'n'Run pattern
local function canQuantise(isLive, holdsClip, cvMode, row, pattern)
  return isLive == true and holdsClip == true and recNRunPattern(cvMode, row, pattern) ~= 0
end

-- a press of a launch button in quantise mode, if it can be quantised (see
-- canQuantise), writes the duplicate item, which holds currentDuplicate, with
-- the quantise, so that its track sends the quantise message, and returns to
-- launch mode; a clip of a live track without a Rec'n'Run pattern writes a
-- refused quantise instead, so that Launchnik shows an alert box; any other
-- launch button does nothing; returns a list of changes, empty outside
-- quantise mode
local function quantiseModeLaunchButton(setup, track, row, isLive, holdsClip, cvMode, pattern, currentDuplicate)
  if setup ~= setupQuantiseMode or not isLive or not holdsClip then
    return {}
  end
  if not canQuantise(isLive, holdsClip, cvMode, row, pattern) then
    return { { kind = "duplicate", value = refusedQuantisePatternOf(currentDuplicate) } }
  end
  return {
    { kind = "duplicate", value = quantiseOfButton(track, row, currentDuplicate) },
    { kind = "setup", value = setupLaunchMode },
  }
end

-- the same for a scene button, if a launch button of its scene can be
-- quantised, quantisable: every such launch button of the scene at once; if
-- none can, but one of a live track holds a clip, holdsLiveClip, a refused
-- quantise
local function quantiseModeSceneButton(setup, scene, quantisable, holdsLiveClip, currentDuplicate)
  if setup ~= setupQuantiseMode then
    return {}
  end
  if not quantisable then
    if holdsLiveClip then
      return { { kind = "duplicate", value = refusedQuantisePatternOf(currentDuplicate) } }
    end
    return {}
  end
  return {
    { kind = "duplicate", value = quantiseOfScene(scene, currentDuplicate) },
    { kind = "setup", value = setupLaunchMode },
  }
end

-- a press of a launch button in clear mode empties it, if it holds a clip, as
-- SET/CLEAR does in clip editing, keeping its colour, pressedColour, writes
-- the duplicate item, which holds currentDuplicate, with the clear, so that a
-- track in Rec'n'Run mode, or with patterns in pattern mode, sends the clear
-- message, and returns to launch mode; with patterns, a clip without a
-- Rec'n'Run pattern (its track's output A is in cvMode, and it holds pattern
-- for it) is not cleared: the press writes a refused clear instead, so that
-- Launchnik shows an alert box, and clear mode stays; returns a list of
-- changes, empty outside clear mode
local function clearModeLaunchButton(setup, track, row, pressedHoldsClip, pressedColour, cvMode, pattern, currentDuplicate)
  if not isClearMode(setup) then
    return {}
  end
  local patterns = withPatterns(setup)
  if pressedHoldsClip and patterns and recNRunPattern(cvMode, row, pattern) == 0 then
    return { { kind = "duplicate", value = refusedClearPatternOf(currentDuplicate) } }
  end
  local changes = {}
  if pressedHoldsClip then
    table.insert(changes, { kind = "switches", index = buttonIndex(track, row), value = packSwitches(false, pressedColour, false, false) })
    table.insert(changes, { kind = "duplicate", value = clearOfButton(track, row, currentDuplicate, patterns) })
  end
  table.insert(changes, { kind = "setup", value = setupLaunchMode })
  return changes
end

-- the record item of a track that a pick of the launch button in row, 1..8,
-- writes while it holds current: the row, plus 8 times a count from 0 to 2
-- that every pick moves on, so that picking the same launch button again is a
-- change, and undoing a pick is not taken for one
local function recordPick(row, current)
  local count = 0
  if current > 0 then
    count = (math.floor((current - 1) / rowCount) + 1) % recordPickCount
  end
  return row + rowCount * count
end

-- whether a launch button on track may be the destination of the launch
-- button index source, whose track's output A is in sourceCVMode: in
-- Rec'n'Run mode, and with patterns in pattern mode, only a launch button of
-- the same track may
local function canDuplicateOnto(source, sourceCVMode, track, patterns)
  local keptToTrack = sourceCVMode == cvModeRecNRun or (patterns == true and sourceCVMode == cvModePattern)
  return not keptToTrack or math.floor(source / 8) + 1 == track
end

-- a press of a launch button in launch mode on a track that records what is
-- launched on it, records: record mode is on, the length is a bar or more and
-- the track is live. It launches the clip, turns an empty launch button on
-- with a new clip in its colour, as SET/CLEAR does, and arms it, writing the
-- record item of its track, which holds currentPick; pressed is the clip of
-- the launch button pressed, as edited makes it. A new clip plays the pattern
-- of its row on each CV output in pattern mode, so that what is recorded into
-- it goes to a pattern of its own; its other settings are kept. Letting go of
-- the button lets go of the relaunch press, as after any launch. Returns a
-- list of changes, empty outside launch mode or on a track that does not
-- record
local function recordLaunchButton(setup, records, track, row, pressed, currentPick)
  if setup ~= setupLaunchMode or not records then
    return {}
  end
  local index = buttonIndex(track, row)
  local changes = {}
  if not pressed.present then
    table.insert(changes, { kind = "switches", index = index, value = packSwitches(true, pressed.colour, false, false) })
    for output = 1, outputCount do
      if pressed.cvModes[output] == cvModePattern then
        local value = packOutputSettings(row - 1, pressed.unipolar[output], pressed.bipolar[output], pressed.transitions[output])
        table.insert(changes, { kind = "output", index = index, output = output, value = value })
      end
    end
  end
  table.insert(changes, { kind = "selection", track = track, value = row })
  table.insert(changes, { kind = "relaunch", track = track, value = 1 })
  table.insert(changes, { kind = "record", track = track, value = recordPick(row, currentPick) })
  return changes
end

-- a press of the record button switches record mode, isOn, on or off, whatever
-- the setup state is; while no track is live, switching it on also writes the
-- duplicate item, which holds currentDuplicate, with a refused record, so that
-- Launchnik shows an alert box; returns a list of changes, empty while the
-- length is under one bar, which the record state says
local function recordButton(isOn, recordState, isAnyTrackLive, currentDuplicate)
  if recordState == recordInactive then
    return {}
  end
  local changes = { { kind = "recordmode", value = isOn and 0 or 1 } }
  if not isOn and not isAnyTrackLive then
    table.insert(changes, { kind = "duplicate", value = refusedRecordOf(currentDuplicate) })
  end
  return changes
end

-- the kinds of change for the settings of a clip, a fill-in, a landing, an
-- intro and an outro, by the field of the settings they come from
local settingsPrefixes = { clip = "", fillIn = "fillin", landing = "landing", intro = "intro", outro = "outro" }

-- what makes a launch button, destination, exactly like source, which holds
-- for each of clip, fillIn, landing, intro and outro: present, colour, and
-- patterns, unipolar, bipolar and transitions by output; of all but clip also
-- oneBarPattern; with rowPattern, the clip plays the pattern of its own row
-- on output A; returns a list of changes
local function copyButton(source, destination, rowPattern)
  local changes = {}
  for _, field in ipairs({ "clip", "fillIn", "landing", "intro", "outro" }) do
    local prefix = settingsPrefixes[field]
    local settings = source[field]
    local oneBar = prefix ~= "" and settings.oneBarPattern
    local setUp = prefix ~= "" and settings.setUp
    table.insert(changes, { kind = prefix .. "switches", index = destination, value = packSwitches(settings.present, settings.colour, oneBar, setUp) })
    for output = 1, outputCount do
      local pattern = settings.patterns[output]
      if rowPattern and field == "clip" and output == 1 then
        pattern = destination % 8
      end
      local value = packOutputSettings(pattern, settings.unipolar[output], settings.bipolar[output], settings.transitions[output])
      table.insert(changes, { kind = prefix .. "output", index = destination, output = output, value = value })
    end
  end
  return changes
end

-- whether a duplicate, with patterns if patterns is true, gives the copy of
-- source, whose track's output A is in sourceCVMode, the pattern of its own
-- row on output A, the one Rec'n'Run copies the source's pattern onto: with
-- patterns in pattern mode, if the source holds a clip with a pattern
local function copiesRowPattern(patterns, sourceCVMode, source)
  local pattern = source.clip.patterns[1]
  return patterns == true and sourceCVMode == cvModePattern and source.clip.present == true and pattern ~= nil and pattern >= 0
end

-- a press of a launch button in duplicate mode: in source picking it picks
-- the launch button as the source, if it holds a clip; source and
-- sourceCVMode are then the pressed launch button and its track's output A;
-- with patterns, a clip without a Rec'n'Run pattern writes a refused
-- duplicate instead, so that Launchnik shows an alert box; in destination
-- picking for a launch button it makes the pressed one exactly like the
-- source, source, as copyButton describes it, writes the duplicate item,
-- which holds currentDuplicate, and returns to launch mode; a press of the
-- source itself does nothing, nor does a press on another track while output
-- A of the source's track, sourceCVMode, is in Rec'n'Run mode, or with
-- patterns in pattern mode, nor a press with a scene as the source or
-- outside duplicate mode; with patterns in pattern mode the copy plays the
-- pattern of its own row on output A; returns a list of changes
local function duplicateModeLaunchButton(setup, track, row, pressedHoldsClip, source, sourceCVMode, currentDuplicate)
  local patterns = withPatterns(setup)
  if isSourcePicking(setup) then
    if pressedHoldsClip and patterns and recNRunPattern(sourceCVMode, row, source.clip.patterns[1]) == 0 then
      return { { kind = "duplicate", value = refusedDuplicatePatternOf(currentDuplicate) } }
    end
    if pressedHoldsClip then
      local first = patterns and setupFirstClipDestinationPickingWithPatterns or setupFirstClipDestinationPicking
      return { { kind = "setup", value = first + buttonIndex(track, row) } }
    end
    return {}
  end
  local sourceIndex = sourceButton(setup)
  local pressed = buttonIndex(track, row)
  if sourceIndex == nil or pressed == sourceIndex or not canDuplicateOnto(sourceIndex, sourceCVMode, track, patterns) then
    return {}
  end
  local changes = copyButton(source, pressed, copiesRowPattern(patterns, sourceCVMode, source))
  table.insert(changes, { kind = "duplicate", value = duplicateOfButton(track, sourceIndex % 8 + 1, row, currentDuplicate, patterns) })
  table.insert(changes, { kind = "setup", value = setupLaunchMode })
  return changes
end

-- a press of a scene button in duplicate mode: in source picking it picks the
-- scene as the source, if it holds a clip; in destination picking for a scene
-- it makes every launch button of the pressed scene exactly like the one of
-- the same track in the source scene, sources by track, 1..8, empty ones
-- included, writes the duplicate item, which holds currentDuplicate, and
-- returns to launch mode; a press of the source itself does
-- nothing, as does a press with a launch button as the source or outside
-- duplicate mode; with patterns, the copies on tracks whose output A, by
-- track in cvModes, is in pattern mode play the pattern of their own row
-- there; returns a list of changes
local function duplicateModeSceneButton(setup, scene, sceneHoldsClip, sources, currentDuplicate, cvModes)
  local patterns = withPatterns(setup)
  if isSourcePicking(setup) then
    if sceneHoldsClip then
      local first = patterns and setupFirstSceneDestinationPickingWithPatterns or setupFirstSceneDestinationPicking
      return { { kind = "setup", value = first + scene - 1 } }
    end
    return {}
  end
  local source = sourceScene(setup)
  if source == nil or scene == source then
    return {}
  end
  local changes = {}
  for track = 1, 8 do
    local rowPattern = cvModes ~= nil and copiesRowPattern(patterns, cvModes[track], sources[track])
    for _, change in ipairs(copyButton(sources[track], buttonIndex(track, scene), rowPattern)) do
      table.insert(changes, change)
    end
  end
  table.insert(changes, { kind = "duplicate", value = duplicateOfScene(source, scene, currentDuplicate, patterns) })
  table.insert(changes, { kind = "setup", value = setupLaunchMode })
  return changes
end

-- holding down a launch button and letting it go, or a scene button for each
-- track: in launch mode a press holds the track's relaunch press down as well
-- as choosing the selection; whether it relaunches is up to Launchnik;
-- elsewhere a press changes nothing, so returns nil; letting go is always
-- passed on
local function relaunchButton(setup, track, pressed)
  if track < 1 or track > 8 or (pressed and setup ~= setupLaunchMode) then
    return nil
  end
  return { kind = "relaunch", track = track, value = pressed and 1 or 0 }
end

-- a show press: a press of a pad with the surface's Shift button held. In
-- launch mode, on a launch button that holds a clip, it makes that clip the
-- shown clip of Launchnik's big display and launches nothing; anywhere else
-- it changes nothing, so returns nil. It is held down like a relaunch press,
-- as the number of the launch button from 1; letting go is always passed on
local function showButton(setup, track, row, pressedHoldsClip, pressed)
  if not pressed then
    return { kind = "show", value = 0 }
  end
  if setup ~= setupLaunchMode or not pressedHoldsClip or track < 1 or track > 8 or row < 1 or row > 8 then
    return nil
  end
  return { kind = "show", value = buttonIndex(track, row) + 1 }
end

local function stopButton(track)
  return { kind = "selection", track = track, value = selectionStop }
end

-- holding down a function button and letting it go: in stop function a press
-- chooses stop and letting go does nothing; in mute and solo function the
-- button is held down, as the mute or solo button of its track, for as long as
-- it is, and whether a press mutes or solos is up to Launchnik; trackHasClips
-- says whether the track holds any clip: without one, a press does nothing;
-- letting go is always passed on, so that a button that is held down can be
-- let go of; in live function a press switches the track live or not,
-- isLive saying which it is, also without clips, and letting go does
-- nothing; returns nil if nothing changes
local function functionButton(func, track, trackHasClips, pressed, isLive)
  if track < 1 or track > 8 then
    return nil
  end
  if func == functionLive then
    if pressed then
      return { kind = "live", track = track, value = isLive and 0 or 1 }
    end
    return nil
  end
  if pressed and not trackHasClips then
    return nil
  end
  if func == functionMute then
    return { kind = "mute", track = track, value = pressed and 1 or 0 }
  end
  if func == functionSolo then
    return { kind = "solo", track = track, value = pressed and 1 or 0 }
  end
  if pressed then
    return stopButton(track)
  end
  return nil
end

-- a press of the function select button of function button (stop, mute or
-- solo, or live on a surface with a function select button for it, the
-- Launchpad MK2) while current is chosen: chooses its function, or live if
-- that is chosen already
local function functionSelectButton(current, button)
  if button < 0 or button > functionLive then
    return nil
  end
  return { kind = "function", value = button == current and functionLive or button }
end

-- the function that follows each one as the function cycle button steps
-- through them, in the order of its caption on the Launchpad Mini [MK3],
-- Stop Solo Mute, and then live
local nextFunctions = {
  [functionStop] = functionSolo,
  [functionSolo] = functionMute,
  [functionMute] = functionLive,
  [functionLive] = functionStop,
}

-- a press of the function cycle button, on a surface with one button for all
-- of the functions (the Launchpad Mini [MK3]), while current is chosen:
-- chooses the function that follows it
local function functionCycleButton(current)
  return { kind = "function", value = nextFunctions[current] or functionStop }
end

-- in launch mode, a scene button means what the eight launch buttons of its
-- scene mean, track by track: the selections, then the relaunch presses; in clip picking it chooses the length of the
-- switch interval it stands for, immediate at the bottom and sixteen bars at
-- the top, and returns to launch mode; in clear mode it empties every launch
-- button of its scene that holds a clip, writes the duplicate item, which
-- holds currentDuplicate, with the clear, if it held any, and returns to
-- launch mode; in clip
-- editing it does nothing, and in duplicate mode nothing here, see
-- duplicateModeSceneButton (see
-- ADR 0004 of the Launchnik repository); holdsClip says of each track, 1..8,
-- whether its launch button in the scene holds a clip, and colours its clip's
-- colour, which clearing keeps; returns a list of changes
local function sceneButton(setup, scene, holdsClip, colours, currentDuplicate)
  local changes = {}
  if setup == setupClipPicking then
    return {
      { kind = "length", value = 8 - scene },
      { kind = "setup", value = setupLaunchMode },
    }
  end
  if isClearMode(setup) then
    for track = 1, 8 do
      if holdsClip[track] then
        table.insert(changes, { kind = "switches", index = buttonIndex(track, scene), value = packSwitches(false, colours[track], false, false) })
      end
    end
    if #changes > 0 then
      table.insert(changes, { kind = "duplicate", value = clearOfScene(scene, currentDuplicate, withPatterns(setup)) })
    end
    table.insert(changes, { kind = "setup", value = setupLaunchMode })
    return changes
  end
  if setup ~= setupLaunchMode then
    return changes
  end
  for track = 1, 8 do
    table.insert(changes, launchButton(setup, track, scene, holdsClip[track], edited(false)))
  end
  for track = 1, 8 do
    table.insert(changes, relaunchButton(setup, track, true))
  end
  return changes
end

-- from launch mode to clip picking, and from any step of setup mode, from
-- clear mode or from duplicate mode back to launch mode
local function setupButton(setup)
  local inSetupMode = setup ~= setupLaunchMode
  return { kind = "setup", value = inSetupMode and setupLaunchMode or setupClipPicking }
end

-- from launch mode to clear mode, with patterns if patterns is true (Shift
-- held), and back; in setup mode and duplicate mode it does nothing, so
-- returns nil
local function clearButton(setup, patterns)
  if setup == setupLaunchMode then
    return { kind = "setup", value = patterns and setupClearModeWithPatterns or setupClearMode }
  end
  if isClearMode(setup) then
    return { kind = "setup", value = setupLaunchMode }
  end
  return nil
end

-- the second tap of a double-tap on the clear button, within
-- doubleTapMilliseconds of the first: in clear mode, which the first entered,
-- back to launch mode and the duplicate item, which holds currentDuplicate,
-- that tells Launchnik to send the undo message; elsewhere what clearButton
-- does; returns a list of changes
local doubleTapMilliseconds = 400
local function clearButtonDoubleTap(setup, currentDuplicate)
  local changes = {}
  local change = clearButton(setup)
  if change then
    table.insert(changes, change)
  end
  if isClearMode(setup) then
    table.insert(changes, { kind = "duplicate", value = undoOf(currentDuplicate) })
  end
  return changes
end

-- from launch mode to quantise mode and back, and from clip picking to
-- quantise setup and back, but only while a track is live, hasLiveTrack
-- (quantise mode and quantise setup are always left); in launch mode
-- without such a track, it writes the
-- duplicate item, which holds currentDuplicate, with a refused quantise, so
-- that Launchnik shows an alert box; elsewhere it does nothing, so returns
-- nil
local function quantiseButton(setup, hasLiveTrack, currentDuplicate)
  if setup == setupQuantiseMode then
    return { kind = "setup", value = setupLaunchMode }
  end
  if setup == setupQuantiseSetup then
    return { kind = "setup", value = setupClipPicking }
  end
  if not hasLiveTrack then
    if setup == setupLaunchMode then
      return { kind = "duplicate", value = refusedQuantiseOf(currentDuplicate) }
    end
    return nil
  end
  if setup == setupLaunchMode then
    return { kind = "setup", value = setupQuantiseMode }
  end
  if setup == setupClipPicking then
    return { kind = "setup", value = setupQuantiseSetup }
  end
  return nil
end

-- the second tap of a double-tap on the quantise button, within
-- doubleTapMilliseconds of the first: in quantise mode, which the first
-- entered, back to launch mode and the duplicate item, which holds
-- currentDuplicate, that tells Launchnik to send the bake message; elsewhere
-- what quantiseButton does; returns a list of changes
local function quantiseButtonDoubleTap(setup, hasLiveTrack, currentDuplicate)
  local changes = {}
  local change = quantiseButton(setup, hasLiveTrack, currentDuplicate)
  if change then
    table.insert(changes, change)
  end
  if setup == setupQuantiseMode then
    table.insert(changes, { kind = "duplicate", value = bakeOf(currentDuplicate) })
  end
  return changes
end

-- a press of the undo button, on surfaces with a button of its own for
-- undo rather than a double-tap on the clear button (the Launchpad Pro): in
-- launch mode, the duplicate item, which holds currentDuplicate, that tells
-- Launchnik to send the undo message, while a track is live, hasLiveTrack,
-- and a refused quantise otherwise, so that Launchnik shows the same alert
-- box as for the quantise button; elsewhere it does nothing, so returns nil
local function undoButton(setup, hasLiveTrack, currentDuplicate)
  if setup ~= setupLaunchMode then
    return nil
  end
  if not hasLiveTrack then
    return { kind = "duplicate", value = refusedQuantiseOf(currentDuplicate) }
  end
  return { kind = "duplicate", value = undoOf(currentDuplicate) }
end

-- whether any track is live, given whether each is, by track
local function hasLiveTrack(live)
  for track = 1, 8 do
    if live[track] then
      return true
    end
  end
  return false
end

-- Launchnik's default quantisation and quantise setting as one number (its
-- ADR 0019): the setting (0 = OFF, 1 = ON, 2 = AUTO), plus 3 times the grid
-- (0..5 = 1/32, 1/16, 1/8, 1/4, 1/2, 1 bar), plus 18 if triplets are on, plus
-- 36 if shuffle is on, plus 72 times the shuffle amount (0..5 = 53% to 75%);
-- a new device has ON, 1/16, no triplets, shuffle off and 56%
local quantiseOff = 0
local quantiseOn = 1
local quantiseAuto = 2
local defaultQuantisation = 1 + 3 * 1 + 72 * 1
local quantisationCount = 432

local function packQuantisation(q)
  return q.setting + 3 * q.grid + (q.triplets and 18 or 0) + (q.shuffle and 36 or 0) + 72 * q.amount
end

local function unpackQuantisation(packed)
  if packed < 0 or packed >= quantisationCount then
    packed = defaultQuantisation
  end
  return {
    setting = packed % 3,
    grid = math.floor(packed / 3) % 6,
    triplets = math.floor(packed / 18) % 2 == 1,
    shuffle = math.floor(packed / 36) % 2 == 1,
    amount = math.floor(packed / 72),
  }
end

-- a press of a launch button in quantise setup, tracks counted from 1: in
-- row 1 TRIPLETS on track 1, the grids on tracks 2 to 7 and OFF/ON/AUTO on
-- track 8; in row 2 the shuffle amounts on tracks 2 to 7 and SHUFFLE on
-- track 8. OFF/ON/AUTO steps through the setting; while it is ON or AUTO a
-- grid chooses itself, TRIPLETS and SHUFFLE switch, and while shuffle is on
-- an amount chooses itself. Returns the quantisation change, or nil if the
-- press changes nothing, and outside quantise setup.
local function quantiseSetupLaunchButton(setup, track, row, current)
  if setup ~= setupQuantiseSetup then
    return nil
  end
  local q = unpackQuantisation(current)
  local before = packQuantisation(q)
  if row == 1 and track == 8 then
    q.setting = (q.setting + 1) % 3
  elseif q.setting ~= quantiseOff then
    if row == 1 and track == 1 then
      q.triplets = not q.triplets
    elseif row == 1 and track >= 2 and track <= 7 then
      q.grid = track - 2
    elseif row == 2 and track == 8 then
      q.shuffle = not q.shuffle
    elseif row == 2 and q.shuffle and track >= 2 and track <= 7 then
      q.amount = track - 2
    end
  end
  local after = packQuantisation(q)
  if after == before then
    return nil
  end
  return { kind = "quantisation", value = after }
end

-- from launch mode to duplicate mode, with patterns if patterns is true
-- (Shift held), and from either step of it back; in setup mode and clear
-- mode it does nothing, so returns nil
local function duplicateButton(setup, patterns)
  if setup == setupLaunchMode then
    return { kind = "setup", value = patterns and setupSourcePickingWithPatterns or setupSourcePicking }
  end
  if isDuplicateMode(setup) then
    return { kind = "setup", value = setupLaunchMode }
  end
  return nil
end

-- goes back one step of setup mode: from outro editing to intro editing, from
-- intro editing to landing editing, from landing editing to fill-in editing
-- and from fill-in editing to clip editing of the same launch button, from
-- clip editing to clip picking, from clip picking, from clear mode and from
-- duplicate mode to launch mode; in launch mode it does nothing, so returns
-- nil
local function backButton(setup)
  if setup == setupLaunchMode then
    return nil
  end
  if isClearMode(setup) or isDuplicateMode(setup) or setup == setupQuantiseMode then
    return { kind = "setup", value = setupLaunchMode }
  end
  if isOutroEditing(setup) then
    return { kind = "setup", value = setupFirstIntroEditing + pickedButton(setup) }
  end
  if isIntroEditing(setup) then
    return { kind = "setup", value = setupFirstLandingEditing + pickedButton(setup) }
  end
  if isLandingEditing(setup) then
    return { kind = "setup", value = setupFirstFillInEditing + pickedButton(setup) }
  end
  if isFillInEditing(setup) then
    return { kind = "setup", value = setupFirstClipEditing + pickedButton(setup) }
  end
  return { kind = "setup", value = setup == setupClipPicking and setupLaunchMode or setupClipPicking }
end

-- holding the back button, that is letting it go after keeping it down for
-- holdMilliseconds or more: from fill-in editing, landing editing, intro
-- editing and outro editing it goes straight back to clip picking, so that the
-- user can pick another launch button; anywhere else it does what backButton
-- does
local holdMilliseconds = 200

local function heldBackButton(setup)
  if isFillInEditing(setup) or isLandingEditing(setup) or isIntroEditing(setup) or isOutroEditing(setup) then
    return { kind = "setup", value = setupClipPicking }
  end
  return backButton(setup)
end

-- goes forward one step of setup mode: from clip editing to fill-in editing,
-- from fill-in editing to landing editing, from landing editing to intro
-- editing and from intro editing to outro editing of the same launch button,
-- but only if it holds a clip; anywhere else it does nothing, so returns nil
local function forwardButton(setup, pickedHoldsClip)
  if not pickedHoldsClip then
    return nil
  end
  if isClipEditing(setup) then
    return { kind = "setup", value = setupFirstFillInEditing + pickedButton(setup) }
  end
  if isFillInEditing(setup) then
    return { kind = "setup", value = setupFirstLandingEditing + pickedButton(setup) }
  end
  if isLandingEditing(setup) then
    return { kind = "setup", value = setupFirstIntroEditing + pickedButton(setup) }
  end
  if isIntroEditing(setup) then
    return { kind = "setup", value = setupFirstOutroEditing + pickedButton(setup) }
  end
  return nil
end

-- holding down the fill-in button and letting it go; whether a press triggers
-- a fill-in is up to Launchnik
local function fillInButton(pressed)
  return { kind = "fillin", value = pressed and 1 or 0 }
end

return {
  setupLaunchMode = setupLaunchMode,
  setupClipPicking = setupClipPicking,
  setupFirstClipEditing = setupFirstClipEditing,
  setupFirstFillInEditing = setupFirstFillInEditing,
  setupFirstLandingEditing = setupFirstLandingEditing,
  setupFirstIntroEditing = setupFirstIntroEditing,
  setupFirstOutroEditing = setupFirstOutroEditing,
  setupClearMode = setupClearMode,
  setupSourcePicking = setupSourcePicking,
  setupFirstClipDestinationPicking = setupFirstClipDestinationPicking,
  setupFirstSceneDestinationPicking = setupFirstSceneDestinationPicking,
  setupQuantiseMode = setupQuantiseMode,
  setupQuantiseSetup = setupQuantiseSetup,
  setupClearModeWithPatterns = setupClearModeWithPatterns,
  setupSourcePickingWithPatterns = setupSourcePickingWithPatterns,
  setupFirstClipDestinationPickingWithPatterns = setupFirstClipDestinationPickingWithPatterns,
  setupFirstSceneDestinationPickingWithPatterns = setupFirstSceneDestinationPickingWithPatterns,
  isClearMode = isClearMode,
  isSourcePicking = isSourcePicking,
  withPatterns = withPatterns,
  recNRunPattern = recNRunPattern,
  copiesRowPattern = copiesRowPattern,
  refusedQuantisePatternOf = refusedQuantisePatternOf,
  refusedClearPatternOf = refusedClearPatternOf,
  refusedDuplicatePatternOf = refusedDuplicatePatternOf,
  hasLiveTrack = hasLiveTrack,
  quantiseOff = quantiseOff,
  quantiseOn = quantiseOn,
  quantiseAuto = quantiseAuto,
  defaultQuantisation = defaultQuantisation,
  packQuantisation = packQuantisation,
  unpackQuantisation = unpackQuantisation,
  quantiseSetupLaunchButton = quantiseSetupLaunchButton,
  setupCount = setupCount,
  recordInactive = recordInactive,
  recordOff = recordOff,
  recordOn = recordOn,
  recordRecording = recordRecording,
  recordPick = recordPick,
  recordLaunchButton = recordLaunchButton,
  recordButton = recordButton,
  functionStop = functionStop,
  functionMute = functionMute,
  functionSolo = functionSolo,
  functionLive = functionLive,
  outputCount = outputCount,
  cvModeBipolar = cvModeBipolar,
  cvModeUnipolar = cvModeUnipolar,
  cvModePattern = cvModePattern,
  cvModeRecNRun = cvModeRecNRun,
  canDuplicateOnto = canDuplicateOnto,
  duplicateOfButton = duplicateOfButton,
  duplicateOfScene = duplicateOfScene,
  clearOfButton = clearOfButton,
  clearOfScene = clearOfScene,
  quantiseOfButton = quantiseOfButton,
  quantiseOfScene = quantiseOfScene,
  canQuantise = canQuantise,
  quantiseModeLaunchButton = quantiseModeLaunchButton,
  quantiseModeSceneButton = quantiseModeSceneButton,
  noPattern = noPattern,
  defaultCVMode = defaultCVMode,
  quarterStepCount = quarterStepCount,
  bipolarZero = bipolarZero,
  pressedValue = pressedValue,
  packOutputSettings = packOutputSettings,
  packSwitches = packSwitches,
  unpackSwitches = unpackSwitches,
  unpackOutputSettings = unpackOutputSettings,
  edited = edited,
  buttonIndex = buttonIndex,
  isClipEditing = isClipEditing,
  isFillInEditing = isFillInEditing,
  isLandingEditing = isLandingEditing,
  isIntroEditing = isIntroEditing,
  isOutroEditing = isOutroEditing,
  pickedButton = pickedButton,
  isDuplicateMode = isDuplicateMode,
  actsOnScenes = actsOnScenes,
  sourceButton = sourceButton,
  sourceScene = sourceScene,
  copyButton = copyButton,
  duplicateModeLaunchButton = duplicateModeLaunchButton,
  duplicateModeSceneButton = duplicateModeSceneButton,
  launchButton = launchButton,
  fillInEditingLaunchButton = fillInEditingLaunchButton,
  landingEditingLaunchButton = landingEditingLaunchButton,
  introEditingLaunchButton = introEditingLaunchButton,
  outroEditingLaunchButton = outroEditingLaunchButton,
  clearModeLaunchButton = clearModeLaunchButton,
  relaunchButton = relaunchButton,
  showButton = showButton,
  stopButton = stopButton,
  functionButton = functionButton,
  functionSelectButton = functionSelectButton,
  functionCycleButton = functionCycleButton,
  sceneButton = sceneButton,
  setupButton = setupButton,
  clearButton = clearButton,
  clearButtonDoubleTap = clearButtonDoubleTap,
  doubleTapMilliseconds = doubleTapMilliseconds,
  undoOf = undoOf,
  refusedRecordOf = refusedRecordOf,
  refusedQuantiseOf = refusedQuantiseOf,
  bakeOf = bakeOf,
  quantiseButtonDoubleTap = quantiseButtonDoubleTap,
  undoButton = undoButton,
  duplicateButton = duplicateButton,
  quantiseButton = quantiseButton,
  backButton = backButton,
  heldBackButton = heldBackButton,
  holdMilliseconds = holdMilliseconds,
  forwardButton = forwardButton,
  fillInButton = fillInButton,
}
