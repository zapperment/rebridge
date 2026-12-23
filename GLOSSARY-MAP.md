# Glossary Map

## Glossaries

- [Launch Control XL3](./src/lcxl3/GLOSSARY.md): maps the surface's encoders,
  faders and buttons to the parameters of many Reason devices, page by page
- [Launchpad Pro [MK3]](./src/lppmk3/GLOSSARY.md): makes the surface's pads and
  buttons stand for the launch, stop, scene, setup and back buttons of the Launchnik
  rack extension
- [Launchpad Pro](./src/lpp/GLOSSARY.md): does the same with the original
  Launchpad Pro, which came before the [MK3], using the [MK3]'s vocabulary
- [Launchpad Mini [MK3]](./src/lpmmk3/GLOSSARY.md): does the same with the
  Launchpad Mini [MK3], which has so few buttons that some of Launchnik's are
  on its Shift layer
- [Launchpad X](./src/lpx/GLOSSARY.md): does the same with the Launchpad X,
  which has the pads and buttons of the Mini [MK3] under other captions,
  with a Shift layer of its own
- [Launchpad Mini](./src/lpm/GLOSSARY.md): does the same with the
  Launchpad Mini, which has a Shift layer of its own, numbers its buttons in
  its own way and has lights of three colours only
- [Launchpad MK2](./src/lpmk2/GLOSSARY.md): does the same with the Launchpad
  MK2, which has the buttons of the Mini and the colours of the later
  Launchpads, with a Shift layer of its own

## Relationships

- **Launch Control XL3 ↔ the Launchpads**: independent codecs that share only
  generic library code.
- **The Launchpads among themselves**: one codec, in `src/lpcommon`, made
  for each surface from what sets it apart (`device.lua` in `src/lpp`,
  `src/lppmk3`, `src/lpmmk3`, `src/lpx`, `src/lpm` and `src/lpmk2`): its
  controls, how it lights them and how it is switched to and from the layout the codec uses.
  A surface with fewer buttons than Launchnik puts controls on its Shift
  layer (`src/lpcommon/lib/surface/shiftLayer.lua`). One codec definition
  (`src/reason/codecs/novation/Launchpad for Launchnik.luacodec`) lists the
  models of all of them, so they are built, installed and released together,
  with one codec version (`src/lpcommon/config/constants.lua`).
- **Launchpad Mini ↔ the later Launchpads**: controls of its own
  (`src/lpm/config/controls.lua`), with the clear and duplicate buttons in
  its top row rather than on its Shift layer. The Mini's device
  turns its own numbers into the places the codec knows, and the codec's
  palette colours into red, amber and green (`src/lpm/lib/midi`).
- **Launchpad MK2 ↔ Launchpad Mini**: the same buttons, without a logo that
  lights up, but other controls: the MK2 has its clear, duplicate and quantise
  buttons on its Shift layer (`src/lpmk2/config/controls.lua`).
  The MK2's device turns the control changes of its top row into the places
  the codec knows (`src/lpmk2/lib/midi`); its colours are the codec's own.
- **Launchpad X ↔ Launchpad MK2**: the same Shift layer
  (`src/lpx/config/controls.lua`), except that the X has a button of its own
  for Launchnik's record button. Shift is Custom on the X, Mixer on the MK2.
- **Launchpad Mini [MK3] ↔ Launchpad X**: the same device, made by
  `src/lpcommon/sixteenButtonDevice.lua`, but for its name, the header of its
  system exclusive messages and its controls.
- **Launchpad Mini [MK3] ↔ Launchpad MK2**: similar Shift layers, with the
  clear, duplicate, quantise and record buttons in the same places
  (`src/lpmmk3/config/controls.lua`). The Mini [MK3] has one function cycle
  button instead of function select buttons, and its buttons that stand for nothing on the Shift layer
  are dark.
- **The Launchpads → Launchnik**: the codec borrows Launchnik's vocabulary
  and follows its Remote items; Launchnik's glossary and decision records live
  in its own repository (https://github.com/zapperment/launchnik).
- Decisions under `docs/adr` belong to the Launch Control XL3 context.
