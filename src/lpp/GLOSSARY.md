# Launchpad Pro

Vocabulary of the Launchpad Pro remote codec for Reason. It drives
Launchnik as the Launchpad Pro [MK3] codec does, from the same code in
`src/lpcommon`, and uses the words of the [MK3] glossary
(`src/lppmk3/GLOSSARY.md`), which this one only adds to. The buttons are
laid out as the user guide (`docs/launchnik-manuals/launchpad-pro.md`)
describes them, mostly by the captions printed on them.

## Language

**Surface**:
The original Launchpad Pro hardware, the model that came before the
Launchpad Pro [MK3]. Novation calls it just "Launchpad Pro", without a mark.
_Avoid_: controller, hardware, LPP (in prose), Launchpad Pro [MK2], MK1

**Programmer layout**:
The surface's layout in which every pad and round button sends its own note or
control change and lights only when told to. The codec switches the surface
to it, in standalone mode, and lights it by SysEx message only, since in this
layout the surface takes flashing and pulsing colours no other way.
_Avoid_: programmer mode (that is the [MK3]'s word)

**Function button**:
One of the eight buttons in the only row beneath the grid (CC 1 to 8), as on
the [MK3].

**Shift layer**:
The controls that buttons stand for while Shift is held, and whose lights
they show for as long as it is (see `src/lppmk3/GLOSSARY.md`).

**Function select button**:
The function button printed Track Select (CC 2), Mute (CC 3), Solo (CC 4) or
Stop Clip (CC 8) on the Shift layer, for the functions live, mute, solo and
stop; the other four buttons of the row are dark there and do nothing.
_Avoid_: mode button

**Setup button**:
The Session button in the top row (CC 95). The surface's own Setup button
sends nothing in programmer layout. It acts when it is let go, and shows
Launchnik's mode colour, as the logo does.
_Avoid_: settings button, Session button (in prose about Launchnik)

**Logo**:
The LED on the front edge of the surface (LED 99), which shows Launchnik's
mode colour as the [MK3]'s Novation logo does.
_Avoid_: side LED

**Play button**, **Fill-in button**, **Back button**, **Forward button**:
The buttons with the arrows pointing up (CC 91), down (CC 92), left (CC 93)
and right (CC 94) in the top row. The play button starts and stops Reason's
transport.

**Clear button**, **Quantise button**, **Duplicate button**, **Record button**:
The buttons printed Delete (CC 50), Quantise (CC 40), Duplicate (CC 30) and
Record (CC 10) in the left-hand column: Launchnik's buttons of the same names.
With Shift held, the clear button and the duplicate button enter Launchnik's
clear mode and duplicate mode with patterns, as a click with the shift key
does on the panel. The surface has no button for Reason's recording.

**Undo button**:
The button printed Undo (CC 60) in the left-hand column. A tap in launch mode,
while a track is live, tells Launchnik to undo the last recording, as the double-tap on the clear
button does on the other Launchpads, which the Launchpad Pro does without.
_Avoid_: undo double-tap (on this surface)

**Click button**:
The button printed Click (CC 70) in the left-hand column, which switches
Reason's metronome on and off.
_Avoid_: metronome button

**Unused button**:
A button that does nothing with Launchnik and stays dark: Double in the
left-hand column, and Note, Device and User in the top row.
