# Launchpad Pro [MK3]

Vocabulary of the Launchpad Pro [MK3] remote codec for Reason. The codec drives
Launchnik, and uses Launchnik's own words for everything that belongs to the
device: track, launch button, function, function button, stop, mute, solo, live, live button, clip, selection, light, launch mode,
setup mode, clip picking, clip editing, fill-in, fill-in editing, landing, landing editing,
intro, intro editing, outro, outro editing,
one-bar pattern, relaunch, forward button, clear mode, duplicate mode, record mode, quantise mode, record clip, armed, source,
destination, source picking, destination picking, scene,
interval meter, length (of the switch interval), immediate, CV output, CV mode,
pattern, unipolar value, bipolar value, transition. Those are defined in the glossary of the
Launchnik repository (https://github.com/zapperment/launchnik, `CONTEXT.md`) and
are not repeated here.

## Language

**Surface**:
The Launchpad Pro [MK3] hardware.
_Avoid_: controller, hardware, LPPMK3 (in prose)

**Model**:
The name a surface has in Reason's settings, which the user chooses when
adding it: the surface's own name followed by "for Launchnik", e.g.
"Launchpad Pro [MK3] for Launchnik", to tell these codecs, made for Launchnik
only, from codecs of the same surface that Reason or Novation provide.
_Avoid_: the surface's name alone (for the model in Reason's settings)

**Codec definition**:
The file that tells Reason which models exist, with their ports and pictures.
One codec definition lists the models of all the Launchpads, so they are
installed and released together; the Launch Control XL3 has its own.
_Avoid_: codec (for this file), codec description, luacodec (in prose)

**Codec version**:
The version of the Launchpad codecs, shared by all of them: the version of
Launchnik they were made and tested with, e.g. 1.0.0d53. During Launchnik's
pre-release phase they work with exactly that version of Launchnik. The codec
version changes only when the codecs change, and then becomes the Launchnik
version of that time; a new Launchnik version alone does not change it.
_Avoid_: software version (in prose), map version

**Host**:
Reason. It owns the device's values and reports them; the codec keeps copies
only to decide what a press means.
_Avoid_: DAW

**Pad**:
One of the 64 square pads in the surface's 8x8 grid. It stands for the launch
button in the same row and column of Launchnik, shows that launch button's
light, and a press of it means what a click on that launch button means.
With Shift held in launch mode, a press of it is a show press, as a click
with the shift key is on Launchnik: it makes the clip of its launch button the
shown clip of Launchnik's big display and launches nothing, while an empty pad
and a scene button do nothing. The lights stay as they are. Only surfaces
with a Shift button of their own do this, the Launchpad Pro [MK3] and the
Launchpad Pro; on the Launchpad Mini [MK3] and the Launchpad X, Shift is only
the Shift layer.
_Avoid_: slot, cell, button (for a pad)

**Function button**:
One of the eight buttons in the upper of the two rows beneath the grid. It
stands for the function button of the track above it, shows that function
button's light (red for stop, yellow for mute, blue for solo, cyan for live)
and a press of it means what a click on that function button means in the
current function.
_Avoid_: track button, stop pad, slot 0

**Function select button**:
One of the buttons in the lower of the two rows beneath the grid (CC 2 for
mute, CC 3 for solo, CC 8 for stop). It stands for the function select button
of Launchnik with the same caption: vibrant in the function's colour while
that function is chosen, dim white otherwise. Pressing the one that is lit
chooses live, in which all three are dim white, as with a Launchpad in Ableton
Live. The other five buttons of the row do nothing and are off.
_Avoid_: mode button

**Scene button**:
One of the eight buttons in the column to the right of the grid. It stands for
the scene button of Launchnik beside the same row, shows that scene button's
light, and a press of it means what a click on that scene button means:
launching its scene in launch mode, choosing a length in clip picking. Read
together, the eight show Launchnik's interval meter.
_Avoid_: scene launch button, side button, arrow button

**Setup button**:
The Session button in the top row (CC 93), as on the Launchpad Pro and the
Launchpad MK2. It stands for the setup button of Launchnik: releasing it
means what a click on that button means. It and the surface's logo show
Launchnik's mode colour: white in launch mode, green in clip picking, yellow
in clip editing, orange in fill-in editing, blue in landing editing, pink in
intro editing, turquoise in outro editing and quantise mode, red in clear
mode and record mode, fuchsia in duplicate mode, cyan in quantise setup. The
surface's own Setup button, at the bottom left, does nothing.
_Avoid_: settings button, Session button (in prose about Launchnik)

**Back button**:
The button with the arrow pointing left, beside Shift at the top left of the
surface. It stands for the back button of Launchnik: pressing it means what a
click on that button means, and it shows the same light: off in launch mode,
vibrant white in clip picking, clear mode, duplicate mode, record mode and
quantise mode, vibrant green in clip editing and quantise setup,
vibrant yellow in fill-in editing, vibrant orange in landing editing, vibrant
blue in intro editing, vibrant pink in outro editing. Like Launchnik's, it
acts when it is let go; holding it down for 200 milliseconds or more goes straight
back to clip picking from fill-in, landing, intro and outro editing.
_Avoid_: left arrow, arrow button, long press

**Forward button**:
The button in the top row above the second column of pads. It stands for the
forward button of Launchnik: pressing it means what a click on that button
means, and it shows the same light: vibrant orange in clip editing, vibrant
blue in fill-in editing, vibrant pink in landing editing and vibrant turquoise
in intro editing of a launch button that holds a clip, off otherwise. Like
the back button, it acts when it is let go.
_Avoid_: right arrow, set fill-in button, fill-in setup button

**Fill-in button**:
The button with the arrow pointing down, in the left-hand column beside the
second row of pads from the top (CC 70), as on the other Launchpads. It stands for the fill-in button of Launchnik, which is held down for exactly
as long as this button is, and shows the same light: dim white, or vibrant
orange while a fill-in plays.
_Avoid_: fill button, side button

**Clear button**:
The button in the left-hand column beside the third row of pads from the top
(CC 60). It stands for the clear button of Launchnik: pressing it means what a
click on that button means, and it shows the same light: dim white in launch
mode, vibrant red in clear mode, off in setup mode, duplicate mode and
quantise mode. A double-tap in launch mode, the second tap within 400
milliseconds of the first, means what a double-click means: it enters clear
mode and leaves it again, and tells Launchnik to send the undo message. With
Shift held, a press enters Launchnik's clear mode with patterns, as a click
with the shift key does on the panel.
_Avoid_: delete button, side button

**Record button**:
The button at the bottom of the left-hand column, captioned Record (CC 10),
whose shifted function the surface calls Capture MIDI. It stands for the
record button of Launchnik: pressing it means what a click on that button
means, which Launchnik's record state tells the codec, and it shows the same
light: dark where a press cannot enter record mode, dim white while it can,
vibrant red in record mode and while a record clip is recording, flashing
red while one is armed.
While no track is live, a press only makes Launchnik show an alert box. A press of a pad in record mode picks the
record clip. It does not switch Reason's recording; the other Launchpads but the
Launchpad MK2 keep a button for that.
_Avoid_: Capture MIDI button (in prose about Launchnik), transport record

**Duplicate button**:
The button in the left-hand column beside the fourth row of pads from the top
(CC 50). It stands for the duplicate button of Launchnik: pressing it means
what a click on that button means, and it shows the same light: dim white in
launch mode, vibrant fuchsia in duplicate mode, off in setup mode, clear
mode and quantise mode. With Shift held, a press enters Launchnik's duplicate
mode with patterns.
_Avoid_: copy button, side button

**Quantise button**:
The button in the left-hand column beside the fifth row of pads from the top,
captioned Quantise (CC 40). It stands for the quantise button of Launchnik:
pressing it means what a click on that button means, and it shows the same
light: dim white in launch mode and clip picking, vibrant turquoise in
quantise mode, vibrant cyan in quantise setup, off elsewhere and while no
track is live. A press of a pad or scene button in quantise mode picks what
Launchnik Rec'n'Run quantises; in quantise
setup the pads of the top two rows set Launchnik's default quantisation. A
double-tap in launch mode, the second tap within 400 milliseconds of the
first, means what a double-click means: it enters quantise mode and leaves it
again, and tells Launchnik to send the bake message.
_Avoid_: side button

**Unused button**:
A button that does nothing with Launchnik and stays dark: the arrow up at the
top of the left-hand column and Fixed Length, beside the sixth row of pads;
Note, Chord, Custom, Sequencer and Projects in the top row; the Setup button at the bottom left, which sends
nothing; and Record Arm, Volume, Pan, Sends and Device in the lower row
beneath the grid.

**Remote codec for Launchnik**:
The codec and its remote map, built for Reason rather than for development, as
published for anyone to download, with instructions on how to install them on
a Mac or on Windows. In full: the Launchpad Pro [MK3] remote codec for
Launchnik.
_Avoid_: remote surface (the surface is the hardware), artefact, dev version
