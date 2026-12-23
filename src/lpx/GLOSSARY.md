# Launchpad X

Vocabulary of the Launchpad X remote codec for Reason. It drives Launchnik
as the Launchpad MK2 codec does, with the same Shift layer but for the record
button, which has a button of its own (`src/lpx/config/controls.lua`). It
uses the words of the Pro [MK3] glossary (`src/lppmk3/GLOSSARY.md`), which
this one only adds to.

## Language

**Surface**:
The Launchpad X hardware. Its pads sense velocity and pressure; the codec
takes any velocity as a press and ignores the pressure.
_Avoid_: controller, hardware, LPX (in prose), X (on its own)

**Programmer mode**:
The surface's mode in which every pad and button sends its own note or
control change and lights only when told to, as on the Pro [MK3]. The codec
switches the surface to it; while it is on, holding Session does not open
the surface's own setup.

**Shift**:
The Custom button, the last but one of the top row (CC 97). It has no light.
_Avoid_: Custom button (in prose about Launchnik), modifier

**Shift layer**:
The controls that pads and buttons stand for while Shift is held, and whose
lights they show for as long as it is. Letting go of Shift brings back what
they showed before. A pad or button pressed on one layer is let go of on
that layer, whatever Shift does in between. The top and the bottom scene
button (Volume and Record Arm) stand for nothing on the Shift layer: they are
dark and do nothing while Shift is held.
_Avoid_: shift mode, second layer, page

**Function button**:
One of the pads of the bottom row (notes 11 to 18) on the Shift layer. Without
Shift, those pads are the launch buttons of row 8.

**Function select button**:
One of the scene buttons captioned Stop Clip (CC 49), Mute (CC 39) and Solo
(CC 29) on the Shift layer, which choose the function their caption names.
Pressing the one that is lit chooses live. Without Shift, they are scene
buttons.
_Avoid_: mode button

**Setup button**:
The Session button (CC 95). It acts when it is let go, and shows
Launchnik's mode colour, as the logo does.
_Avoid_: settings button, Session button (in prose about Launchnik)

**Logo**:
The Novation logo (LED 99), which shows Launchnik's mode colour.

**Back button**, **Forward button**:
The buttons with the arrows pointing left (CC 93) and right (CC 94).

**Fill-in button**:
The button with the arrow pointing down (CC 92).

**Clear button**, **Duplicate button**, **Quantise button**:
The second (CC 79), third (CC 69) and fourth (CC 59) scene buttons from the
top, on the Shift layer. A double-tap of the clear button or of the quantise
button is two taps with Shift held for both: a second tap without Shift is a
press of the scene button.

**Play button**:
The button with the arrow pointing up (CC 91), which starts and stops
Reason's transport.

**Record button**:
The Capture MIDI button, the last of the top row (CC 98). It stands for
Launchnik's record button, not for Reason's recording, which the surface
cannot switch.
_Avoid_: transport record, Capture MIDI button (in prose about Launchnik)

The button printed Note does nothing and is dark.
