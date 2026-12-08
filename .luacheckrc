-- Luacheck configuration: the WoW client runs Lua 5.1, and every game global the
-- addon touches is declared below, so that a typo or a leaked global is a warning.

std = "lua51"
-- Translations are single strings that cannot be wrapped; StyLua sets the width of code.
max_line_length = false
exclude_files = { ".git/", ".github/", "art/", "Media/" }

-- Globals the addon writes: its saved variables and what the client reads by name.
globals = {
    "MythicEssentialsDB",
    "MythicEssentials_OnAddonCompartmentClick",
    "SLASH_MYTHICESSENTIALS1",
    "SLASH_MYTHICESSENTIALS2",
    "SlashCmdList",
}

-- The game API the addon reads.
read_globals = {
    -- Lua extensions of the client
    "strtrim",

    -- Namespaces and mixins
    "C_ChallengeMode",
    "C_ClassColor",
    "C_DamageMeter",
    "C_ScenarioInfo",
    "C_Timer",
    "C_UnitAuras",
    "Enum",
    "MinimalSliderWithSteppersMixin",
    "Settings",

    -- Functions
    "AbbreviateNumbers",
    "CreateFrame",
    "GetCursorPosition",
    "GetDifficultyInfo",
    "GetInstanceInfo",
    "GetLocale",
    "GetWorldElapsedTime",
    "InCombatLockdown",
    "IsInInstance",
    "issecretvalue",
    "UnitClass",
    "UnitExists",
    "UnitIsConnected",
    "UnitIsVisible",
    "UnitName",

    -- Frames and tables
    "ColorPickerFrame",
    "GameTooltip",
    "Minimap",
    "RAID_CLASS_COLORS",
    "UIParent",

    -- Game strings
    "DEFAULTS",
}

-- The tests run the addon in a fake client they build and inspect through _G.
files["tests/"] = {
    globals = {
        "_G",
        -- Replaced by a test to check how the addon copes without it.
        "C_DamageMeter",
    },
    read_globals = {
        -- The window the addon creates by name.
        "MythicEssentialsWindow",
    },
}
