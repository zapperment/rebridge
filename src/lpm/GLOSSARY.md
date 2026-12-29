# Launchpad Mini

Vocabulary of the Launchpad Mini remote codec for Reason. It drives
Launchnik as the Launchpad MK2 codec does, with the same controls and Shift
layer (`src/lpm/config/controls.lua`), and uses the words of the Pro [MK3]
glossary (`src/lppmk3/GLOSSARY.md`) and of the Launchpad MK2 glossary
(`src/lpmk2/GLOSSARY.md`), which this one only adds to. The surface is
programmed as the first Launchpad was, which sets it apart from the later
ones in two ways: it numbers its pads and buttons differently, and its
lights have three colours.

## Language

**Surface**:
The Launchpad Mini hardware, the original and the MK2, which differ only in
looks.
_Avoid_: controller, hardware, LPM (in prose), Mini (on its own)

**Place**:
The number the codec knows a pad or button by, which is the one the later
Launchpads send: 11 at the bottom left of the grid to 88 at the top right,
19 to 89 for the scene buttons and 91 to 98 for the top row.
_Avoid_: position, index

**Address**:
The MIDI message the surface sends for a pad or button and takes for its
light: the note 16 x row + column for the pads and scene buttons, with row 0
at the top and the scene buttons as column 8, and control changes 104 to 111
for the top row. The device turns addresses into places and back
(`lib/midi/address.lua`).
_Avoid_: key, note number (for the place)

**X-Y layout**:
The surface's way of numbering its pads that the addresses above belong to,
and the one it starts with. The codec resets the surface to it.

**LED colour**:
What a light of the surface can show: red, green or amber, which is both,
each **dim** or **vibrant**. The three are too few to stand for Launchnik's
colours, so an LED colour says what a light means instead: amber for clips
and for buttons that can be pressed, red for recording, clearing and
stopping, green for the transport, duplicating and muting; and a switch is
dim red while off and vibrant green while on.
_Avoid_: palette (which is that of the later Launchpads), yellow, orange

**Flashing**:
Said of a light that alternates between vibrant and dark. The surface keeps
two copies of its lights and shows them in turn. No light of it pulses.
_Avoid_: blinking, pulsing, double-buffering (in prose about Launchnik)

**Shift**, **Shift layer**, **Function select button**, **Clear button**,
**Duplicate button**, **Quantise button**, **Record button**, **Back button**,
**Forward button**, **Fill-in button**, **Function button**:
As on the Launchpad MK2, in the same places. In clear mode, duplicate mode
and quantise mode, all scene buttons show their scenes and the pads of the
bottom row their clips on the Shift layer too, and the function select buttons
and function buttons do nothing there.

**Setup button**:
The Session button (place 95). It acts when it is let go. It is dim in
launch mode and vibrant in every other mode; it does not tell which one.
_Avoid_: settings button, Session button (in prose about Launchnik), mode
colour (which it cannot show)

**Play button**:
The arrow pointing up. It starts and stops Reason's transport. In record mode
and while a track is recording it is red instead of green, but unlike the
record button it is dim while the transport is stopped, unless a clip is
queued for recording.
