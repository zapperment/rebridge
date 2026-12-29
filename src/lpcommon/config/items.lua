local const = require "src.lpcommon.config.constants"

local items = {
  deviceType = { output = "text" },
  deviceName = { output = "text" },
  playButton = { input = "button", output = "value", min = 0, max = 127 },
  stopButton = { input = "button", output = "value", min = 0, max = 127 },
  -- Reason's metronome, which a surface with a button for it switches on
  -- and off
  clickButton = { input = "button", output = "value", min = 0, max = 127 },
}

-- The items of Launchnik follow, named after its Remote items. The host
-- scales an item's range onto the remotable's, so each range has to be that of
-- the remotable for the values to arrive unchanged. The launchnik entry says
-- what the item stands for; a launch button's index is 0..63, counted down
-- track 1 first.

-- 0 = launch mode, 1 = clip picking, 2..65 = clip editing, 66..129 = fill-in
-- editing, 130..193 = landing editing, 194..257 = intro editing, 258..321 =
-- outro editing, 322 = clear mode, 323 = source picking, 324..387 =
-- destination picking for a launch button and 388..395 for a scene as the
-- source, 396 = quantise mode, 397 = quantise setup, and with patterns 398 =
-- clear mode, 399 = source picking, 400..463 = destination picking for a
-- launch button and 464..471 for a scene
items.setup = { input = "value", output = "value", min = 0, max = 471, launchnik = { kind = "setup" } }

-- 1 while record mode is on, in which launching a clip on a live track records
-- into it, 0 otherwise
items.recordmode = { input = "value", output = "value", min = 0, max = 1, launchnik = { kind = "recordmode" } }
-- what Launchnik's record button shows: 0 = inactive, as the length is under
-- one bar, so that a press does nothing, 1 = record mode is off, 2 = it is
-- on, 3 = a track is recording, whether or not record mode is still on
items.recordstate = { output = "value", min = 0, max = 3, launchnik = { kind = "recordstate" } }
-- written with every duplicate, clear, quantise, undo and refused press, so
-- that Launchnik can tell Rec'n'Run to copy, erase or quantise patterns, or
-- to undo, or show an alert box (see launchnik.press.duplicateOfButton)
items.duplicate = { input = "value", output = "value", min = 0, max = 3693, launchnik = { kind = "duplicate" } }
-- the default quantisation and the quantise setting as one number, which
-- quantise setup changes (see launchnik.press.packQuantisation)
items.quantisation = { input = "value", output = "value", min = 0, max = 431, launchnik = { kind = "quantisation" } }

-- the length of the switch interval: 0 = immediate, 1 = one beat, 2 = half a
-- bar, 3..7 = 1, 2, 4, 8 and 16 bars
items.switchinterval = { input = "value", min = 0, max = 7 }

-- 1 while the fill-in button is held down, 0 once it is let go
items.fillin = { input = "value", min = 0, max = 1 }
-- 1..64 for a launch button, counted down track 1 first, while a show press
-- of it is held down, 0 once it is let go
items.show = { input = "value", min = 0, max = 64 }
-- what the function buttons do: 0 = stop, 1 = mute, 2 = solo, 3 = live
items["function"] = { input = "value", output = "value", min = 0, max = 3, launchnik = { kind = "function" } }

-- the lights of the fill-in button and the forward button, encoded like the
-- light of a launch button
items.fillinlight = { output = "value", min = 0, max = 42, launchnik = { kind = "fillinlight" } }
items.forwardlight = { output = "value", min = 0, max = 42, launchnik = { kind = "forwardlight" } }

-- the CV outputs A to F of each track, as in Launchnik's Remote items
local outputLetters = { "a", "b", "c", "d", "e", "f" }

-- the settings of a CV output of a clip, a fill-in, a landing, an intro or an
-- outro, all four in one item (see Launchnik's ADR 0008): eight patterns,
-- seven unipolar values, seven bipolar values and five transitions (off, A
-- to D), and up to three quarter steps for each of the two values (its ADR
-- 0010), and whether there is no pattern (its ADR 0012), 62720 values in all
local outputSettingsMax = 8 * 7 * 7 * 5 * 4 * 4 * 2 - 1

-- whether there is a clip, fill-in, landing, intro or outro (1), plus 2
-- times its colour (0..13), plus 28 if one-bar pattern is on, plus 56 if it
-- has been set up before, as Launchnik has them in one item (its ADR 0008);
-- a clip's one-bar pattern is always off
local switchesMax = 2 * 14 * 2 * 2 - 1

for track = 1, 8 do
  -- the CV mode of each CV output: 0 = bipolar, 1 = unipolar, 2 = pattern,
  -- and for output A 3 = Rec'n'Run; the codec only reads it, to tell what a
  -- press in clip editing or duplicate mode means
  for output, letter in ipairs(outputLetters) do
    items["track" .. track .. "cvmode" .. letter] = { output = "value", min = 0, max = output == 1 and 3 or 2, launchnik = { kind = "cvmode", track = track, output = output } }
  end

  -- the light of the track's function button, in the colour of the function:
  -- 0 = unlit, 1 = dim, 2 = vibrant, 3 = flashing; in live function 3 is
  -- flashing red, the track is recording, and 4 vibrant red, it is live
  -- while record mode is on
  items["track" .. track .. "functionlight"] = { output = "value", min = 0, max = 4, launchnik = { kind = "functionlight", track = track } }
  -- 1 while the track's mute or solo button is held down, 0 once it is let go
  items["track" .. track .. "mute"] = { input = "value", min = 0, max = 1 }
  items["track" .. track .. "solo"] = { input = "value", min = 0, max = 1 }
  -- 1 while the track is live, 0 otherwise; the codec reads it to tell what a
  -- press of the track's live button means
  items["track" .. track .. "live"] = { input = "value", output = "value", min = 0, max = 1, launchnik = { kind = "live", track = track } }
  -- 1 while a launch on the track is held down, 0 once it is let go
  items["track" .. track .. "relaunch"] = { input = "value", min = 0, max = 1 }
  -- the record clip picked on the track: 0 = none, otherwise its row, 1..8,
  -- plus 8 times a count from 0 to 2 that every pick moves on (see
  -- launchnik.press.recordPick)
  items["track" .. track .. "record"] = { input = "value", output = "value", min = 0, max = 24, launchnik = { kind = "record", track = track } }
  -- 0 stops the track, 1 to 8 select the clip in that row
  items["track" .. track .. "selection"] = { input = "value", min = 0, max = 8 }

  for row = 1, 8 do
    local clip = "track" .. track .. "clip" .. row
    local index = (track - 1) * 8 + (row - 1)
    -- 0 = unlit, then dim, vibrant and flashing for each of the 14 colours;
    -- all of them once more while the clip is queued for recording, and once
    -- more while it is being recorded into
    items[clip .. "light"] = { output = "value", min = 0, max = 3 * const.launchButtonLightCount - 1, launchnik = { kind = "light", index = index } }
    -- whether there is a clip, fill-in, landing, intro or outro, its colour
    -- and one-bar pattern, all in one item (see Launchnik's ADR 0008), for
    -- example track1clip1switches and track1clip1fillinswitches
    for _, prefix in ipairs({ "", "fillin", "landing", "intro", "outro" }) do
      items[clip .. prefix .. "switches"] = { input = "value", output = "value", min = 0, max = switchesMax, launchnik = { kind = prefix .. "switches", index = index } }
    end
    -- the settings of the CV outputs, for example track1clip1a,
    -- track1clip1fillina, track1clip1landinga, track1clip1introa and
    -- track1clip1outroa; the codec reads them all: the clip's, which a new
    -- fill-in, landing, intro or outro starts as a copy of, those being
    -- edited, which a press keeps all but one of, and everything, which a
    -- duplicate copies
    for output, letter in ipairs(outputLetters) do
      for _, prefix in ipairs({ "", "fillin", "landing", "intro", "outro" }) do
        items[clip .. prefix .. letter] = { input = "value", output = "value", min = 0, max = outputSettingsMax, launchnik = { kind = prefix .. "output", index = index, output = output } }
      end
    end
  end
end

for scene = 1, 8 do
  -- the light of the scene button: its part of the interval meter, or in clip
  -- picking the length it stands for; encoded like the light of a launch button
  items["scene" .. scene .. "light"] = { output = "value", min = 0, max = 42, launchnik = { kind = "scenelight", scene = scene } }
end

return items
