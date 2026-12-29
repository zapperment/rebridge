# Playing Launchnik with the Launchpad Pro [MK3]

This guide shows you how to play Launchnik live in Reason with a Novation
Launchpad Pro [MK3]: launching clips and scenes, dropping tracks out and back
in, firing fill-ins, and setting up clips, all without touching the mouse.

It describes the remote codecs for Launchnik, version 1.0.0d56, which work
with Launchnik 1.0.0d56 and only that version. While Launchnik is in
pre-release, the codecs and Launchnik have to match exactly.

---

## Contents

1. [What the Launchpad does for you](#what-the-launchpad-does-for-you)
2. [Getting set up](#getting-set-up)
3. [The Launchpad at a glance](#the-launchpad-at-a-glance)
4. [Launching clips](#launching-clips)
5. [Launching scenes and reading the interval meter](#launching-scenes-and-reading-the-interval-meter)
6. [Starting and stopping the song](#starting-and-stopping-the-song)
7. [Stop, mute, solo and live](#stop-mute-solo-and-live)
8. [Fill-ins](#fill-ins)
9. [Setting up clips from the Launchpad](#setting-up-clips-from-the-launchpad)
10. [Changing the switch interval](#changing-the-switch-interval)
11. [Clearing clips](#clearing-clips)
12. [Duplicating clips and scenes](#duplicating-clips-and-scenes)
13. [Recording clips](#recording-clips)
14. [Quantising recordings](#quantising-recordings)
15. [What the Launchpad Pro [MK3] cannot do](#what-the-launchpad-pro-mk3-cannot-do)
16. [Tips for playing live](#tips-for-playing-live)
17. [Troubleshooting](#troubleshooting)
18. [Quick reference](#quick-reference)

---

## What the Launchpad does for you

Launchnik launches Player patterns the way Ableton Live's session view
launches clips. Its panel has eight tracks with eight **launch buttons**
each: an 8 × 8 grid. The Launchpad Pro [MK3] also has an 8 × 8 grid, so each
pad **is** the launch button in the same place on Launchnik's panel:

- pressing a pad does what clicking that launch button does;
- each pad lights up in the same colour as its launch button; the pad of a clip
  that is playing pulses as well.

The panel and the Launchpad always match. Change something with the mouse
and the Launchpad shows it; press a pad and the panel shows it.

Launchnik changes patterns only at **switch points**, every four bars unless
you choose another length. Whatever you launch therefore always comes in on
time, regardless of the time you hit the pad.

---

## Getting set up

### What you need

- Reason 14 or later, the stand-alone application (not Reason Rack Plugin)
- Launchnik, version 1.0.0d56 exactly
- a Launchpad Pro [MK3], connected by USB
- the zip "Launchpad remote codecs for Launchnik", from
  [https://github.com/zapperment/rebridge/releases/tag/lp-latest](https://github.com/zapperment/rebridge/releases/tag/lp-latest)

### Installing the codecs

The `readme.txt` inside the zip explains, step by step, where the files go
on a Mac and on Windows. Install **all** the files in the zip, even though
you only have the Pro [MK3] model: one file lists every Launchpad model, and
Reason expects to find the codecs of all of them.

### Adding the Launchpad in Reason

1. Start Reason and open **Settings** (on older versions,
   **Preferences**), then the **MIDI** page.
2. Under "Remote keyboards and controllers", click **Add manually**.
3. Choose manufacturer **Novation** and model **Launchpad Pro [MK3] for
   Launchnik**.
4. Set both the input and the output to **LPProMK3 MIDI**, the
   Launchpad's MIDI port, not its DAW port.
5. Click **OK**.

### Connecting it to Launchnik

Add a Launchnik to your rack and **select its track in the sequencer**. The
Launchpad now controls that Launchnik: the pads light up in the colours of
its clips. With an empty Launchnik (a new device starts with the "Init
Patch"), the grid stays dark; that is normal.

For a gig, you probably want the Launchpad to stay on Launchnik whichever
track you select. See [Tips for playing live](#tips-for-playing-live).

---

## The Launchpad at a glance

```
  Shift   ◀        ▶        Session  {Note}  {Chord}  {Custom} {Sequencer} {Projects}
          Back     Forward  Setup
        ┌────────┬────────┬────────┬────────┬────────┬────────┬────────┬────────┐
  {▲}   │ 1      │ 2      │ 3      │ 4      │ 5      │ 6      │ 7      │ 8      │ ▶ Scene 1
        ├────────┼────────┼────────┼────────┼────────┼────────┼────────┼────────┤
  ▼     │        │        │        │        │        │        │        │        │ ▶ Scene 2
 Fill-in├────────┼────────┼────────┼────────┼────────┼────────┼────────┼────────┤
  Clear │        │        │        │        │        │        │        │        │ ▶ Scene 3
  [Undo]├────────┼────────┼────────┼────────┼────────┼────────┼────────┼────────┤
  Dupl. │        │        │        │        │        │        │        │        │ ▶ Scene 4
        ├────────┼────────┼────────┼────────┼────────┼────────┼────────┼────────┤
  Quant.│        │        │ launch buttons  │        │        │        │        │ ▶ Scene 5
  [Bake]├────────┼────────┼────────┼────────┼────────┼────────┼────────┼────────┤
  {Fixed│        │        │ tracks 1–8 →    │        │        │        │        │ ▶ Scene 6
  Len.} ├────────┼────────┼────────┼────────┼────────┼────────┼────────┼────────┤
  Play  │        │        │        │        │        │        │        │        │ ▶ Scene 7
        ├────────┼────────┼────────┼────────┼────────┼────────┼────────┼────────┤
  Record│        │        │        │        │        │        │        │        │ ▶ Scene 8
        └────────┴────────┴────────┴────────┴────────┴────────┴────────┴────────┘
  {Setup} Track 1  Track 2  Track 3  Track 4  Track 5  Track 6  Track 7  Track 8   (Track Select)
          {Rec.arm} Mute    Solo     {Volume} {Pan}    {Sends}  {Device} Stop Clip
```

The Launchpad Pro [MK3]'s buttons are printed with Novation's own captions.
With Launchnik, some of them do something else, or nothing. In the diagram
above, the ones that do nothing are in {curly braces}, just for orientation.

Two buttons, Clear and Quantise, can be double-tapped; what a double-tap
does is printed in [square brackets].

| Button on the Launchpad Pro [MK3]       | What it does with Launchnik                                 |
| --------------------------------------- | ----------------------------------------------------------- |
| The 64 pads                             | Launchnik's launch buttons: column = track, row = scene     |
| The eight buttons on the right          | Launchnik's scene buttons, top to bottom                    |
| Shift (top left)                        | Hold it for the jobs described under [Shift](#shift)        |
| ◀ (top row)                             | Back button (in setup mode)                                 |
| ▶ (top row)                             | Forward button (in setup mode)                              |
| Clear                                   | Clear button; double-tap it to undo the last recording      |
| Duplicate                               | Duplicate button                                            |
| Quantise                                | Quantise button; double-tap it to bake                      |
| ▼ (left-hand column)                    | Fill-in: press it to play fill-ins (pattern variations)     |
| Play                                    | Starts and stops Reason's transport                         |
| Record                                  | Launchnik's record button                                   |
| Session (top row)                       | Setup mode; it and the Novation logo show which mode Launchnik is in |
| The upper row beneath the grid          | The function buttons of tracks 1 to 8                       |
| Mute, Solo, Stop Clip (lower row)       | Choose the function of the function buttons                 |
| ▲, Fixed Length, Note, Chord, Custom, Sequencer, Projects, Setup, Record Arm, Volume, Pan, Sends, Device | Nothing |

### Shift

In launch mode, hold **Shift** and press a pad to show its clip on
Launchnik's big display, on the left, without launching it or changing
anything. The pads' lights stay as they are. With Shift held in
launch mode, empty pads and the scene buttons do nothing.

Shift + Clear and Shift + Duplicate clear and copy clips along with the
recordings of their patterns (see [Clearing clips](#clearing-clips) and
[Duplicating clips and scenes](#duplicating-clips-and-scenes)). The other
buttons do the same with and without Shift.

---

## Launching clips

Press a pad to launch the clip in it. Each track (column) plays one clip at
a time, and its pads light up like this:

| The pad is…                              | It means…                                           |
| ---------------------------------------- | --------------------------------------------------- |
| dark                                     | The launch button is empty: there is no clip here.  |
| dim, in the clip's colour                | The clip is there but not playing.                  |
| flashing, in the clip's colour           | You pressed it: it starts at the next switch point. |
| bright and pulsing, in the clip's colour | The clip is playing.                                |

How launching works:

- **While the song plays**, a press **queues** the clip: it flashes, and
  starts at the next switch point. The clip that was playing on that track
  stops at the same moment.
- **While the song is stopped**, a press takes effect at once.
- Changed your mind before the switch point? Press another pad on the same
  track: it replaces the queued one.
- Press the clip that is playing to **relaunch** it: whatever was queued on
  its track is taken back, and if the clip has a landing, it plays it again
  from the next switch point (see
  [Steps 3 to 6](#steps-3-to-6-fill-in-landing-intro-and-outro)).
- Press an **empty (dark) pad** to stop that track at the next switch point.
  This is the quickest way to stop one track.

You can queue clips on several tracks before the switch point; they all
come in together.

---

## Launching scenes and reading the interval meter

A **scene** is a row of launch buttons. Press one of the eight **scene
buttons**, on the right of the grid, to launch its whole row at once:

- every track with a clip in that row starts it;
- every track with an empty pad in that row stops.

All of this happens at the next switch point, as if you had pressed all
eight pads of the row.

### The interval meter

The scene buttons do not show which scene is playing; the pads
do that. Instead, the eight of them together are the **interval meter**:
they show how far the song has got towards the next switch point.

- They fill up from the bottom: five green, then two yellow, then one red.
- When the top button turns **red**, the switch point is less than an
  eighth of the interval away. Whatever you press now still makes it in time.
- At the switch point the meter starts again at the bottom.

With the usual four-bar interval in 4/4, each button is two beats. The
meter keeps running while the song is stopped, too, showing where the song
position is. Before the start of the song, and with the interval set to
"immediate", it is dark.

---

## Starting and stopping the song

| Button | What it does                                            | Its light                                                 |
| ------ | ------------------------------------------------------- | --------------------------------------------------------- |
| Play   | Starts Reason's transport; when it is playing, stops it | dim green when stopped, bright pulsing green when playing |

Remember: when the transport stops, any clip still queued starts at once.

The Launchpad Pro [MK3] has no button for Reason's own recording; use
Reason's transport panel or your computer keyboard for that. The Record
button, at the bottom of the left-hand column, is Launchnik's record button,
for recording clips with Launchnik Rec'n'Run or Launchnik Lupo (see
[Recording clips](#recording-clips)).

---

## Stop, mute, solo and live

Under each track on Launchnik's panel is a **function button**. What it
does depends on the **function** you have chosen: stop, mute, solo or live.
On the Launchpad Pro [MK3]:

- the function buttons are the **upper row of buttons beneath the grid**
  (Novation calls them Track Select);
- you choose the function with the **lower row of buttons beneath the grid**:
  Mute, Solo and Stop Clip.

You do not need Shift for either row.

### Choosing the function

| Press…                                 | Function | Function buttons light… |
| -------------------------------------- | -------- | ----------------------- |
| Stop Clip (8th button of the lower row) | **Stop** | red                     |
| Mute (2nd button of the lower row)      | **Mute** | yellow                  |
| Solo (3rd button of the lower row)      | **Solo** | blue                    |
| the lit one of the three again          | **Live** | cyan                    |

The chosen function's button lights in its colour; the other two are dim
white. There is no button of its own for **live**: press the lit button
again to choose it, as on Launchnik's panel. While live is chosen, all three
are dim white. A song always opens with the function "live" chosen.

Choosing a function never changes what is playing. It only changes what the
function buttons do.

### Stop

In the stop function, press a track's function button to stop it at the
next switch point.

| Function button | Meaning                                   |
| --------------- | ----------------------------------------- |
| dark            | The track has no clips.                   |
| dim red         | The track is stopped.                     |
| bright red      | A clip is playing; press to stop it.      |
| flashing        | The track stops at the next switch point. |

There is no "stop all" button. To stop everything at once, launch a scene
whose row is empty.

### Mute

In the mute function, press a track's function button to **mute** the
track, for example to drop the drums out for a break:

- Its pattern outputs go silent at once, not at a switch point.
- The track comes back by itself at the next switch point, so you need not
  hit anything on the downbeat. To bring it back sooner, press the button
  again.
- You can mute several tracks at once.

The button is dim yellow while the track is muted and bright yellow while it
is not. It is dark if the track has no clips.

### Solo

In the solo function, press a track's function button to **solo** the
track. Every other track goes silent at once:

- Like mutes, solos end by themselves at the next switch point.
- You can solo several tracks at once.

The button is bright blue while the track is soloed, dim blue otherwise, and
dark if the track has no clips.

Mutes and solos only silence the outputs that select patterns. Outputs
that send values, such as filter sweeps, carry on. A mute or solo also ends
when you jump to another place in the song or a loop wraps round. With the
switch interval set to "immediate" there are no switch points, so mutes and
solos last until you press the button again.

### Live

In the live function, the function buttons choose which tracks a MIDI
keyboard plays through, for recording with Launchnik Rec'n'Run or for
playing an instrument that understands Poly CV. Press a function button to
make its track live (bright cyan) or not live (dim cyan). This happens at
once, and any number of tracks can be live. In record mode the live tracks'
buttons are red instead (see [Recording clips](#recording-clips)).

Choosing another function leaves the live tracks live.

---

## Fill-ins

A **fill-in** is a short pattern that a clip plays instead of its own, such
as a drum fill leading into the next section. You set up fill-ins for
clips in setup mode (see below).

Press **▼** (the arrow pointing down, second from the top in the left-hand
column):

- Every track whose playing clip has a fill-in switches to it **at once**,
  and its pad flashes in the fill-in's colour (white by default).
- At the next switch point each track goes back to its clip, or on to the
  clip you launched in the meantime.

The button lights bright orange from your press until the switch point, and
dim white otherwise. Pressing it again while a fill-in plays does nothing.
It works in every mode, even while you are setting up a clip.

Many fill-ins are set to **one-bar pattern**: the fill-in's pattern plays
only in the last bar before the switch point, even if you press the button
earlier. Press it any time during the interval, and the fill still lands
right before the switch point.

With the switch interval set to "immediate", ▼ does nothing.

---

## Setting up clips from the Launchpad

You can set up Launchnik's clips completely from the Launchpad: their
colour, their patterns and values, and their fill-ins, landings, intros
and outros. The tracks go on playing while you work; only launching is off.

The **Session** button, in the top row, is the setup button, as on the
Launchpad Pro and the Launchpad MK2. The Launchpad's own Setup button, at the
bottom left, does nothing with Launchnik. Session acts when you **let go**
of it. It and the **Novation logo**, at the top right of the Launchpad, show
where you are:

| Session light and logo | You are in…                 |
| ----------- | -------------------------------------- |
| white       | launch mode, the normal way of playing |
| green       | clip picking                           |
| yellow      | clip editing                           |
| orange      | fill-in editing                        |
| blue        | landing editing                        |
| pink        | intro editing                          |
| turquoise   | outro editing, or quantise mode        |
| red         | clear mode                             |
| fuchsia     | duplicate mode                         |
| cyan        | quantise setup                         |

Press **Session** again at any time to go straight back to launch mode.

### Step 1: clip picking

Press **Session**. Every pad flashes, in its clip's colour, or white if it is
empty. Press the pad you want to set up.

The scene buttons flash as well: they set the switch
interval. See [Changing the switch interval](#changing-the-switch-interval).

### Step 2: clip editing

The grid now shows the settings of the one clip you picked. The rows are
counted from the top:

| Where                  | What it does                                                                                                                                                      |
| ---------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Row 1, pad 8           | Switches the clip on and off: bright green when there is a clip, dim red when not.                                                                                |
| Rows 1 and 2, pads 1–7 | The colour. Row 1: white, red, orange, yellow, lime, green, turquoise. Row 2: cyan, light blue, blue, dark blue, purple, fuchsia, pink. The chosen one is bright. |
| Rows 3 to 8            | One row each for the track's CV outputs A to F.                                                                                                                   |

What a row of a CV output does depends on the output's mode, set on
Launchnik's back panel:

| Output mode | Pads 1–7                                                                       | Pad 8          |
| ----------- | ------------------------------------------------------------------------------ | -------------- |
| Pattern     | Patterns 1–7 (dim orange, the chosen one bright)                               | Pattern 8      |
| Unipolar    | Values 0 to 100: the chosen one bright cyan, those to its left dim             | The transition |
| Bipolar     | Values −100 to +100: the chosen one bright fuchsia, those between it and 0 dim | The transition |
| Rec'n'Run (output A only) | The pattern of the pad's row, bright yellow, the others dim yellow; it cannot be changed | Pattern 8 |

Some extra tricks:

- **No pattern:** press the pattern that is already chosen. All eight pads
  of the row go dim, and the output sends no pattern while this clip plays.
  This is handy for silencing a Player without using up one of its
  patterns.
- **Fine steps:** press a unipolar or bipolar value that is already chosen
  to raise it by a quarter step. Each press raises it a little more, and
  the fourth goes back to the start. Launchnik's big display shows the
  exact value.
- **Transitions:** pad 8 of a unipolar or bipolar row steps through the
  transitions off, A, B, C and D. It is dim red while off, and lime, light
  blue, purple or pink for A to D.

The colour and CV rows only appear while the pad holds a clip. Press row 1,
pad 8 to switch a clip on first. A new clip has its track's colour and
plays the pattern of its row.

Changing the pattern of the clip that is playing takes effect at the next
switch point; changing a value takes effect at once.

### Steps 3 to 6: fill-in, landing, intro and outro

Once the pad holds a clip, the forward button **▶** lights up. Press it to
move on through the clip's extras, one step at a time:

| Press ▶ in…     | to go to…       | ▶ lights… |
| --------------- | --------------- | --------- |
| clip editing    | fill-in editing | orange    |
| fill-in editing | landing editing | blue      |
| landing editing | intro editing   | pink      |
| intro editing   | outro editing   | turquoise |

Outro editing is the last step: ▶ goes dark there.

In each of these steps the grid works as in clip editing. Row 1, pad 8
switches the fill-in (or landing, intro, outro) on and off, and row 2, pad 8
switches its **one-bar pattern** on (bright green) and off (dim red). A new
fill-in, landing, intro or outro starts as a white copy of the clip, with
one-bar pattern on.

What they are for:

- **Fill-in:** plays when you press ▼, until the next switch
  point. See [Fill-ins](#fill-ins).
- **Landing:** plays for the first switch interval after the clip starts,
  instead of the clip's own patterns, such as a crash cymbal on the first
  downbeat. With one-bar pattern, its patterns play for the first bar only.
- **Intro:** plays from the moment you launch the clip on a stopped track
  until it starts, such as a pickup before the downbeat. With one-bar
  pattern, it plays in the last bar before the switch point only.
- **Outro:** plays for one switch interval after you stop the clip, such as
  a delay tail dying away. With one-bar pattern, it plays for the first bar
  only.

### Going back

The back button **◀** goes back one step, and lights in the colour of the
step it takes you to. In clip picking it is white and takes you back to
launch mode; in launch mode it is dark.

**Hold ◀** for a moment (200 milliseconds or more) before letting go in
fill-in, landing, intro or outro editing, and you jump straight back to
clip picking, ready to pick the next clip.

Like Session, ◀ and ▶ act when you let go of them.

---

## Changing the switch interval

The switch interval is how often Launchnik's switch points come.

1. Press **Session** to enter clip picking.
2. The scene buttons flash: the current length in green, the
   others in white.
3. Press one to choose its length. Launchnik goes back to launch mode.

| Scene button | Length                                                  |
| ------------ | ------------------------------------------------------- |
| 1 (top)      | 16 bars                                                 |
| 2            | 8 bars                                                  |
| 3            | 4 bars (the default)                                    |
| 4            | 2 bars                                                  |
| 5            | 1 bar                                                   |
| 6            | half a bar                                              |
| 7            | one beat                                                |
| 8 (bottom)   | immediate: no switch points, everything happens at once |

Press the green one to go back without changing anything. Switch points are
always counted from the start of the song, so changing the length while the
song plays just moves the next switch point.

Nothing shows the length outside clip picking. Glance at the scene buttons
in clip picking if you are unsure.

---

## Clearing clips

Press **Clear** (in the left-hand column) to enter **clear mode**. The
button, Session and the logo turn red, and:

- every pad with a clip flashes in its colour;
- every scene button whose scene holds a clip flashes red.

Then press:

- **a pad** to clear that clip. If it was playing, its track stops at once.
- **a scene button** to clear its whole scene.

Launchnik goes back to launch mode. Clearing is one step in Reason's undo
history, and a cleared clip keeps its settings: switch it on again in setup
mode and it comes back as it was. Press Clear again, Session or ◀ to leave
clear mode without clearing anything.

If a Launchnik Rec'n'Run or Launchnik Lupo is connected and CV output A is
in Rec'n'Run mode, the recording is also deleted on the connected device.

**Clearing with patterns:** hold Shift and press Clear to enter clear mode
with patterns. Clearing a clip on a track whose output A is in pattern mode
then also deletes, on the connected device, the recording of the pattern the
clip selects. Only pads whose clip selects a pattern flash; pressing a pad of
a track whose output A is unipolar or bipolar, or whose clip selects no
pattern, clears nothing and only shows a hint on Launchnik's big display. A
scene button clears its whole scene as usual. Tracks in Rec'n'Run mode work
the same with or without Shift.

**Undo a recording:** double-tap **Clear** in launch mode (the second tap
within 0.4 seconds) to tell a connected Launchnik Rec'n'Run or Launchnik
Lupo to undo your last recording, as its UNDO button does. The first tap
enters clear mode and the second leaves it again, so nothing is cleared.
Double-tap again to undo the one before.

---

## Duplicating clips and scenes

Press **Duplicate** (in the left-hand column) to enter **duplicate mode**.
The button, Session and the logo turn fuchsia.

1. **Pick the source.** Pads with clips flash in their colour, and scenes
   with clips flash fuchsia. Press the pad or scene button you want to
   copy.
2. **Pick the destination.** Press where the copy goes: another pad, or
   another scene button if you copied a scene.

The destination becomes an exact copy of the source: colour, patterns,
values, transitions, fill-in, landing, intro and outro. Whatever it held
before is replaced. Names are not copied. Launchnik then goes back to
launch mode.

Press Duplicate again, Session or ◀ to leave without copying.

On a track whose output A is in Rec'n'Run mode, you can only copy a clip to
another pad of the same track, and a connected Rec'n'Run or Lupo device
copies its recording along with it.

**Duplicating with patterns:** hold Shift and press Duplicate to enter
duplicate mode with patterns. A clip on a track whose output A is in pattern
mode can then only be copied to another pad of the same track, and the
connected device copies the recording of the pattern the clip selects onto
the pattern of the destination's row; the copy then selects that pattern.
Only pads whose clip has such a pattern flash as sources; pressing a pad of a
track whose output A is unipolar or bipolar, or whose clip selects no
pattern, only shows a hint on Launchnik's big display. A scene button
copies its whole scene as usual. Tracks in Rec'n'Run mode work the same with
or without Shift.

---

## Recording clips

With Launchnik Rec'n'Run you can record what you play on a MIDI keyboard
into a clip, all from the Launchpad. Launchnik's README explains how to
connect Rec'n'Run. On the Launchpad you need:

- a **live** track: choose the function live (press the lit one of Mute,
  Solo and Stop Clip, so that all three are dim white), then press the
  track's function button, so that it lights bright cyan.

With output A in Rec'n'Run mode, each clip records into the pattern of its
row; in pattern mode, into the pattern the clip selects.

Launchnik's record button is **Record**, at the bottom of the left-hand
column. It switches **record mode** on and off, and its light shows what is
going on:

| Record | Meaning |
|---|---|
| dim white | Record mode is off. |
| red | Record mode is on. |
| flashing red | A track is recording. |
| dark | The switch interval is shorter than one bar, so nothing can be recorded. |

In **record mode**, launching a clip on a live track records into it.
Everything else stays as it is: the other tracks launch as usual, and so do
fill-ins and the interval meter.

1. Press Record. Record turns red.
2. Press the pad to record into, on a live track. It flashes until the next
   switch point, as usual; an empty pad gets a new clip.
3. At the switch point, Rec'n'Run starts recording into the clip, and
   Record flashes red.
4. At the switch point after that the recording stops, and Rec'n'Run plays
   on what you recorded. Record is steady red again: record mode is still on, so
   you can go straight to the next recording.
5. Press Record. That switches record mode off.

In the function live, the function button of every live track is red in
record mode too, and flashes red while its track records.

Good to know while recording:

- **Keep going without a gap.** While a track records, press the same pad
  or another one of the track, and the next recording starts at the switch
  point at which this one ends.
- **Record several tracks at once.** Launch clips on several live tracks,
  or press a scene button: it records on all live tracks and launches the
  clips of the others.
- **Start with the song stopped.** The clip is launched at once, and the
  recording starts at the first switch point after you start the song.
- **Switch record mode off early.** The recording that is running finishes
  at its switch point. A clip still waiting to record is only launched.
- **End a recording at once.** Make its track not live (press its function
  button in the function live).
- **Stop a live track.** Use the function **stop** (Stop Clip), or make the track
  not live first: in record mode, launching an empty pad records into it
  instead of stopping the track.

You can switch record mode on and off at any time, also in setup mode, but
pads only record in launch mode. If you stop the transport or jump to
another place in the song, the recording ends, but record mode stays on.

Messed up the take? Double-tap Clear (see [Clearing clips](#clearing-clips)).
It undoes the recordings of all the tracks that started at the same switch
point.

Remember to click a button on Rec'n'Run (such as KEEP) before you save the
song.

If no track is live, record mode is switched on all the same, and
Launchnik's big display shows a hint, saying what is missing.

---

## Quantising recordings

This is for live tracks recorded with Launchnik Rec'n'Run whose output A is
in Rec'n'Run mode or pattern mode. The quantise button is **Quantise**, in the left-hand
column.

### Quantising a clip

1. Press Quantise. The button, Session and the logo turn turquoise. Pads of
   live tracks whose clips have a Rec'n'Run pattern flash, and so do the scene
   buttons of their scenes.
2. Press a pad to quantise its recording, or a scene button to quantise every
   one in its scene.

To leave without quantising anything, press Quantise again, Session or ◀.

Rec'n'Run keeps your notes as you played them and quantises them as it
plays them back, so you can change your mind later. Remember to click a
button on Rec'n'Run (such as KEEP) before you save the song.

If no track is live, the quantise button is dark and a press only shows a
hint on Launchnik's big display. A pad of a live track whose output A is
unipolar or bipolar, or whose clip selects no pattern, stays dark, and
pressing it only shows a hint.

### Baking

**Double-tap Quantise** in launch mode (the second tap within 0.4 seconds)
to bake the last recording: Rec'n'Run fixes the notes recorded so far where
their quantisation puts them. You can then quantise the next overdub
differently, for example kick drum on 1/4, then hi-hats on 1/8.

### Quantise setup: the default quantisation

1. Press **Session** to enter clip picking.
2. Press Quantise. Session, the logo and the button turn cyan.
3. The top two rows of pads are now the settings:

|       | Pad 1           | Pads 2–7                                   | Pad 8           |
| ----- | --------------- | ------------------------------------------ | --------------- |
| Row 1 | Triplets on/off | The grid: 1/32, 1/16, 1/8, 1/4, 1/2, 1 bar | OFF / ON / AUTO |
| Row 2 |                 | The shuffle: 53%, 56%, 60%, 65%, 70%, 75%  | Shuffle on/off  |

While pad 8 of row 1 is OFF, all the other pads are dark and do nothing, and
so do the shuffle amounts while shuffle is off.

Pad 8 of row 1 steps through OFF (dim red), ON (bright green) and AUTO
(bright orange). With AUTO, new recordings are quantised by themselves once
they are over. ◀, or Quantise, takes you back to clip picking; Session takes
you back to launch mode.

---

## What the Launchpad Pro [MK3] cannot do

A few of Launchnik's features are only on the panel, or only on other
Launchpads:

- **Reason's recording.** The Launchpad has no button for switching Reason's
  own recording on and off. Record is Launchnik's record button.
- **Reason's metronome.** The Launchpad Pro (the model before the [MK3]) has
  a Click button for it; the [MK3] has none. Use Reason's transport panel.
- **Names, patches and output modes.** Track, clip and scene names, loading
  and saving patches, and the CV output modes on the back panel can only be
  changed with the mouse.
- **Velocity and pressure.** The Launchpad's pads sense how hard you press
  them, but Launchnik does not use that: they act however lightly you press.

---

## Tips for playing live

**Lock the Launchpad to Launchnik.** Normally the Launchpad follows the
track you select in the sequencer. During a gig you will want to select
other tracks, say to play a synth, without losing the Launchpad. Lock the
Launchpad to the Launchnik with Reason's surface locking (in the Options
menu, "Surface Locking…", choose the Launchpad and the Launchnik). It then
controls that Launchnik whatever you select.

**Watch the meter, not the clock.** The scene buttons tell you
how much time is left before the next switch point. Queue your next clips
while the meter is green or yellow; anything pressed before the red light
goes out makes it.

**Prepare the change, then commit.** Queued clips flash until the switch
point, so you can see what is coming. Got it wrong? Press another pad on
the same track, or the playing pad to cancel.

**Breaks without stress.** Choose mute or solo once, before the song, with
the lower row beneath the grid. During the song, tap a track's function
button: with mute it drops out, with solo all the others do. They come back by
themselves at the next switch point, exactly on the downbeat.

**Fill-ins on a single button.** With one-bar pattern on, press ▼
any time in the last interval before a change, and the fill always plays in
the last bar.

**Rehearse with the song stopped.** With the transport stopped, every press
takes effect at once, which is good for checking what a clip sounds like.
Remember that stopping the transport makes any queued clip start at once.

**Loops.** If you use Reason's loop while performing, start the loop on a
switch point and make it at least one switch interval long (with four bars,
e.g. bar 5 to bar 13). Otherwise queued clips may wait for ever.

**Check versions before the gig.** The codecs work with exactly one
Launchnik version. After updating Launchnik, update the codecs too.

---

## Troubleshooting

**The grid stays dark.**

- Is the track of a Launchnik selected in the sequencer, or the Launchpad
  locked to it?
- Does the Launchnik hold any clips? A new one is empty.
- In Settings > MIDI, is "Launchpad Pro [MK3] for Launchnik" listed and
  active, with its input and output set to "LPProMK3 MIDI"?

**The Setup button does nothing.**
That is as it should be: Session, in the top row, is Launchnik's setup
button.

**"Launchpad Pro [MK3] for Launchnik" is not in the list of models.**
The codec files are not where Reason looks for them, or not all of them are
installed. Check the folders in the `readme.txt` of the zip, install every
file and restart Reason.

**Something behaves differently from this guide.**
Check that your Launchnik version matches the version of the codecs exactly.

**After updating the codecs, nothing changed.**
In Settings > MIDI, untick the Launchpad's Active box and tick it again, or
restart Reason.

**A clip keeps flashing and never starts.**
The song never plays through a switch point. If you use a loop, check where it
starts and how long it is (see [Tips for playing live](#tips-for-playing-live)).
If the song is stopped, start it: a clip that waits to be recorded into, or
plays its fill-in, goes on flashing until the next switch point.

**I double-tapped Clear, and nothing was undone.**
The second tap came too late (more than 0.4 seconds after the first): it
only left clear mode again. Try again a little faster.

---

## Quick reference

```
TOP ROW         Shift      ◀      ▶        Session  Note  Chord  Custom  Sequencer  Projects
                show clip  Back   Forward  Setup    –     –      –       –          –
                (+ pad)

LEFT COLUMN     ▲          –
(top to bottom) ▼          Fill-in
                Clear      CLEAR; double-tap: undo last recording;
                           with Shift: clear with patterns
                Duplicate  DUPLICATE; with Shift: duplicate with patterns
                Quantise   QUANTISE; double-tap: bake last recording
                Fixed Len. –
                Play       Play/Stop
                Record     record mode on/off; red: on; flashing red: recording
                Setup      –

RIGHT COLUMN    launch scene 1–8 (top to bottom)
                in clip picking: switch interval 16 / 8 / 4 / 2 / 1 bar, ½ bar, beat, immediate

BENEATH GRID    upper row (Track Select): function buttons of tracks 1–8
                lower row: Mute: MUTE   Solo: SOLO   Stop Clip: STOP
                (pressing the lit one again: LIVE)

PADS            launch clips (column = track, row = scene)
with Shift      show the clip in Launchnik's big display without launching it

HOLD            ◀ (≥ 0.2 s) in fill-in/landing/intro/outro editing: back to clip picking
```

| Session light and logo | Mode |
|---|---|
| white | launch |
| green | clip picking |
| yellow | clip editing |
| orange | fill-in editing |
| blue | landing editing |
| pink | intro editing |
| turquoise | outro editing / quantise mode |
| red | clear mode |
| fuchsia | duplicate mode |
| cyan | quantise setup |

---

*The project maintainer is in no way associated with Novation or Reason
Studios. Company and product names are trademarks of Novation or Reason
Studios.*
