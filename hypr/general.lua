-----------------------
---- LOOK AND FEEL ----
-----------------------

-- Refer to https://wiki.hypr.land/Configuring/Variables/
hl.config({
    general = {
        gaps_in  = 8,
        gaps_out = 12,

        border_size = 0,

        -- Set to true to enable resizing windows by clicking and dragging on borders and gaps
        resize_on_border = true,

        -- Please see https://wiki.hypr.land/Configuring/Tearing/ before you turn this on
        allow_tearing = true,

        layout = "scrolling",
    },

    decoration = {
        rounding       = 4,
        rounding_power = 4,

        -- Change transparency of focused and unfocused windows
        active_opacity   = 1,
        inactive_opacity = 1,

        -- shadow = {
        --     enabled      = true,
        --     range        = 8,
        --     render_power = 1,
        --     color        = 0xee1a1a1a,
        -- },

        blur = {
            enabled           = true,
            size              = 6,
            passes            = 2,
            vibrancy          = 0.1696,
            vibrancy_darkness = 0.8,
        },
    },

    animations = {
        enabled = true,
    },

    misc = {
        force_default_wallpaper   = -1,    -- Set to 0 or 1 to disable the anime mascot wallpapers
        disable_hyprland_logo     = false, -- If true disables the random hyprland logo / anime girl background. :(
        vrr                       = 2,
        mouse_move_enables_dpms   = false,
        allow_session_lock_restore = true,
        key_press_enables_dpms    = true,
    },

    render = {
        cm_enabled  = true,
        cm_auto_hdr = false,
    },

    cursor = {
        no_hardware_cursors = 0,
    },
})

-- Default curves, see https://wiki.hypr.land/Configuring/Animations/#curves
local bezier_curves = {
    { "easeOutQuint",   { 0.23, 1 },    { 0.32, 1 } },
    { "easeInOutCubic", { 0.65, 0.05 }, { 0.36, 1 } },
    { "linear",         { 0, 0 },       { 1, 1 } },
    { "almostLinear",   { 0.5, 0.5 },   { 0.75, 1 } },
    { "quick",          { 0.15, 0 },    { 0.1, 1 } },
    { "easeOutQuart",   { 0.25, 1 },    { 0.5, 1 } },
    { "easeOutExpo",    { 0.16, 1 },    { 0.3, 1 } },
}

for _, curve in ipairs(bezier_curves) do
    hl.curve(curve[1], {
        type = "bezier",
        points = { curve[2], curve[3] },
    })
end

-- Default animations, see https://wiki.hypr.land/Configuring/Animations/
local animations = {
    { leaf = "global",        enabled = true, speed = 10,   bezier = "default" },
    { leaf = "border",        enabled = true, speed = 5.39, bezier = "easeOutQuint" },
    { leaf = "windows",       enabled = true, speed = 2.79, bezier = "easeOutQuint" },
    { leaf = "windowsIn",     enabled = true, speed = 4.1,  bezier = "easeOutQuint", style = "popin 67%" },
    { leaf = "windowsOut",    enabled = true, speed = 1.49, bezier = "linear",       style = "popin 67%" },
    { leaf = "windowsMove",   enabled = true, speed = 1.49, bezier = "linear",       style = "slide top 67%" },
    { leaf = "fadeIn",        enabled = true, speed = 1.73, bezier = "almostLinear" },
    { leaf = "fadeOut",       enabled = true, speed = 1.46, bezier = "almostLinear" },
    { leaf = "fade",          enabled = true, speed = 3.03, bezier = "quick" },
    { leaf = "layers",        enabled = true, speed = 3.81, bezier = "easeOutQuint" },
    { leaf = "layersIn",      enabled = true, speed = 4,    bezier = "easeOutQuint", style = "fade" },
    { leaf = "layersOut",     enabled = true, speed = 1.5,  bezier = "linear",       style = "fade" },
    { leaf = "fadeLayersIn",  enabled = true, speed = 1.79, bezier = "almostLinear" },
    { leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear" },
    { leaf = "workspaces",    enabled = true, speed = 1.94, bezier = "easeOutQuart", style = "slidevertfade top 30%" },
    { leaf = "workspacesIn",  enabled = true, speed = 2.21, bezier = "easeOutExpo",  style = "fade" },
    { leaf = "workspacesOut", enabled = true, speed = 2.94, bezier = "easeOutExpo",  style = "fade" },
    { leaf = "zoomFactor",    enabled = true, speed = 7,    bezier = "quick" },
}

for _, animation in ipairs(animations) do
    hl.animation(animation)
end
