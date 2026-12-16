local test = require "test.lib._"
local lu = test.luaUnit

TestCodecDefinitions = {}

local codecsDir = "src/reason/codecs/novation/"
local mapsDir = "src/reason/maps/novation/"
local lpCodecDefinition = "Launchpad for Launchnik"

-- the Launchpads in the order of the codec definition, with the surface's
-- own name, which the model adds "for Launchnik" to
local launchpads = {
    { code = "LPPMK3", name = "Launchpad Pro [MK3]" },
    { code = "LPP", name = "Launchpad Pro" },
    { code = "LPMMK3", name = "Launchpad Mini [MK3]" },
    { code = "LPX", name = "Launchpad X" },
    { code = "LPM", name = "Launchpad Mini" },
    { code = "LPMK2", name = "Launchpad MK2" },
}

local devSuffix = " (developer version)"

local function read(path)
    local file = assert(io.open(path, "r"))
    local content = file:read "*a"
    file:close()
    return content
end

local function exists(path)
    local file = io.open(path, "r")
    if file then
        file:close()
        return true
    end
    return false
end

-- runs a codec definition in an environment of its own, as Reason does, so
-- that its globals do not leak into the tests
local function load(name)
    local chunk = assert(loadfile(codecsDir .. name .. ".luacodec"))
    local env = {}
    setfenv(chunk, env)
    chunk()
    return env.version, env.remote_supported_control_surfaces()
end

-- the version table of a codec version: dN, while Launchnik is in
-- development, is the third number; a final x.y.z is { x, y, z }
local function versionTable(softwareVersion)
    local major, minor, patch, dev = string.match(softwareVersion, "^(%d+)%.(%d+)%.(%d+)d(%d+)$")
    if major then
        return { tonumber(major), tonumber(minor), tonumber(dev) }
    end
    major, minor, patch = string.match(softwareVersion, "^(%d+)%.(%d+)%.(%d+)$")
    assert(major, "not a codec version: " .. softwareVersion)
    return { tonumber(major), tonumber(minor), tonumber(patch) }
end

function TestCodecDefinitions:testVersionTable()
    lu.assertEquals(versionTable("1.0.0d53"), { 1, 0, 53 })
    lu.assertEquals(versionTable("1.2.0"), { 1, 2, 0 })
    lu.assertError(versionTable, "0.0.1 BETA")
end

function TestCodecDefinitions:testLaunchpadVersionIsTheCodecVersion()
    local const = require "src.lpcommon.config.constants"
    for _, name in ipairs({ lpCodecDefinition, lpCodecDefinition .. ".dev" }) do
        local version = load(name)
        lu.assertEquals(version, versionTable(const.softwareVersion), name)
    end
end

function TestCodecDefinitions:testLaunchpadDevicesShareTheCodecVersion()
    local common = require "src.lpcommon.config.constants"
    for _, launchpad in ipairs(launchpads) do
        local const = require("src." .. string.lower(launchpad.code) .. ".config.constants")
        lu.assertEquals(const.softwareVersion, common.softwareVersion, launchpad.code)
    end
end

function TestCodecDefinitions:testLaunchpadModels()
    local _, surfaces = load(lpCodecDefinition)
    lu.assertEquals(#surfaces, #launchpads)
    for i, launchpad in ipairs(launchpads) do
        local surface = surfaces[i]
        lu.assertEquals(surface.manufacturer, "Novation")
        lu.assertEquals(surface.model, launchpad.name .. " for Launchnik")
        lu.assertEquals(surface.source, launchpad.code .. ".lua")
        lu.assertEquals(surface.picture, launchpad.code .. ".png")
        lu.assertFalse(surface.has_keyboard)
    end
end

-- the dev codec definition is the production one with the developer version
-- of each model, which has the log port in addition
function TestCodecDefinitions:testLaunchpadDevModels()
    local _, surfaces = load(lpCodecDefinition)
    local _, devSurfaces = load(lpCodecDefinition .. ".dev")
    lu.assertEquals(#devSurfaces, #surfaces)
    for i, surface in ipairs(surfaces) do
        local devSurface = devSurfaces[i]
        lu.assertEquals(devSurface.model, surface.model .. devSuffix)
        lu.assertEquals(devSurface.manufacturer, surface.manufacturer)
        lu.assertEquals(devSurface.source, surface.source)
        lu.assertEquals(devSurface.picture, surface.picture)
        lu.assertEquals(devSurface.has_keyboard, surface.has_keyboard)
        lu.assertEquals(devSurface.in_ports, surface.in_ports)
        local outPorts = {}
        for _, port in ipairs(surface.out_ports) do
            table.insert(outPorts, port)
        end
        table.insert(outPorts, { description = "Output (log)" })
        lu.assertEquals(devSurface.out_ports, outPorts)
        lu.assertStrContains(devSurface.setup_info_text, surface.setup_info_text)
    end
end

-- the build takes each model's codec, picture and map from these files
function TestCodecDefinitions:testLaunchpadFilesExist()
    for _, launchpad in ipairs(launchpads) do
        for _, path in ipairs({
            codecsDir .. launchpad.code .. ".lua",
            codecsDir .. launchpad.code .. ".png",
            codecsDir .. launchpad.code .. ".dev.png",
            mapsDir .. launchpad.code .. ".remotemap",
            mapsDir .. launchpad.code .. ".dev.remotemap",
        }) do
            lu.assertTrue(exists(path), path)
        end
    end
end

-- Reason finds a model's map by its model, so they must be the same
function TestCodecDefinitions:testLaunchpadMapsHaveTheModels()
    for _, suffix in ipairs({ "", ".dev" }) do
        local _, surfaces = load(lpCodecDefinition .. suffix)
        for i, launchpad in ipairs(launchpads) do
            local map = read(mapsDir .. launchpad.code .. suffix .. ".remotemap")
            lu.assertStrContains(map, "Control Surface Model\t" .. surfaces[i].model .. "\n")
        end
    end
end

-- each Launchpad had a codec definition of its own before they shared one;
-- with both installed, Reason would list the Launchpad twice
function TestCodecDefinitions:testLaunchpadsHaveNoCodecDefinitionOfTheirOwn()
    for _, launchpad in ipairs(launchpads) do
        for _, suffix in ipairs({ "", ".dev" }) do
            local path = codecsDir .. launchpad.code .. suffix .. ".luacodec"
            lu.assertFalse(exists(path), path)
        end
    end
end
