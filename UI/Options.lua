local addonName, ns = ...
local L = ns.L
local UI = ns.UI

-- Mythic Essentials's page in the game's options, under AddOns. Its controls read and
-- write the same saved values as the slash commands, so that both always agree.
--
-- As in Trading Essentials, the page is a canvas of the addon's own, with its own
-- controls: the game's settings objects and their list rows must not be used, as the
-- options panel reuses its rows for the game's own options, and the addon's values
-- would taint them and get actions blocked.

local SCALE_MIN, SCALE_MAX, SCALE_STEP = 50, 200, 5

-- Page, after the options panel's own layout: a title, a button, a divider, then one
-- row per setting, its label on the left half, its control from the middle.
local TITLE_LEFT, TITLE_TOP = 7, -22
local DEFAULTS_WIDTH, DEFAULTS_HEIGHT = 120, 22
local DEFAULTS_RIGHT, DEFAULTS_TOP = -16, -18
local DIVIDER_TOP = -50
local LIST_TOP = -58
local ROW_HEIGHT = 34
local LABEL_LEFT = 24
local CHILD_INDENT = 16
local LABEL_GAP = 12
local CONTROL_OFFSET = -40 -- From the middle of the page.
local SLIDER_WIDTH = 220
local SWATCH_SIZE = 22
local LABEL_COLOR = { 1, 0.82, 0 }
local DISABLED_COLOR = { 0.5, 0.5, 0.5 }

local category = nil
local page = nil
local controls = {}
-- Set while the controls show the saved values, whose changes then come from the
-- addon rather than from the player.
local refreshing = false

local function ScalePercent(scale)
    local percent = math.floor(scale * 100 / SCALE_STEP + 0.5) * SCALE_STEP
    return math.max(SCALE_MIN, math.min(SCALE_MAX, percent))
end

local function FormatPercent(value)
    return string.format("%d%%", math.floor(value + 0.5))
end

local function CopyColor(color)
    return { r = color.r, g = color.g, b = color.b }
end

local function SameValue(a, b)
    if type(a) == "table" and type(b) == "table" then
        return a.r == b.r and a.g == b.g and a.b == b.b
    end
    return a == b
end

-- The settings, in the order of the page. kind: checkbox, slider or color.
-- parent: the setting whose state decides whether this one is usable, and enabledWhen
-- the state it must have (on by default).
local function DefineControls()
    local classColors = {
        kind = "checkbox",
        name = L["Class colours"],
        default = true,
        tooltip = L["Each DPS bar in its player's class colour. Off: every bar in the bar colour."],
        get = function()
            return ns.db.classColors
        end,
        set = function(value)
            ns.db.classColors = value
            UI.Refresh()
        end,
    }
    return {
        {
            kind = "checkbox",
            name = L["Show the window"],
            default = true,
            tooltip = L["Shows or hides the window, like /mye and the minimap icon."],
            get = UI.IsShown,
            set = UI.SetShown,
        },
        {
            kind = "checkbox",
            name = L["Lock the window"],
            default = false,
            tooltip = L["Keeps the window from moving when dragged."],
            get = function()
                return ns.db.locked
            end,
            set = UI.SetLocked,
        },
        {
            kind = "slider",
            name = L["Window scale"],
            default = 100,
            tooltip = L["The window's size, in percent."],
            get = function()
                return ScalePercent(ns.db.scale)
            end,
            set = function(value)
                UI.SetScale(value / 100)
            end,
        },
        {
            kind = "checkbox",
            name = L["Minimap icon"],
            default = true,
            tooltip = L["Shows Mythic Essentials's icon on the edge of the minimap."],
            get = UI.IsMinimapButtonShown,
            set = UI.SetMinimapButtonShown,
        },
        classColors,
        {
            kind = "color",
            name = L["Bar colour"],
            default = function()
                return CopyColor(ns.DEFAULTS.barColor)
            end,
            tooltip = L["The colour of the enemy forces bar, and of the DPS bars when class colours are off."],
            get = function()
                return ns.db.barColor
            end,
            set = function(value)
                ns.db.barColor = CopyColor(value)
                UI.Refresh()
            end,
        },
        {
            kind = "checkbox",
            name = L["Consumables outside heroic"],
            default = false,
            tooltip = L["Shows the players without flask or food everywhere. Off: only in heroic and harder (mythic, Mythic+, heroic and mythic raids)."],
            get = function()
                return ns.db.consumablesEverywhere
            end,
            set = function(value)
                ns.db.consumablesEverywhere = value
                UI.Refresh()
            end,
        },
    }
end

local function DefaultOf(control)
    if type(control.default) == "function" then
        return control.default()
    end
    return control.default
end

local function IsEnabled(control)
    if not control.parent then
        return true
    end
    local wanted = control.enabledWhen
    if wanted == nil then
        wanted = true
    end
    return control.parent.get() == wanted
end

-- Shows the saved values, and greys out what depends on a setting in the other state.
local function RefreshControls()
    if not page then
        return
    end
    refreshing = true
    for _, control in ipairs(controls) do
        local value = control.get()
        local enabled = IsEnabled(control)
        if control.kind == "checkbox" then
            control.widget:SetChecked(value)
        elseif control.kind == "slider" then
            control.widget:SetValue(value)
        else
            control.widget.swatch:SetColorTexture(value.r, value.g, value.b)
        end
        if control.widget.SetEnabled then
            control.widget:SetEnabled(enabled)
        end
        local color = enabled and LABEL_COLOR or DISABLED_COLOR
        control.label:SetTextColor(color[1], color[2], color[3])
    end
    refreshing = false
end

local function Change(control, value)
    if refreshing or SameValue(control.get(), value) then
        return
    end
    control.set(value)
    RefreshControls()
end

-- Every setting back to its default: the page's Defaults button, and the options
-- panel's own when it resets everything. The window's place is left alone.
local function RestoreDefaults()
    for _, control in ipairs(controls) do
        local value = DefaultOf(control)
        if not SameValue(control.get(), value) then
            control.set(value)
        end
    end
    RefreshControls()
end

-- Controls ------------------------------------------------------------------------

local function ShowRowTooltip(row)
    GameTooltip:SetOwner(row, "ANCHOR_TOPLEFT")
    GameTooltip:SetText(row.control.name, 1, 1, 1)
    GameTooltip:AddLine(row.control.tooltip, nil, nil, nil, true)
    GameTooltip:Show()
end

local function CreateCheckbox(row, control)
    local box = CreateFrame("CheckButton", nil, row, "UICheckButtonTemplate")
    box:SetPoint("LEFT", row, "CENTER", CONTROL_OFFSET, 0)
    box:SetScript("OnClick", function(self)
        Change(control, self:GetChecked() and true or false)
    end)
    return box
end

local function CreateSlider(row, control)
    local slider = CreateFrame("Frame", nil, row, "MinimalSliderWithSteppersTemplate")
    slider:SetPoint("LEFT", row, "CENTER", CONTROL_OFFSET, 0)
    slider:SetWidth(SLIDER_WIDTH)
    slider:Init(
        control.get(),
        SCALE_MIN,
        SCALE_MAX,
        (SCALE_MAX - SCALE_MIN) / SCALE_STEP,
        { [MinimalSliderWithSteppersMixin.Label.Right] = FormatPercent }
    )
    slider:RegisterCallback(MinimalSliderWithSteppersMixin.Event.OnValueChanged, function(_, value)
        Change(control, ScalePercent(value / 100))
    end, row)
    return slider
end

-- A square of the colour; clicking it opens the game's colour picker. Cancelling the
-- picker puts the colour back.
local function CreateColor(row, control)
    local button = CreateFrame("Button", nil, row)
    button:SetSize(SWATCH_SIZE, SWATCH_SIZE)
    button:SetPoint("LEFT", row, "CENTER", CONTROL_OFFSET + 4, 0)
    local border = button:CreateTexture(nil, "BACKGROUND")
    border:SetAllPoints()
    border:SetColorTexture(1, 1, 1, 0.9)
    button.swatch = button:CreateTexture(nil, "ARTWORK")
    button.swatch:SetPoint("TOPLEFT", 2, -2)
    button.swatch:SetPoint("BOTTOMRIGHT", -2, 2)
    button:SetScript("OnClick", function()
        local current = CopyColor(control.get())
        ColorPickerFrame:SetupColorPickerAndShow({
            r = current.r,
            g = current.g,
            b = current.b,
            swatchFunc = function()
                local r, g, b = ColorPickerFrame:GetColorRGB()
                Change(control, { r = r, g = g, b = b })
            end,
            cancelFunc = function()
                Change(control, current)
            end,
        })
    end)
    return button
end

local CREATORS = { checkbox = CreateCheckbox, slider = CreateSlider, color = CreateColor }

local function CreateRow(parent, control, top)
    local row = CreateFrame("Frame", nil, parent)
    row:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, top)
    row:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, top)
    row:SetHeight(ROW_HEIGHT)
    row.control = control
    -- Hovering explains the setting, without catching the clicks.
    row:SetMouseMotionEnabled(true)
    row:SetScript("OnEnter", ShowRowTooltip)
    row:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    local indent = control.parent and CHILD_INDENT or 0
    local label = row:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    label:SetPoint("LEFT", row, "LEFT", LABEL_LEFT + indent, 0)
    label:SetPoint("RIGHT", row, "CENTER", CONTROL_OFFSET - LABEL_GAP, 0)
    label:SetJustifyH("LEFT")
    label:SetMaxLines(2)
    label:SetText(control.name)
    control.label = label
    control.widget = CREATORS[control.kind](row, control)
    return row
end

-- Page ----------------------------------------------------------------------------

local function CreatePage()
    page = CreateFrame("Frame")
    page:Hide()

    local title = page:CreateFontString(nil, "ARTWORK", "GameFontHighlightHuge")
    title:SetPoint("TOPLEFT", page, "TOPLEFT", TITLE_LEFT, TITLE_TOP)
    title:SetText("Mythic Essentials")

    local defaults = CreateFrame("Button", nil, page, "UIPanelButtonTemplate")
    defaults:SetSize(DEFAULTS_WIDTH, DEFAULTS_HEIGHT)
    defaults:SetPoint("TOPRIGHT", page, "TOPRIGHT", DEFAULTS_RIGHT, DEFAULTS_TOP)
    defaults:SetText(DEFAULTS or "Defaults") -- The game's own word, translated.
    defaults:SetScript("OnClick", RestoreDefaults)

    local divider = page:CreateTexture(nil, "ARTWORK")
    divider:SetAtlas("Options_HorizontalDivider", true)
    divider:SetPoint("TOP", page, "TOP", 0, DIVIDER_TOP)

    controls = DefineControls()
    local top = -LIST_TOP
    for _, control in ipairs(controls) do
        CreateRow(page, control, -top)
        top = top + ROW_HEIGHT
    end

    page:SetScript("OnShow", RefreshControls)
    -- Called by the options panel: when it shows the page, and when it resets everything.
    page.OnRefresh = RefreshControls
    page.OnDefault = RestoreDefaults
end

-- Shows a change made elsewhere, such as by a slash command, if the page is open.
function UI.RefreshSettings()
    RefreshControls()
end

function UI.OpenSettings()
    if category and Settings and Settings.OpenToCategory then
        Settings.OpenToCategory(category:GetID())
    end
end

-- For the tests: the page's controls, by name.
function UI.GetSettingsControls()
    return controls
end

UI.RestoreDefaults = RestoreDefaults

ns.OnEvent("ADDON_LOADED", function(name)
    if name == addonName and Settings and Settings.RegisterCanvasLayoutCategory then
        CreatePage()
        category = Settings.RegisterCanvasLayoutCategory(page, "Mythic Essentials")
        Settings.RegisterAddOnCategory(category)
    end
end)
