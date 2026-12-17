local controls = require "src.lpcommon.config.sixteenButtonControls"
local tbl = require "src.lib.table._"

-- The controls of the Launchpad Mini, which came before the [MK3] generation
-- and has sixteen buttons around its pads. They are in the same places as
-- those of the Launchpad Mini [MK3], so the controls are the same (see
-- sixteenButtonControls.lua; the device turns what its surface sends into
-- those numbers). It has no logo that lights up: the Session button, which
-- stands for the setup button, shows the mode colour instead. (The Launchpad
-- MK2 has the same buttons, but controls of its own, see
-- src/lpmk2/config/controls.lua.)
return tbl.merge(controls, {
  logo = controls.setup,
})
