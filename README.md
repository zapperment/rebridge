# ReBridge

*Use your Novation gear with Reason as stand-alone DAW!*

The goal of this project is to allow you to use Reason rack devices without having to look at the screen, for a “DAW-less experience”.

ReBridge currently provides drivers (“Remote Codecs”) for the Launch Control XL3, the Launchpad Pro \[MK3\], the Launchpad Pro, the Launchpad Mini \[MK3\], the Launchpad X, the Launchpad Mini and the Launchpad MK2.

While the Launchpad codec is still in its early stages of development, the Launch Control codec is already quite useful.

It goes far beyond the capabilities of the Launch Control drivers for other DAWs (Ableton Live etc.) provided by Novation.

## Launch Control Features

- Everything that **can** be controlled by the LaunchControl **is** controlled — use *Page* buttons on your Launch Control to flip through pages for devices that have more parameters than encoders/faders/buttons on the LC
- Encoders, faders and buttons on the Launch Control were carefully mapped to match the layout of the device in the Reason Rack as possible (example Alligator: three rows of filter channels correspond to three rows of encoders)
- Colour coding of encoder and button LEDs were carefully assigned to provide visual cues of parameter groups (example SubTractor: OSC 1 encoders and buttons are red, OSC 2 encoders and buttons are yellow)
- Older devices where the parameters only have numerical values were carefully adjusted to have meaningful values in the Launch Control's display (example SubTractor: Oscillator waveforms are named sawtooth, square, triangle, sine instead of just 1, 2, 3, 4)
- Buttons on the Launch Control have various modes:
  — toggle to turn a parameter on or off
  - cycle to step through parameter values (e.g. SubTractor oscillator phase mode)
  - momentary to activate a parameter as long as you hold the button (e.g. Alligator manual gate triggers)
- Some devices use LEDs on buttons as indicator lights (e.g. Alligator shows currently active trigger pattern)
- For Combinator patches from the Reason Factory Sound Bank and many (albeit not all) Combinator patches from the Reason+ packs, the Launch Control's display shows the actual parameter names instead of just “Control 1” or “Switch 1”
- Press *Page* button while holding *Shift* to browse through patches
- Use *Track* buttons to cycle through Rack devices or tracks
- Use *Play* and *Record* buttons to you-guessed-what
- Hold down *Shift* and twist an encoder, move a fader or push a button to see in the display what it does without actually changing the parameter value
- Faders have “pick up” functionality to avoid value jumps; `^` and `v` symbols in the display indicate if the position of the fader on the Lauch Control is currently above or below the parameter value in the Reason rack

## Launch Control Supported Devices

### Instruments

- Reason Studios SubTractor Analog Synthesizer
- Reason Studios Algoritm FM Synthesizer
- Reason Studios Polytone Dual-Layer Synthesizer
- Synapse Audio The Legend
- Synapse Audio The Legend HZ

### Effects

- Reason Studios Alligator Filter Gate
- Reason Studios Ripley Space Delay

### Utilities

- Reason Studios Combinator

### Players

- Reason Studios Bassline Generator
- Reason Studios PolyStep Sequencer

## Getting started with the Launch Control Codec

### Prerequisites

Installation requires Node.js, at least version 24, to be installed.

Currently, the installer only works on Macs.

The Reason remote files and the Max for Live files will also work on Windows machines, but you'll have to copy them to the appropriate locations yourself.

### Installation

1. Make a copy of `.env.example` and rename it to `.env`.
1. Adjust the paths in your `.env` to match those on your machine
1. Run `yarn` to install dependencies (you may need to run `corepack enable` first if you haven't used Yarn yet)
1. Run `yarn setup` to generate files from the source code and copy them to the target locations of your Reason installation
1. In Reason, go to “Settings” -> “MIDI” 
1. Under “Remote keyboards and controllers”, click the button “Add manually”
1. Select Vendor “Novation” and model “Launch Control XL3”
1. On the dropdown menu “Input (DAW)”, select the MIDI port “LCXL3 DAW Out”
1. On the dropdown menu “Output (DAW)”, select the MIDI port “LCXL3 DAW In”

Enjoy your Launch Control!

## Disclaimer

The project maintainer is in no way associated with Novation nor Reason Studios. Company and product names are trademarks of Novation or Reason Studios. 

The project is strictly non-commercial, free to use by anyone without limitations. It comes without any warranty of any kind. The project maintainer cannot be held accountable for any problems with your music production setup that may be caused by this software. 

Please remember that the project maintainer is developing this in his free time, for his own personal use. Do not expect him to provide support – although he'll be happy to help if you ask nicely and he can find the time. 😅

## Launchpad Pro [MK3] with Launchnik

The Launchpad codec controls the [Launchnik](https://github.com/zapperment/launchnik) rack extension, and nothing else yet. While Launchnik is in its pre-release phase, the codecs work with exactly the version of Launchnik they were made and tested with, which is also their own version (see [Installing the Launchpad codecs](#installing-the-launchpad-codecs)). Where a feature below names the Launchnik version it came with, that is the version since which the codecs have it. The surface then behaves like Launchnik's front panel:

- The 8×8 pads stand for the launch buttons in the same places, show their lights in the clips' colours and do what a click on them does, in launch mode and in setup mode alike. In launch mode a pad, like a scene button, holds the track's relaunch press down while it is held, so that launching the clip that is already playing relaunches it.
- Hold *Shift* and press a pad in launch mode to see its clip in Launchnik's big display without launching it (Launchnik 1.0.0d31 or later). An empty pad and a scene button do nothing while *Shift* is held.
- The eight track buttons in the upper row beneath the pads stand for Launchnik's function buttons and light up as they do. In the live function, which a song opens with, they are the live buttons: dim cyan, or vibrant cyan while their track is live, and a press switches the track live or not (Launchnik 1.0.0d38 or later). In the stop function they are the stop buttons: dark for a track without clips, dim red while it is stopped, vibrant red while a clip plays, flashing while it is about to stop. In mute and solo function they are yellow and blue.
- The buttons Mute, Solo and Stop Clip in the lower row choose the function and show which one is chosen. Press the one that is lit to choose live, in which none of them is lit, as with a Launchpad in Ableton Live.
- *Session*, in the top row, stands for Launchnik's setup button and acts when it is released, as on the Launchpad Pro and the Launchpad MK2. It and the Novation logo show Launchnik's mode colour: white in launch mode, and a colour of its own for each step of setup mode. The surface's own *Setup* button, at the bottom left, does nothing.
- The button with the arrow pointing left, beside Shift, stands for Launchnik's back button and lights up as it does: vibrant white in clip picking, vibrant green in clip editing, vibrant yellow in fill-in editing, vibrant red in landing editing, dark in launch mode, where it does nothing.
- The button above the second column of pads stands for Launchnik's forward button and lights up as it does: vibrant red in clip editing and vibrant blue in fill-in editing of a launch button that holds a clip, dark otherwise. It leads on to fill-in editing and from there to landing editing, where the pads stand for the clip's landing. In fill-in editing and landing editing the pad in row 2, column 8 switches the one-bar pattern of the fill-in or landing on and off.
- The arrow pointing down, second from the top in the left-hand column, stands for Launchnik's fill-in button, as on the other Launchpads: holding it holds that button down. It is dim white, and vibrant orange while a fill-in plays. *Fixed Length* does nothing.
- The *Record* button at the bottom of the left-hand column (*Capture MIDI* with *Shift*) stands for Launchnik's record button and lights up as it does (Launchnik 1.0.0d55 or later): it switches record mode on and off, and is dim white while record mode is off, vibrant red while it is on, flashing red while a track is recording, and dark, doing nothing, while the switch interval is shorter than a bar. In record mode, launching a clip on a live track, with its pad or a scene button, records into it with Launchnik Rec'n'Run from the next switch point to the one after it, and the function buttons of live tracks are red in the live function, and flash while their track records. It does not switch Reason's recording on and off; *Play* still starts and stops the transport.
- The *Duplicate* button stands for Launchnik's duplicate button. On a track whose output A is in Launchnik's Rec'n'Run mode (Launchnik 1.0.0d44 or later), a pad can only be copied onto a pad of the same track, and Launchnik tells Launchnik Rec'n'Run to copy the recording along with it.
- In clear mode, on a track whose output A is in Launchnik's Rec'n'Run mode (Launchnik 1.0.0d46 or later), clearing a pad that holds a clip, or its scene, also tells Launchnik Rec'n'Run to erase the recording of the pad's pattern.
- Double-tapping the button that stands for Launchnik's clear button in launch mode, the second tap within 400 ms of the first, does what double-clicking it on Launchnik's panel does (Launchnik 1.0.0d51 or later): it enters clear mode and leaves it again, and Launchnik tells the Launchnik Rec'n'Run of every track whose recording started at the last such switch point to undo its newest change not yet kept, such as the take just recorded.
- Double-tapping the *Quantise* button in launch mode, the second tap within 400 ms of the first, does what double-clicking it on Launchnik's panel does (Launchnik 1.0.0d53 or later): it enters quantise mode and leaves it again, and Launchnik tells the Launchnik Rec'n'Run of every track whose recording started at the last such switch point to bake the pattern of the clip it recorded into, so that its notes stay where they are quantised to, whatever quantisation the pattern gets afterwards.
- The *Record* and *Quantise* buttons follow Launchnik 1.0.0d54 or later: recording and quantising need a live track, whatever its output A does, and only live tracks record in record mode. While no track is live, pressing the record button to switch record mode on, or the quantise button, which is dark, in launch mode makes Launchnik's big display show an alert box that says what is missing. Quantising acts on the clip's Rec'n'Run pattern: its row in Rec'n'Run mode, the pattern it selects in pattern mode; a pad whose clip has none is dark in quantise mode, and pressing it only shows an alert box.
- On the Launchpad Pro and the Launchpad Pro [MK3], the clear button and the duplicate button with *Shift* held enter Launchnik's clear mode and duplicate mode with patterns (Launchnik 1.0.0d54 or later), as a click with the shift key does on the panel: on tracks whose output A is in pattern mode, clearing or copying a clip then also tells Launchnik Rec'n'Run to erase or copy the recording of the pattern the clip selects. The other Launchpads have no *Shift* button of their own and leave this to the panel.
- The *Quantise* button, beside the fifth row of pads, stands for Launchnik's quantise button and lights up as it does: dim white in launch mode and in step 1 of setup mode, vibrant turquoise in quantise mode, vibrant cyan in quantise setup, dark elsewhere and while no track is live. In quantise mode, the pads of live tracks' clips with a Rec'n'Run pattern flash, and pressing one, or a scene button, gives the recording of that pattern Launchnik's default quantisation (Launchnik 1.0.0d47 or later). In step 1 of setup mode it opens quantise setup, where the top two rows of pads set the quantise setting, the grid, triplets and the shuffle, as on Launchnik's panel (Launchnik 1.0.0d50 or later).
- Flashing pads flash at the Launchpad's own tempo, not in step with Reason.

When adding the surface in Reason's settings (model “Launchpad Pro \[MK3\] for Launchnik”), set its input and output to the Launchpad's MIDI port, “LPProMK3 MIDI”.

The user guide [docs/launchnik-manuals/launchpad-pro-mk3.md](docs/launchnik-manuals/launchpad-pro-mk3.md) describes every button.

## Installing the Launchpad codecs

The codecs of all the Launchpads come together, in one zip with the codecs, the codec definition that tells Reason about all of them, the remote maps and a readme.txt that explains how to install them on a Mac or on Windows, and how to set up each Launchpad in Reason:

[Launchpad-remote-codecs-for-Launchnik.zip](https://github.com/zapperment/rebridge/releases/download/lp-latest/Launchpad-remote-codecs-for-Launchnik.zip)

Each Launchpad is a model of its own in Reason's settings, its name followed by “for Launchnik”, e.g. “Launchpad Pro \[MK3\] for Launchnik”, to tell these codecs, made for Launchnik only, from other codecs for the same Launchpad.

The codecs' version is that of the Launchnik version they were made and tested with, e.g. 1.0.0d53. While Launchnik is in its pre-release phase, use exactly that version of Launchnik. The version changes only when the codecs change; a new version of Launchnik alone does not make a new version of the codecs. It is set in `src/lpcommon/config/constants.lua` (`softwareVersion`) and, with the d-number as the third number, in the `version` of both codec definitions, `src/reason/codecs/novation/Launchpad for Launchnik.luacodec` and `Launchpad for Launchnik.dev.luacodec`; a test makes sure they agree.

A GitHub Actions workflow (`.github/workflows/lp-release.yml`) builds the zip whenever a change to the Launchpad codecs reaches `main`, and replaces it in the [pre-release](https://github.com/zapperment/rebridge/releases/tag/lp-latest) `lp-latest`, so this link always gets the latest version. The workflow can also be started by hand from the repository's Actions tab. To build the zip locally, run `yarn package:lp`; it ends up in `temp/release`.

To build all the Launchpad codecs and copy them to Reason, run `yarn setup:lp`, or `yarn setup:lp:dev` for the developer versions, which have the log port.

## “This is AI Slop”

No. No it is not. Claude Code was indeed used to write parts of the code. However, the project maintainer is an experienced software developer who uses AI to improve his productivity, while maintaining full control over the software architecture and while understanding exactly what each line of code does. 

The codebase is actually based on a remote codec for the [Novation SL MkIII](https://github.com/zapperment/mkiii-custom-reason) keyboard that the project maintainer wrote years before AI-assisted coding was a thing.

## Launch Control Codec Developer Guide

### Documentation

The [manuals](/manuals) directory contains PDFs of the developer guides from Novation and Reason Studios, along with some example code. You (or your AI tool) can refer to these to learn all about how sending and receiving MIDI commands from the Launch Control XL3 works, and how to process these messages using a Reason Remote codec and mapping file.

### Lua

Reason remote codecs are [Lua](https://www.lua.org) scripts. 

You need to install Lua to be able to run the tests. It is not required for building and deploying the codec. 

Having Lua installed also helps if you are working with an AI tool like Claude Code — Claude can then try out code snippets to make sure the code it is generating actually works. The model “Sonnet 5” is surprisingly good at this, and it is comparatively inexpensive to use.

The Lua version Reason 14 uses is 5.1, so it makes sense **not** to use a more recent one.

The dev container config for this project includes Lua already (see section [Dev container](#dev-container)).

### Updating the Codec in Reason

After making changes, to build the codec and copy the files over to Reason, run `yarn setup` (or `yarn setup:dev`, see section [Debugging / logging](#debugging-logging)).

You do not have to restart Reason every time! It is sufficient to tick the Controller's “active” checkbox off and on again in the MIDI settings.

### Debugging / logging

To find out what's going on as the codec is running, you can send log messages through an extra MIDI port and print them using the utility script `logReceiver`.

To do this, install a special version of the codec using this command:
```
yarn setup:dev 
```

It replaces the normal remote surface in the Reason settings. If you've previously installed the normal remote surface, delete it. Then install the dev version (vendor “Novation”, model “Launch Control XL3 (developer version)”).

Set input and output ports as before to the “DAW Out” / “DAW In” ports.

For “Output (log)” select an extra MIDI port of your choosing. It makes sense to create a dedicated port for this, using the macOS “Audio MIDI Setup” app's IAC device. For example, let's call it “LCXL3 Logger”.

Start the logger using the Yarn command, specifying your logger port, e.g.:

```
yarn log "IAC LCXL3 Logger"
```

You are now ready to add log statements to the Lua code!

At the top of the Lua model you want to log from, add this statement to import the logging module:

```
local debug = require("src.lib.debug._")
```

In the code, add a log statement like so:

```
debug.log("hello world")
```

To log a remote MIDI message:

```
debug.log(debug.midiEventToString(event))
```

To log a boolean value:

```
debug.log(my_bool and "true" or "false")
```

To log a number value:

```
debug.log(tostring(my_num))
```

Concatenating strings:

```
debug.log("value: " .. my_value)
```

### Combinator labels

Reason tells a remote codec nothing about a Combinator's controls beyond `Rotary 1` … `Rotary 32` and `Button 1` … `Button 16`, so the labels the patch author wrote on the Combinator's front panel — `RELEASE`, `REVERB` and so on — never reach the Launch Control's displays.

Those labels are, however, stored in the patch files, and a script can read them out beforehand:

```
yarn extract:combi
```

This searches every directory below the `PATH_REASON_COMBI_*` paths of your `.env` (see `.env.example`) for `.cmb` files, reads the labels out of each one and writes them to `src/config/combinatorLabels.lua`, which is bundled into the codec by `yarn build`. Directories can also be passed on the command line:

```
yarn extract:combi ~/Documents/Reason/ReasonPatches
```

A run **adds to** the file rather than replacing it, so separate runs over separate directories build one file between them:

```
yarn extract:combi ~/Documents/Reason/ReasonPatches
yarn extract:combi ~/Music/Combis          # the patches above are kept
```

A patch that is extracted again replaces the entry it had before, so re-running over a directory picks up any relabelling. Entries whose patches were not in the directories searched are left alone — which also means a patch you have since deleted keeps its entry. To start over, pass `--replace`:

```
yarn extract:combi --replace ~/Documents/Reason/ReasonPatches
```

The codec looks the labels up by the patch name Reason reports, falling back on the name the Combinator carries in the rack, and shows them in place of the parameter names (see `src/lib/display/getDisplayName.lua`). A patch that has not been extracted, or a control the patch has not labelled, keeps the name Reason reports for it.

Run the script again whenever you add or relabel a Combinator patch, then `yarn setup` to build and install the codec.

### Running tests

This project uses [LuaUnit](https://luaunit.readthedocs.io/) for unit testing.

You need to have Lua installed (see section [Lua](#lua)) to run the tests:

```
yarn test
```

This also checks that the Combinator label extraction still reads the patch formats correctly, against the example patches in `scripts/fixtures` — one saved in the layout Reason uses today, one in the layout it used before the Combinator grew from 4 rotaries and 4 buttons to 32 of each.

### Dev container

When using AI tools like [Claude Code](https://code.claude.com/), it is recommended to use a dev container, so that the AI cannot do dangerous stuff like deleting your personal files.

How this works is out of the scope of this document, so do some googling or ask Claude :-) 

This code repository comes with a dev container config that sets up a container with everything that you and the AI need for working on the codec. 

If you use the IDE VS Code with the Dev Container extension, the dev container will be built automatically when you open the your local copy of this code repository.

**One caveat:** The `yarn setup` command will not work when run inside the dev container — this is intentional, because you do not want the AI to have access to your Reason installation.

You will have to run the command in a terminal outside the dev container (i.e. not in your IDE).

If you are working on the build and installation scripts, you can use the `.env.devcontainer` file to simlulate a Reason installation on the dev container system, but this is only to see if the files are deployed to the proper file system locations.

## Launchpad Pro with Launchnik

The original Launchpad Pro, which came before the Launchpad Pro \[MK3\], controls Launchnik in the same way, with the same code. Its buttons are laid out mostly by the captions printed on them:

- *Session* stands for Launchnik's setup button, which acts when it is released, and shows Launchnik's mode colour, as the LED on the front edge of the surface does; the surface's own *Setup* button sends nothing the codec could use.
- The arrows *Up* and *Down* start and stop Reason's transport and stand for the fill-in button; *Left* and *Right* stand for the back and forward buttons.
- *Click* switches Reason's metronome on and off: dim white while it is off, bright yellow while it is on.
- *Undo* tells Launchnik to undo the last recording, in launch mode; a double-tap on *Delete* does not undo on this surface.
- *Delete*, *Quantise*, *Duplicate* and *Record* stand for Launchnik's clear, quantise, duplicate and record buttons. There is no button for Reason's recording.
- The row of buttons beneath the grid are the function buttons of the eight tracks. Hold *Shift* and press *Track Select*, *Mute*, *Solo* or *Stop Clip* in that row to choose live, mute, solo or stop; while *Shift* is held, the row shows which function is chosen.
- Hold *Shift* and press a pad in launch mode to see its clip in Launchnik's big display without launching it, as on the Launchpad Pro [MK3].
- *Double*, *Note*, *Device* and *User* do nothing and are dark.

The user guide [docs/launchnik-manuals/launchpad-pro.md](docs/launchnik-manuals/launchpad-pro.md) describes every button.

When adding the surface in Reason's settings (model “Launchpad Pro for Launchnik”), set its input and output to the Launchpad's standalone port: “Launchpad Pro Standalone Port” on a Mac, “MIDIIN2 (Launchpad Pro)” and “MIDIOUT2 (Launchpad Pro)” on Windows.

## Launchpad Mini [MK3] with Launchnik

The Launchpad Mini \[MK3\] controls Launchnik with the same code, too. It has only the sixteen buttons of its top row and right-hand column, so Launchnik's buttons are on buttons with a different caption, and some of them only while *User* is held down:

- *Session* stands for Launchnik's setup button, which acts when it is released. While Reason uses the surface, holding *Session* does not open the surface's own setup page.
- The *Left* and *Right* arrows stand for the back and forward buttons.
- The *Up* arrow starts and stops Reason's transport; the *Down* arrow stands for the fill-in button.
- *Drums* and *Keys* do nothing and are dark.
- *User* is Shift. While it is held:
  - the second, third and fourth of the buttons on the right, from the top, are the clear, duplicate and quantise buttons, and show their lights. Double-tap the clear or quantise button with Shift held for both taps;
  - the pads of the bottom row are the function buttons of the eight tracks, and show their lights;
  - the button at the bottom right, *Stop Solo Mute*, steps through their functions, as in Ableton Live: stop, solo, mute and live. It lights in the colour of the one that is chosen: red, blue, yellow or cyan;
  - the *Up* arrow is Launchnik's record button. While record mode is on, it is red, and while a track records, it flashes red, also without Shift. The surface has no button for Reason's recording;
  - the other buttons are dark and do nothing.
- *Session* and the Novation logo show Launchnik's mode colour.

The user guide [Playing Launchnik with the Launchpad Mini \[MK3\]](docs/launchnik-manuals/launchpad-mini-mk3.md) describes it in full.

When adding the surface in Reason's settings (model “Launchpad Mini \[MK3\] for Launchnik”), set its input and output to the Launchpad's MIDI port, not its DAW port: “LPMiniMK3 MIDI Out” and “LPMiniMK3 MIDI In” on a Mac, “MIDIIN2 (LPMiniMK3 MIDI)” and “MIDIOUT2 (LPMiniMK3 MIDI)” on Windows.

## Launchpad X with Launchnik

The Launchpad X has the same pads and buttons in the same places as the Launchpad Mini \[MK3\], and controls Launchnik in much the same way, with these differences:

- *Capture MIDI* is Launchnik's record button: dim white while record mode is off, red while it is on, flashing red while a track records. *Up* only starts and stops Reason's transport. The surface has no button for Reason's recording.
- *Custom* is Shift. While it is held:
  - the buttons on the right are, from the top: nothing, the clear button, the duplicate button, the quantise button, the function select buttons for stop, mute and solo (pressing the one that is lit chooses live, in which none of them is), and nothing. Double-tap the clear or quantise button with Shift held for both taps;
  - the pads of the bottom row are the function buttons of the eight tracks;
  - the other buttons keep doing what they do without it.
- *Note* does nothing and is dark.

The user guide [Playing Launchnik with the Launchpad X](docs/launchnik-manuals/launchpad-x.md) describes it in full.

The pads act however lightly they are pressed; their pressure is not used.

When adding the surface in Reason's settings (model “Launchpad X for Launchnik”), set its input and output to the Launchpad's MIDI port, not its DAW port: “LPX MIDI Out” and “LPX MIDI In” on a Mac, “MIDIIN2 (LPX MIDI)” and “MIDIOUT2 (LPX MIDI)” on Windows.

## Launchpad Mini with Launchnik

The Launchpad Mini (the original and the MK2, which differ only in looks) has its sixteen buttons in the same places as the Launchpad Mini \[MK3\], and controls Launchnik in much the same way, with these differences:

- The layout is that of the Launchpad MK2, described below: *Mixer* is Shift, *User 1* and *User 2* do nothing, and with Shift held, the round buttons on the right are the clear, duplicate and quantise buttons and choose the function (stop, mute, solo or live).
- Its lights are red, green or both, which gives amber, so they do not show Launchnik's colours. Their colour says what they mean instead: amber for clips and for buttons that can be pressed, bright for what plays or is chosen; red for recording, clearing and stopping, and for switches that are off; green for the transport, duplicating and muting, and for switches that are on. A flashing light alternates between bright and dark.
- The pad of a clip flashes red while the clip is queued for recording, and is red while it is being recorded. *Up* is red in record mode, dim while the transport is stopped, and flashes red while a clip is being recorded.
- *Session*, the setup button, is dim in launch mode and bright in every other mode.

The user guide [Playing Launchnik with the Launchpad Mini and Mini MK2](docs/launchnik-manuals/launchpad-mini.md) describes it in full.

The surface is programmed as the first Launchpad was, so that one and the Launchpad S may work with this codec too; this has not been tried.

When adding the surface in Reason's settings (model “Launchpad Mini for Launchnik”), set its input and output to its only port, “Launchpad Mini”.

## Launchpad MK2 with Launchnik

The Launchpad MK2 has its sixteen buttons in the same places as the Launchpad Mini \[MK3\], and controls Launchnik in much the same way, with these differences:

- *Mixer* is Shift.
- With Shift held, the round buttons on the right are, from the top: nothing, the clear button, the duplicate button, the quantise button, the function select buttons for stop, mute and solo (pressing the one that is lit chooses live, in which none of them is), and nothing. Double-tap the clear or quantise button with Shift held for both taps.
- With Shift held, *Up* is Launchnik's record button. While record mode is on, *Up* is red, and while a track records, it flashes red, also without Shift. The surface has no button for Reason's recording.
- *User 1* and *User 2* do nothing.
- It has no logo that lights up: the light of *Session*, the setup button, shows Launchnik's mode colour.

The user guide [Playing Launchnik with the Launchpad MK2](docs/launchnik-manuals/launchpad-mk2.md) describes it in full.

Reason comes with a codec of its own for the Launchpad MK2, which does not control Launchnik. To tell the two apart, and so that both can be installed, this one's model is “Launchpad MK2 for Launchnik”, as the other Launchpads' models end in “for Launchnik” too. Choose that model when adding the surface in Reason's settings, and set its input and output to its only port, “Launchpad MK2”. Only one of the two codecs should be active for the Launchpad at a time, as both light its pads.
