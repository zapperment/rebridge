local const = require "src.lpcommon.config.constants"
local items = require "src.lpcommon.config.items"
local launchnik = require "src.lpcommon.lib.launchnik._"

-- the items of Launchnik by their index, which they only get when the codec
-- is initialised
local itemsByIndex = nil

local function findItem(index)
  if not itemsByIndex then
    itemsByIndex = {}
    for _, item in pairs(items) do
      if item.launchnik then
        itemsByIndex[item.index] = item
      end
    end
  end
  return itemsByIndex[index]
end

-- the settings of the CV outputs the codec keeps, by the kind of their items,
-- which hold all four in one number: the names of the patterns, unipolar
-- values, bipolar values and transitions in the state
local outputSettings = {
  output = { "patterns", "unipolar", "bipolar", "transitions" },
  fillinoutput = { "fillInPatterns", "fillInUnipolar", "fillInBipolar", "fillInTransitions" },
  landingoutput = { "landingPatterns", "landingUnipolar", "landingBipolar", "landingTransitions" },
  introoutput = { "introPatterns", "introUnipolar", "introBipolar", "introTransitions" },
  outrooutput = { "outroPatterns", "outroUnipolar", "outroBipolar", "outroTransitions" },
}

-- the switches of the clips, fill-ins, landings, intros and outros, by the
-- kind of their items, which hold all of them in one number: the names of
-- whether there is one, its colour, its one-bar pattern and whether it has
-- been set up before in the state; a clip has neither of the last two
local switchSettings = {
  switches = { "present", "colours" },
  fillinswitches = { "fillInPresent", "fillInColours", "fillInOneBarPattern", "fillInSetUp" },
  landingswitches = { "landingPresent", "landingColours", "landingOneBarPattern", "landingSetUp" },
  introswitches = { "introPresent", "introColours", "introOneBarPattern", "introSetUp" },
  outroswitches = { "outroPresent", "outroColours", "outroOneBarPattern", "outroSetUp" },
}

-- keeps a copy of what the host reports about Launchnik: whether it is mapped,
-- the setup state, the function, which launch buttons hold a clip, a fill-in,
-- a landing, an intro or an outro, the CV modes, the colours, values and
-- transitions of every clip, fill-in, landing, intro and outro, and the light of every launch
-- button, function button and scene button, of the fill-in button and of the
-- forward button;
-- while no Launchnik is mapped, its items are disabled and count as a new
-- device, so that the pads go dark
local function setState(hostItems)
  local state = launchnik.state
  for _, hostItemIndex in ipairs(hostItems) do
    local item = findItem(hostItemIndex)
    if item then
      local changedItem = remote.get_item_state(hostItemIndex)
      local value = changedItem.is_enabled and changedItem.value or 0
      local kind = item.launchnik.kind
      if kind == "setup" then
        if value ~= state.setup then
          state.setup = value
          state.setupChanged = true
        end
        state.mapped = changedItem.is_enabled
      elseif kind == "function" then
        if value ~= state["function"] then
          state["function"] = value
          state.functionChanged = true
        end
      elseif outputSettings[kind] then
        local names, index, output = outputSettings[kind], item.launchnik.index, item.launchnik.output
        local pattern, unipolar, bipolar, transition = launchnik.press.unpackOutputSettings(value)
        state[names[1]][index][output] = pattern
        state[names[2]][index][output] = unipolar
        state[names[3]][index][output] = bipolar
        state[names[4]][index][output] = transition
      elseif kind == "cvmode" then
        state.cvModes[item.launchnik.track][item.launchnik.output] = value
      elseif switchSettings[kind] then
        local names, index = switchSettings[kind], item.launchnik.index
        local present, colour, oneBarPattern, setUp = launchnik.press.unpackSwitches(value)
        state[names[1]][index] = present
        state[names[2]][index] = colour
        if names[3] then
          state[names[3]][index] = oneBarPattern
          state[names[4]][index] = setUp
        end
      elseif kind == "fillinlight" then
        state.fillInLight = value
      elseif kind == "forwardlight" then
        state.forwardLight = value
      elseif kind == "recordmode" then
        state.recordMode = value == 1
      elseif kind == "record" then
        state.recordPicks[item.launchnik.track] = value
      elseif kind == "recordstate" then
        state.recordState = value
      elseif kind == "duplicate" then
        state.duplicate = value
      elseif kind == "quantisation" then
        state.quantisation = value
      elseif kind == "live" then
        state.live[item.launchnik.track] = value == 1
      elseif kind == "functionlight" then
        if value ~= state.functionLights[item.launchnik.track] then
          state.functionLights[item.launchnik.track] = value
          state.changedFunctionLights[item.launchnik.track] = true
        end
      elseif kind == "scenelight" then
        if value ~= state.sceneLights[item.launchnik.scene] then
          state.sceneLights[item.launchnik.scene] = value
          state.changedSceneLights[item.launchnik.scene] = true
        end
      elseif kind == "light" then
        -- the light itself, and what recording does to the clip on top of it
        local light = value % const.launchButtonLightCount
        state.recordLights[item.launchnik.index] = math.floor(value / const.launchButtonLightCount)
        if light ~= state.lights[item.launchnik.index] then
          state.lights[item.launchnik.index] = light
          state.changedLights[item.launchnik.index] = true
        end
      end
    end
  end
end

return {
  setState = setState,
  -- for tests, which give the items new indices
  forgetItemIndices = function()
    itemsByIndex = nil
  end,
}
