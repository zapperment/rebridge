# Launchpad Mini

Vocabulary of the Launchpad Mini remote codec for Reason. It drives
Launchnik as the codecs of the later Launchpads do, with controls of its own
(`src/lpm/config/controls.lua`), and uses the words of the Pro [MK3] glossary
(`src/lppmk3/GLOSSARY.md`) and of the Launchpad X glossary
(`src/lpx/GLOSSARY.md`), which this one only adds to. The surface is programmed as the first Launchpad was, which sets it
apart from the later ones in two ways: it numbers its pads and buttons
differently, and its lights have three colours.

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
What a light of the surface can show: red, green, or both, which gives
amber, each element at one of three brightnesses. Every colour of the codec
becomes the nearest of red, amber and green (`lib/midi/ledColour.lua`).
_Avoid_: palette (which is that of the later Launchpads)

**Flashing**:
The surface showing two copies of its lights in turn. A flashing light is
written to one copy only, so it alternates with what the LED showed; a
pulsing one, which the surface cannot show, alternates with dark.
_Avoid_: blinking, double-buffering (in prose about Launchnik)

**Shift**:
The Mixer button, the last of the top row (place 98).
_Avoid_: Mixer button (in prose about Launchnik), modifier

**Setup button**:
The Session button (place 95). It acts when it is let go. The surface has no
logo that lights up, so its light shows Launchnik's mode colour.
_Avoid_: settings button, Session button (in prose about Launchnik)

**Clear button**, **Duplicate button**:
The buttons printed User 1 (place 96) and User 2 (place 97). With Shift held, the duplicate button
is the quantise button.

**Function select button**:
One of the lowest three scene buttons on the Shift layer: stop (place 39),
solo (place 29) and mute (place 19). Pressing the one that is lit chooses
live. The other scene buttons stay scene buttons on the Shift layer.
_Avoid_: mode button

**Record button**:
The arrow pointing up on the Shift layer. It stands for Launchnik's record
button, not for Reason's recording. While record mode is on or a track is
recording, the arrow pointing up shows its light without Shift too.
_Avoid_: transport record

**Back button**, **Forward button**, **Fill-in button**, **Play button**,
**Function button**:
As on the Launchpad X: the arrows of the top row, and the pads of the bottom
row on the Shift layer.
