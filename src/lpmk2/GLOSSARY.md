# Launchpad MK2

Vocabulary of the Launchpad MK2 remote codec for Reason. It drives Launchnik
as the Launchpad Mini [MK3] codec does, but with controls of its own: its
Shift layer has room for Launchnik's record button and a function select
button for live. It uses the words of the Pro [MK3] glossary (`src/lppmk3/GLOSSARY.md`) and of
the Mini [MK3] glossary (`src/lpmmk3/GLOSSARY.md`), which this one only adds
to. The surface has the palette of the later Launchpads and the buttons of
the Launchpad Mini (`src/lpm/GLOSSARY.md`).

## Language

**Surface**:
The Launchpad MK2 hardware.
_Avoid_: controller, hardware, LPMK2 (in prose), MK2 (on its own)

**Launchpad MK2 for Launchnik**:
The model (see the Pro [MK3] glossary) the codec has in Reason's settings.
Reason comes with a codec of its own for the surface, whose model is
"Launchpad MK2"; the other name lets both be installed side by side.
_Avoid_: Launchpad MK2 (for the model in Reason's settings)

**Session layout**:
The surface's way of numbering its pads that the codec counts on. The
surface has no programmer mode; the codec switches it to this layout.
_Avoid_: programmer mode, session mode

**Place**:
The number the codec knows a pad or button by: 11 at the bottom left of the
grid to 88 at the top right, 19 to 89 for the scene buttons and 91 to 98
for the top row.
_Avoid_: position, index

**Address**:
The MIDI message the surface sends for a pad or button and takes for its
light: the note with the number of the place for the pads and scene
buttons, and control changes 104 to 111 for the top row. The device turns
addresses into places and back (`lib/midi/address.lua`).
_Avoid_: key, note number (for the place)

**Shift**:
The Mixer button, the last of the top row (place 98). It has no light.
_Avoid_: Mixer button (in prose about Launchnik), modifier

**Shift layer**:
As on the Mini [MK3], but with other controls: the pads of the bottom row
are the function buttons; the scene buttons, printed Volume, Pan, Send A,
Send B, Stop, Mute, Solo and Record Arm from the top, are nothing, the
clear button, the duplicate button, the quantise button, and the function
select buttons for stop, mute, solo and live; the arrow pointing up is the
record button. The top scene button is dark on the Shift layer.

**Function select button**:
One of the lowest four scene buttons on the Shift layer, for stop, mute, solo
and live from the top. As on Launchnik's panel, pressing the one that is lit
chooses live.
_Avoid_: mode button

**Setup button**:
The Session button (place 95). It acts when it is let go. The surface has no
logo that lights up, so its light shows Launchnik's mode colour.
_Avoid_: settings button, Session button (in prose about Launchnik)

**Clear button**, **Duplicate button**, **Quantise button**:
The second, third and fourth scene buttons from the top, on the Shift layer.
A double-tap of the clear button or of the quantise button is two taps with
Shift held for both: a second tap without Shift is a press of the scene
button.

**Record button**:
The arrow pointing up on the Shift layer. It stands for Launchnik's record
button, not for Reason's recording, which the surface cannot switch. From
picking the record clip in record mode until the recording is over, the
arrow pointing up shows the record button's light without Shift too.
_Avoid_: transport record

**Play button**:
The arrow pointing up. It starts and stops Reason's transport.

**Back button**, **Forward button**, **Fill-in button**, **Function button**:
As on the Mini [MK3]: the arrows of the top row, and the pads of the bottom
row on the Shift layer.

The buttons printed User 1 and User 2 do nothing and are dark.
