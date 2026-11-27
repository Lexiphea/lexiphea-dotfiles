local headless = require("headless")
local headless_on = headless.active()
local gaming_monitor = headless_on and headless.output or "DP-1"

local games = "^((?i)steam_app_.*|lutris-game_class|gamescope|Minecraft.*|com.heroicgameslauncher.hgl)$"

local workspace_rules = {
    { workspace = "1", monitor = gaming_monitor, default = true },
    { workspace = "6", monitor = headless_on and headless.output or "DP-2", default = not headless_on },
    { workspace = "special:gaming", monitor = gaming_monitor, no_shadow = true, layout = "master" },
}

local layer_rules = {
    {
        name = "vicinae-blur",
        match = { namespace = "vicinae" },
        blur = true,
        ignore_alpha = 0,
    },

    {
        name = "vicinae-no-animation",
        match = { namespace = "vicinae" },
        no_anim = true,
    }
}

local window_rules = {
    {
        name = "kitty_tile_rule",
        match = { class = "^(kitty)$" },
        tile = true,
    },

    {
        name = "codex_opacity_rule",
        match = { class = "^Codex$", title = "^Codex$" },
        opacity = "0.99 override 0.95",
    },

    {
        name = "gaming_workspace_rule",
        match = { class = games },
        workspace = "special:gaming",
        content = "game",
        idle_inhibit = "fullscreen",
        no_anim = true,
        no_blur = true,
        no_shadow = true,
        allows_input = true,
        rounding = 0,
        immediate = true,
        border_size = 0,
        monitor = gaming_monitor,
    },

    {
        name = "maximize_rule",
        match = { class = ".*" },
        suppress_event = "maximize",
    },

    {
        name = "dragging_rule",
        match = {
            class = "^$",
            title = "^$",
            xwayland = true,
            float = true,
            fullscreen = false,
            pin = false,
        },
        no_focus = true,
    },
}

-- Keep Caelestia's idle lock/DPMS timers from interrupting headless mode.
-- Needs at least one mapped window, e.g. Steam.
if headless_on then
    table.insert(window_rules, {
        name = "headless_awake",
        match = { class = ".*" },
        idle_inhibit = "always",
    })
end

for _, rule in ipairs(workspace_rules) do
    hl.workspace_rule(rule)
end

for _, rule in ipairs(layer_rules) do
    hl.layer_rule(rule)
end

for _, rule in ipairs(window_rules) do
    hl.window_rule(rule)
end
