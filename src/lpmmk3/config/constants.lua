local const = require "src.lpcommon.config.constants"
local tbl = require "src.lib.table._"

return tbl.merge(const, {
  sysexHeader = "f0 00 20 29 02 0d",
})
