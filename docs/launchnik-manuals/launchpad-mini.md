# Playing Launchnik with the Launchpad Mini and Mini MK2

This guide shows you how to play Launchnik live in Reason with a Novation
Launchpad Mini, the original or the MK2, which differ only in looks:
launching clips and scenes, dropping tracks out and back in, firing fill-ins,
and setting up clips, all without touching the mouse.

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
7. [The Mixer button: your Shift key](#the-mixer-button-your-shift-key)
8. [Stop, mute, solo and live](#stop-mute-solo-and-live)
9. [Fill-ins](#fill-ins)
10. [Setting up clips from the Launchpad](#setting-up-clips-from-the-launchpad)
11. [Changing the switch interval](#changing-the-switch-interval)
12. [Clearing clips](#clearing-clips)
13. [Duplicating clips and scenes](#duplicating-clips-and-scenes)
14. [Recording clips](#recording-clips)
15. [Quantising recordings](#quantising-recordings)
16. [What the Mini cannot do](#what-the-mini-cannot-do)
17. [Tips for playing live](#tips-for-playing-live)
18. [Troubleshooting](#troubleshooting)
19. [Quick reference](#quick-reference)

---

## What the Launchpad does for you

Launchnik launches Player patterns the way Ableton Live's session view
launches clips. Its panel has eight tracks with eight **launch buttons**
each: an 8 × 8 grid. The Launchpad Mini also has an 8 × 8 grid, so each pad
**is** the launch button in the same place on Launchnik's panel:

- pressing a pad does what clicking that launch button does;
- each pad shows whether its launch button holds a clip and whether that clip
  is playing. The Mini has only three colours, so the pads do not show the
  clips' colours (see [Three colours](#three-colours)).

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
- a Launchpad Mini or Launchpad Mini MK2, connected by USB
- the zip "Launchpad remote codecs for Launchnik", from
  https://github.com/zapperment/rebridge/releases/tag/lp-latest

### Installing the codecs

The `readme.txt` inside the zip explains, step by step, where the files go
on a Mac and on Windows. Install **all** the files in the zip, even though
you only have the Mini: one file lists every Launchpad model, and
Reason expects to find the codecs of all of them.

### Adding the Launchpad in Reason

1. Start Reason and open **Settings** (on older versions,
   **Preferences**), then the **MIDI** page.
2. Under "Remote keyboards and controllers", click **Add manually**.
3. Choose manufacturer **Novation** and model **Launchpad Mini for
   Launchnik**. It is the right one for the Mini MK2 too. Do not pick
   "Launchpad Mini [MK3] for Launchnik" or "Launchpad MK2 for Launchnik":
   those are other Launchpads.
4. Set both the input and the output to **Launchpad Mini**. The Launchpad
   has only that one port.
5. Click **OK**.

### Connecting it to Launchnik

Add a Launchnik to your rack and **select its track in the sequencer**. The
Launchpad now controls that Launchnik: the pads of its clips light up
amber. With an empty Launchnik (a new device starts with the "Init
Patch"), the grid stays dark; that is normal.

For a gig, you probably want the Launchpad to stay on Launchnik whichever
track you select. See [Tips for playing live](#tips-for-playing-live).

---

## The Launchpad at a glance

```
   ▲      ▼      ◀      ▶   Session  User 1  User 2  Mixer
  Play  Fill-in  Back  Fwd   Setup     –       –     Shift
 ┌───┬───┬───┬───┬───┬───┬───┬───┐
 │ 1 │ 2 │ 3 │ 4 │ 5 │ 6 │ 7 │ 8 │  ● Volume     scene 1   (Shift: –)
 ├───┼───┼───┼───┼───┼───┼───┼───┤
 │   │   │   │   │   │   │   │   │  ● Pan        scene 2   (Shift: CLEAR)
 ├───┼───┼───┼───┼───┼───┼───┼───┤
 │   │   │   │   │   │   │   │   │  ● Send A     scene 3   (Shift: DUPLICATE)
 ├───┼───┼───┼───┼───┼───┼───┼───┤
 │   │   │ launch buttons    │   │  ● Send B     scene 4   (Shift: QUANTISE)
 ├───┼───┼───┼───┼───┼───┼───┼───┤
 │   │   │ tracks 1–8 →      │   │  ● Stop       scene 5   (Shift: STOP)
 ├───┼───┼───┼───┼───┼───┼───┼───┤
 │   │   │   │   │   │   │   │   │  ● Mute       scene 6   (Shift: MUTE)
 ├───┼───┼───┼───┼───┼───┼───┼───┤
 │   │   │   │   │   │   │   │   │  ● Solo       scene 7   (Shift: SOLO)
 ├───┼───┼───┼───┼───┼───┼───┼───┤
 │   │   │   │   │   │   │   │   │  ● Record Arm scene 8   (Shift: –)
 └───┴───┴───┴───┴───┴───┴───┴───┘
   (Shift: the bottom row of pads are the function buttons)
```

The Mini's buttons are printed with Novation's own captions. With Launchnik
they do something else:

| Button on the Mini | What it does with Launchnik |
|---|---|
| The 64 pads | Launchnik's launch buttons: column = track, row = scene |
| The eight round buttons on the right | Launchnik's scene buttons, top to bottom |
| ▲ (up arrow) | Starts and stops Reason's transport |
| ▼ (down arrow) | Fill-in button: press it to play fill-ins |
| ◀ (left arrow) | Back button |
| ▶ (right arrow) | Forward button |
| Session | Setup button; its light shows whether Launchnik is in launch mode |
| User 1, User 2 | Nothing |
| Mixer | Shift: hold it to reach the buttons below |

**While you hold Mixer:**

| Button | What it does with Launchnik |
|---|---|
| The bottom row of pads | The function buttons of tracks 1 to 8 (stop, mute, solo or live) |
| 1st round button (Volume, the top one) | Nothing |
| 2nd round button (Pan) | Clear button; double-tap it to undo the last recording |
| 3rd round button (Send A) | Duplicate button |
| 4th round button (Send B) | Quantise button; double-tap it to bake |
| 5th round button (Stop) | Chooses the function **stop** |
| 6th round button (Mute) | Chooses the function **mute** |
| 7th round button (Solo) | Chooses the function **solo** |
| The bright one of these three again | Chooses the function **live** |
| 8th round button (Record Arm, the bottom one) | Nothing |
| ▲ (up arrow) | Launchnik's record button |

Launchnik has more buttons than the Mini, so a few of them live on this
**Shift layer**. The captions printed on the round buttons, from the top
Volume, Pan, Send A, Send B, Stop, Mute, Solo and Record Arm, are Novation's.
Stop, Mute and Solo do what they say while you hold Mixer; for the others,
go by position: Pan is clear, Send A duplicate and Send B quantise, and
Volume and Record Arm do nothing.

▼, ◀, ▶, Session and the pads above the bottom row do the same with and
without Mixer.

### Three colours

The Mini's lights can only be red, green or amber (red and green together),
so they cannot show the colours of your clips. Instead, a colour tells you
what a light **means**:

| Light | Meaning |
|---|---|
| dark | nothing there, or a button that does nothing right now |
| amber, dim | a clip that is not playing, or a button you can press |
| amber, bright | a clip that is playing, or a setting that is chosen |
| amber, flashing | a clip that is about to start or plays a fill-in, or one you can quantise |
| red | recording, clearing or stopping, or a switch that is off (dim) |
| green | the transport, duplicating or muting, or a switch that is on (bright) |

A flashing light always alternates between bright and dark. Launchnik's
panel still shows every clip in its own colour.

---

## Launching clips

Press a pad to launch the clip in it. Each track (column) plays one clip at
a time, and its pads light up like this:

| The pad is… | It means… |
|---|---|
| dark | The launch button is empty: there is no clip here. |
| dim amber | The clip is there but not playing. |
| flashing amber | You pressed it: it starts at the next switch point. Or it is playing its fill-in. |
| bright amber | The clip is playing. |
| flashing red | It is about to be recorded into (see [Recording clips](#recording-clips)). |
| bright red | It is being recorded into. |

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

A **scene** is a row of launch buttons. Press one of the eight round buttons
on the right to launch its whole row at once:

- every track with a clip in that row starts it;
- every track with an empty pad in that row stops.

All of this happens at the next switch point, as if you had pressed all
eight pads of the row.

### The interval meter

The round buttons do not show which scene is playing; the pads do that.
Instead, the eight round buttons together are the **interval meter**: they
show how far the song has got towards the next switch point.

- They fill up from the bottom: five green, then two amber, then one red.
- When the top button turns **red**, the switch point is less than an
  eighth of the interval away. Whatever you press now still makes it in time.
- At the switch point the meter starts again at the bottom.

With the usual four-bar interval in 4/4, each button is two beats. The
meter keeps running while the song is stopped, too, showing where the song
position is. Before the start of the song, and with the interval set to
"immediate", it is dark.

---

## Starting and stopping the song

| Button | What it does | Its light |
|---|---|---|
| ▲ | Starts Reason's transport; when it is playing, stops it | dim green when stopped, bright green when playing; red in record mode (see [Recording clips](#recording-clips)) |

Remember: when the transport stops, any clip still queued starts at once.

The Mini has no button for Reason's own recording; use Reason's transport
panel or your computer keyboard for that. Mixer + ▲ is Launchnik's record
button, for recording clips with Launchnik Rec'n'Run or
Launchnik Lupo (see [Recording clips](#recording-clips)).

---

## The Mixer button: your Shift key

Hold **Mixer** (the last button of the top row) and some pads and buttons
take on another job. While you hold it:

- The bottom row of pads, the round buttons and ▲ show the lights of their
  Shift jobs: the function buttons, the clear, duplicate and quantise
  buttons, the function select buttons and Launchnik's record button.
- In launch mode, the 2nd, 3rd and 4th round buttons are dim amber, to show
  that you can press them to clear, duplicate or quantise. (Quantise needs a
  live track: without one, its button is dark.)
- The top and the bottom round button, Volume and Record Arm, do nothing and
  are dark, except in the modes of the next point.
- In clear, duplicate and quantise mode, all eight round buttons go on
  showing their scenes and the bottom row of pads its clips, so that you see
  at once what there is to clear, copy or quantise. Let go of Mixer before you
  press one: with Mixer held, Stop, Mute, Solo and the bottom row do nothing in
  these modes, and the clear, duplicate or quantise button leaves its mode
  again.
- Let go of Mixer and they show the clips, the interval meter and the play
  button again. (One exception: in record mode and while a track records,
  ▲ stays red without Mixer, see [Recording clips](#recording-clips).)

A pad or button you press while holding Mixer stays in its Shift job until
you let go of it, even if you let go of Mixer first. You can therefore
release them in any order without anything happening by accident.

The Mixer button itself has no light.

---

## Stop, mute, solo and live

Under each track on Launchnik's panel is a **function button**. What it
does depends on the **function** you have chosen: stop, mute, solo or live.
On the Mini:

- the function buttons are the **bottom row of pads while you hold
  Mixer**;
- you choose the function with the **round buttons Stop, Mute and Solo while
  you hold Mixer**.

Let go of Mixer and the bottom row launches clips again, whatever function
you have chosen.

### Choosing the function

| Hold Mixer and press… | Function | Function buttons light… |
|---|---|---|
| Stop (5th round button from the top) | **Stop** | red |
| Mute (6th round button) | **Mute** | green |
| Solo (7th round button) | **Solo** | amber |
| the bright one of the three again | **Live** | green, or red in record mode |

While you hold Mixer, the chosen function's round button is bright in its
colour; the other two are dim amber. There is no button of its own for
**live**: press the bright button again to choose it, as on Launchnik's panel.
While live is chosen, all three are dim amber. A song always opens in live.

Choosing a function never changes what is playing. It only changes what the
function buttons do.

### Stop

Hold Mixer and press a track's function button to stop it at the next
switch point.

| Function button | Meaning |
|---|---|
| dark | The track has no clips. |
| dim red | The track is stopped. |
| bright red | A clip is playing; press to stop it. |
| flashing red | The track stops at the next switch point. |

There is no "stop all" button. To stop everything at once, launch a scene
whose row is empty.

### Mute

Hold Mixer and press a track's function button to **mute** it, for
example to drop the drums out for a break:

- Its pattern outputs go silent at once, not at a switch point.
- The track comes back by itself at the next switch point, so you need not
  hit anything on the downbeat. To bring it back sooner, press the button
  again.
- You can mute several tracks at once.

The button is dim green while the track is muted and bright green while it
is not. It is dark if the track has no clips.

### Solo

Hold Mixer and press a track's function button to **solo** it. Every
other track goes silent at once:

- Like mutes, solos end by themselves at the next switch point.
- You can solo several tracks at once.

The button is bright amber while the track is soloed, dim amber otherwise,
and dark if the track has no clips.

Mutes and solos only silence the outputs that select patterns. Outputs
that send values, such as filter sweeps, carry on. A mute or solo also ends
when you jump to another place in the song or a loop wraps round. With the
switch interval set to "immediate" there are no switch points, so mutes and
solos last until you press the button again.

### Live

In the live function, the function buttons choose which tracks a MIDI
keyboard plays through, for recording with Launchnik Rec'n'Run or for
playing an instrument that understands Poly CV. Hold Mixer and press a
function button to make its track live (bright green) or not live (dim
green). This happens at once, and any number of tracks can be live. In record
mode the live tracks' buttons are red instead (see
[Recording clips](#recording-clips)).

Choosing another function leaves the live tracks live.

---

## Fill-ins

A **fill-in** is a short pattern that a clip plays instead of its own, such
as a drum fill leading into the next section. You set up fill-ins for
clips in setup mode (see below).

Press **▼** (the down arrow):

- Every track whose playing clip has a fill-in switches to it **at once**,
  and its pad flashes amber.
- At the next switch point each track goes back to its clip, or on to the
  clip you launched in the meantime.

The ▼ button is bright amber from your press until the switch point, and
dim amber otherwise. Pressing it again while a fill-in plays does
nothing. It works in every mode, even while you are setting up a clip.

Many fill-ins are set to **one-bar pattern**: the fill-in's pattern plays
only in the last bar before the switch point, even if you press ▼ earlier.
Press it any time during the interval, and the fill still lands right
before the switch point.

With the switch interval set to "immediate", ▼ does nothing.

---

## Setting up clips from the Launchpad

You can set up Launchnik's clips completely from the Launchpad: their
colour, their patterns and values, and their fill-ins, landings, intros
and outros. The tracks go on playing while you work; only launching is off.

The **Session** button is the setup button. It acts when you **let go** of
it. Its light is **dim amber in launch mode**, the normal way of playing, and
**bright amber in every other mode**: setup, clear, duplicate and quantise
mode. Launchnik's panel shows which one it is.

Press **Session** again at any time to go straight back to launch mode.

### Step 1: clip picking

Press **Session**. Every pad flashes: amber if it holds a clip, green if it
is empty. Press the pad you want to set up.

The round buttons change as well: they set the switch interval. See
[Changing the switch interval](#changing-the-switch-interval).

### Step 2: clip editing

The grid now shows the settings of the one clip you picked. The rows are
counted from the top:

| Where | What it does |
|---|---|
| Row 1, pad 8 | Switches the clip on and off: bright green when there is a clip, dim red when not. |
| Rows 1 and 2, pads 1–7 | The colour. Row 1: white, red, orange, yellow, lime, green, turquoise. Row 2: cyan, light blue, blue, dark blue, purple, fuchsia, pink. All are amber here, and the chosen one is bright. |
| Rows 3 to 8 | One row each for the track's CV outputs A to F. |

What a row of a CV output does depends on the output's mode, set on
Launchnik's back panel:

| Output mode | Pads 1–7 | Pad 8 |
|---|---|---|
| Pattern | Patterns 1–7 (dim green, the chosen one bright) | Pattern 8 |
| Unipolar | Values 0 to 100: the chosen one bright amber, those to its left dim | The transition |
| Bipolar | Values −100 to +100: the chosen one bright amber, those between it and 0 dim | The transition |
| Rec'n'Run (output A only) | The pattern of the pad's row, bright green, the others dim green; it cannot be changed | Pattern 8 |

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
  transitions off, A, B, C and D. It is dim red while off and bright green
  for A to D; Launchnik's panel shows which of them it is.

The colour and CV rows only appear while the pad holds a clip. Press row 1,
pad 8 to switch a clip on first. A new clip has its track's colour and
plays the pattern of its row.

Changing the pattern of the clip that is playing takes effect at the next
switch point; changing a value takes effect at once.

### Steps 3 to 6: fill-in, landing, intro and outro

Once the pad holds a clip, the forward button **▶** lights up dim
amber. Press it to move on through the clip's extras, one step at a time:

| Press ▶ in… | to go to… |
|---|---|
| clip editing | fill-in editing |
| fill-in editing | landing editing |
| landing editing | intro editing |
| intro editing | outro editing |

Outro editing is the last step: ▶ goes dark there. All these steps look alike
on the Mini: Launchnik's panel shows which one you are in.

In each of these steps the grid works as in clip editing. Row 1, pad 8
switches the fill-in (or landing, intro, outro) on and off, and row 2, pad 8
switches its **one-bar pattern** on (bright green) and off (dim red). A new
fill-in, landing, intro or outro starts as a white copy of the clip, with
one-bar pattern on.

What they are for:

- **Fill-in:** plays when you press ▼, until the next switch point. See
  [Fill-ins](#fill-ins).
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

The back button **◀** goes back one step; from clip picking, it takes you
back to launch mode. It is dim amber while there is a step to go back to, and
dark in launch mode.

**Hold ◀** for a moment (200 milliseconds or more) before letting go in
fill-in, landing, intro or outro editing, and you jump straight back to
clip picking, ready to pick the next clip.

Like Session, ◀ and ▶ act when you let go of them.

---

## Changing the switch interval

The switch interval is how often Launchnik's switch points come.

1. Press **Session** to enter clip picking.
2. The round button of the current length is bright amber, the others are dim
   amber.
3. Press one to choose its length. Launchnik goes back to launch mode.

| Round button | Length |
|---|---|
| 1 (top) | 16 bars |
| 2 | 8 bars |
| 3 | 4 bars (the default) |
| 4 | 2 bars |
| 5 | 1 bar |
| 6 | half a bar |
| 7 | one beat |
| 8 (bottom) | immediate: no switch points, everything happens at once |

Press the bright one to go back without changing anything. Switch points are
always counted from the start of the song, so changing the length while the
song plays just moves the next switch point.

Nothing shows the length outside clip picking. Glance at the round buttons
in clip picking if you are unsure.

---

## Clearing clips

The clear button is the **2nd round button while you hold Mixer**. Hold
Mixer and press it to enter **clear mode**. Session turns bright, and:

- every pad with a clip flashes red;
- every round button whose scene holds a clip flashes red, also while you
  still hold Mixer. The clear button itself therefore flashes if there are
  clips in scene 2, and is dark otherwise.

Then let go of Mixer and press:

- **a pad** to clear that clip. If it was playing, its track stops at once.
- **a round button** to clear its whole scene.

Launchnik goes back to launch mode. Clearing is one step in Reason's undo
history, and a cleared clip keeps its settings: switch it on again in setup
mode and it comes back as it was. Press the clear button again (Mixer + 2nd
round button), Session or ◀ to leave clear mode without clearing anything.

If a Launchnik Rec'n'Run or Launchnik Lupo is connected and CV output A is
in Rec'n'Run mode, the recording is also deleted on the connected device.

**Undo a recording:** hold Mixer and double-tap the 2nd round button in
launch mode (the second tap within 0.4 seconds) to tell a connected
Launchnik Rec'n'Run or Launchnik Lupo to undo your last recording, as its
UNDO button does. Double-tap again to undo the one before.

> **Careful:** keep Mixer held for **both** taps. Without Mixer, the second
> tap is a press of the scene button, and in clear mode that clears scene 2.

---

## Duplicating clips and scenes

The duplicate button is the **3rd round button while you hold Mixer**. Hold
Mixer and press it to enter **duplicate mode**. Session turns bright.

1. **Pick the source.** Pads with clips flash green, and so do the round
   buttons of scenes with clips, also while you still hold Mixer. Press the
   pad or round button you want to copy, without Mixer.
2. **Pick the destination.** Press where the copy goes: another pad, or
   another round button if you copied a scene. The source is steady green.
   Every place the copy can go to flashes: green where there is a clip
   already, which the copy would replace, and amber where it is empty.

The destination becomes an exact copy of the source: colour, patterns,
values, transitions, fill-in, landing, intro and outro. Whatever it held
before is replaced. Names are not copied. Launchnik then goes back to
launch mode.

Press the duplicate button again (Mixer + 3rd round button), Session or ◀ to
leave without copying.

On a track whose output A is in Rec'n'Run mode, you can only copy a clip to
another pad of the same track, and a connected Rec'n'Run or Lupo device
copies its recording along with it.

---

## Recording clips

With Launchnik Rec'n'Run you can record what you play on a MIDI keyboard
into a clip, all from the Launchpad. Launchnik's README explains how to
connect Rec'n'Run. On the Launchpad you need:

- a **live** track. Hold Mixer. If Stop, Mute or Solo is bright,
  press it again to choose the function live; if all three are dim amber,
  live is chosen already. Then, still holding Mixer, press the track's
  bottom pad, so that it lights bright green.

With output A in Rec'n'Run mode, each clip records into the pattern of its
row; in pattern mode, into the pattern the clip selects.

Launchnik's record button is **▲ while you hold Mixer**. It switches
**record mode** on and off. ▲ shows what is going on, also **without
Mixer**, when it still starts and stops the transport:

| ▲ | with Mixer held | without Mixer |
|---|---|---|
| Record mode is off | dim amber | green, as the play button |
| Record mode is on, the song is stopped | bright red | dim red |
| Record mode is on, the song is playing | bright red | bright red |
| A clip is queued for recording | bright red | bright red |
| A clip is being recorded | flashing red | flashing red |
| The switch interval is shorter than one bar, so nothing can be recorded | dark | green, as the play button |

The pads show which clip it is about: the pad flashes red while its clip is
queued for recording, and is bright red while it is being recorded.

In **record mode**, launching a clip on a live track records into it.
Everything else stays as it is: the other tracks launch as usual, and so do
fill-ins and the interval meter.

1. Hold Mixer and press ▲. ▲ turns bright red.
2. Press the pad to record into, on a live track. It flashes red until
   the next switch point; an empty pad gets a new clip.
3. At the switch point, Rec'n'Run starts recording into the clip. The pad is
   bright red, and ▲ flashes red.
4. At the switch point after that the recording stops, and Rec'n'Run plays
   on what you recorded. The pad is amber and ▲ steady red again: record
   mode is still on, so you can go straight to the next recording.
5. Hold Mixer and press ▲. That switches record mode off.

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
- **End a recording at once.** Make its track not live (hold Mixer and press
  its bottom pad in the function live).
- **Stop a live track.** Use the function **stop** (Mixer + Stop), or make
  the track not live first: in record mode, launching an empty pad records
  into it instead of stopping the track.

You can switch record mode on and off at any time, also in setup mode, but
pads only record in launch mode. If you stop the transport or jump to
another place in the song, the recording ends, but record mode stays on.

Messed up the take? Hold Mixer and double-tap the 2nd round button (see
[Clearing clips](#clearing-clips)). It undoes the recordings of all
the tracks that started at the same switch point.

Remember to click a button on Rec'n'Run (such as KEEP) before you save the
song.

If no track is live, record mode is switched on all the same, and
Launchnik's big display shows a hint, saying what is missing.

---

## Quantising recordings

This is for live tracks recorded with Launchnik Rec'n'Run whose output A is
in Rec'n'Run mode or pattern mode. The quantise button is the **4th round
button while you hold Mixer**.

### Quantising a clip

1. Hold Mixer and press the 4th round button. Session turns bright.
   Pads of live tracks whose clips have a Rec'n'Run pattern flash amber, and so
   do their scenes' round buttons, also while you still hold Mixer.
2. Press a pad to quantise its recording, or, without Mixer, a round button
   to quantise every one in its scene.

To leave without quantising anything, press the quantise button again
(Mixer + 4th round button), Session or ◀.

Rec'n'Run keeps your notes as you played them and quantises them as it
plays them back, so you can change your mind later. Remember to click a
button on Rec'n'Run (such as KEEP) before you save the song.

If no track is live, the quantise button is dark and a press only shows a
hint on Launchnik's big display. A pad of a live track whose output A is
unipolar or bipolar, or whose clip selects no pattern, stays dark, and
pressing it only shows a hint.

### Baking

**Hold Mixer and double-tap the 4th round button** in launch mode (the
second tap within 0.4 seconds, Mixer held for both taps: without it, the
second tap quantises scene 4) to bake the last recording: Rec'n'Run
fixes the notes recorded so far where their quantisation puts them. You
can then quantise the next overdub differently, for example kick drum on
1/4, then hi-hats on 1/8.

### Quantise setup: the default quantisation

1. Press **Session** to enter clip picking.
2. Hold Mixer and press the 4th round button. The button turns bright amber
   (while you hold Mixer).
3. Let go of Mixer. The top two rows of pads are now the settings:

| | Pad 1 | Pads 2–7 | Pad 8 |
|---|---|---|---|
| Row 1 | Triplets on/off | The grid: 1/32, 1/16, 1/8, 1/4, 1/2, 1 bar | OFF / ON / AUTO |
| Row 2 | | The shuffle: 53%, 56%, 60%, 65%, 70%, 75% | Shuffle on/off |

Triplets and shuffle are dim red while off and bright green while on; the
chosen grid and shuffle amount are bright amber, the others dim.

While pad 8 of row 1 is OFF, all the other pads are dark and do nothing, and
so do the shuffle amounts while shuffle is off.

Pad 8 of row 1 steps through OFF (dim red), ON (bright green) and AUTO
(bright amber). With AUTO, new recordings are quantised by themselves once
they are over. ◀, or Mixer + the 4th round button, takes you back to clip
picking; Session takes you back to launch mode.

---

## What the Mini cannot do

A few of Launchnik's features are only on the panel, or only on other
Launchpads:

- **Colours.** The Mini shows neither the colours of the clips nor which step
  of setup mode you are in; see [Three colours](#three-colours).
- **Reason's recording.** The Mini has no button for switching Reason's own
  recording on and off. Mixer + ▲ is Launchnik's record button.
- **Showing a clip without launching it.** On the Launchpad Pro models,
  Shift + pad shows a clip on Launchnik's big display without launching it.
  On the Mini, Mixer is needed for the Shift layer, so this is not available.
  Shift-click the launch button on the panel instead.
- **Clearing and duplicating with patterns.** On a track whose output A is
  in pattern mode, clearing or copying a clip leaves Launchnik Rec'n'Run's
  recording alone on the Mini. To clear or copy the recording along with the
  clip, use the panel (hold the shift key while clicking CLEAR or DUPLICATE)
  or a Launchpad Pro, whose Shift button does the same. Tracks in Rec'n'Run
  mode are not affected: there, the recording is always cleared and copied.
- **Reason's metronome.** Only the Launchpad Pro (the model before the [MK3])
  has a button for it. Use Reason's transport panel.
- **Names, patches and output modes.** Track, clip and scene names, loading
  and saving patches, and the CV output modes on the back panel can only be
  changed with the mouse.
- **Velocity.** The Mini's pads are not velocity sensitive; it makes no
  difference to Launchnik anyway.

---

## Tips for playing live

**Lock the Launchpad to Launchnik.** Normally the Launchpad follows the
track you select in the sequencer. During a gig you will want to select
other tracks, say to play a synth, without losing the Launchpad. Lock the
Launchpad to the Launchnik with Reason's surface locking (in the Options
menu, "Surface Locking…", choose the Launchpad and the Launchnik). It then
controls that Launchnik whatever you select.

**Watch the meter, not the clock.** The round buttons tell you how much
time is left before the next switch point. Queue your next clips while the
meter is green or amber; anything pressed before the red light goes out
makes it.

**Prepare the change, then commit.** Queued clips flash until the switch
point, so you can see what is coming. Got it wrong? Press another pad on
the same track, or the playing pad to cancel.

**Breaks without stress.** Choose mute or solo once, before the song
(Mixer + Mute or Solo). During the song, hold Mixer and tap a track's bottom
pad: with mute it drops out, with solo all the others do. They come back by
themselves at the next switch point, exactly on the downbeat.

**Fill-ins on a single button.** With one-bar pattern on, press ▼ any time
in the last interval before a change, and the fill always plays in the last
bar.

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
- In Settings > MIDI, is "Launchpad Mini for Launchnik" listed and active,
  with input and output set to "Launchpad Mini"?

**The lights flicker, or the pads show something odd.**
Another codec or program is probably using the Launchpad too. In
Settings > MIDI, only "Launchpad Mini for Launchnik" should use its ports.

**The pads do not show my clips' colours.**
The Mini has only red, green and amber lights; see
[Three colours](#three-colours).

**"Launchpad Mini for Launchnik" is not in the list of models.**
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

**The round buttons and the bottom row change colour when I hold Mixer.**
That is the Shift layer showing the buttons it holds. Let go of Mixer to
see the clips and the interval meter again.

**I double-tapped to undo, and scene 2 was cleared.**
Mixer was not held for the second tap. Keep it held for both taps. Undo the
clear in Reason (Edit > Undo) to get the clips back.

---

## Quick reference

```
TOP ROW         ▲         ▼        ◀       ▶       Session   User 1  User 2  Mixer
alone           Play/     Fill-in  Back    Forward Setup     –       –       (Shift)
                Stop
with Mixer      Record    Fill-in  Back    Forward Setup     –       –       –
                mode
▲ light         green: play; red: record mode is on;
                flashing red: recording (also without Mixer, where it is
                dim red while the song is stopped)

ROUND BUTTONS   launch scene 1–8 (top to bottom)
                in clip picking: switch interval 16 / 8 / 4 / 2 / 1 bar, ½ bar, beat, immediate
with Mixer      1st: –   2nd: CLEAR   3rd: DUPLICATE   4th: QUANTISE
                5th: STOP   6th: MUTE   7th: SOLO   8th: –
                (pressing the bright one again: LIVE)

PADS            launch clips (column = track, row = scene)
with Mixer      bottom row: function buttons of tracks 1–8

DOUBLE-TAPS     Mixer + 2nd round button: undo last recording
(Mixer held     Mixer + 4th round button: bake last recording
 for both)

HOLD            ◀ (≥ 0.2 s) in fill-in/landing/intro/outro editing: back to clip picking
```

| Light | Pads | Buttons |
|---|---|---|
| dim amber | a clip that is not playing | can be pressed; Session: launch mode |
| bright amber | a clip that is playing | active; Session: any other mode |
| flashing amber | queued, or playing a fill-in; to quantise; a clip in clip picking; empty, to copy to | a scene to quantise, or an empty one to copy to |
| flashing red | queued for recording; to clear | ▲: recording; a scene to clear |
| bright red | being recorded into | ▲: record mode |
| flashing green | to duplicate; empty in clip picking | a scene to duplicate |

---

*The project maintainer is in no way associated with Novation or Reason
Studios. Company and product names are trademarks of Novation or Reason
Studios.*
