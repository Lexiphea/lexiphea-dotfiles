local vars = require("variables")

local envs = {
    -- Hyprland 0.57's rtkit budget can SIGKILL it during slow display-driver calls.
    -- Workaround until https://github.com/hyprwm/Hyprland/pull/16737 is resolved.
    HYPRLAND_NO_RT = "1",

    NVD_BACKEND = "direct",

    -- Nvidia driver backend.
    LIBVA_DRIVER_NAME = "nvidia",
    __GLX_VENDOR_LIBRARY_NAME = "nvidia",
    __GL_GSYNC_ALLOWED = "1",
    -- __GL_VRR_ALLOWED = "0",

    -- Qt platform.
    QT_QPA_PLATFORM = "wayland",
    QT_QPA_PLATFORMTHEME = "qtengine",

    -- XDG desktop environment.
    XDG_CURRENT_DESKTOP = "Hyprland",
    XDG_SESSION_DESKTOP = "Hyprland",
    XDG_SESSION_TYPE = "wayland",

    HYPRCURSOR_THEME = "Bibata-Modern-Ice",
    HYPRCURSOR_SIZE = "24",

    XCURSOR_THEME = "Bibata-Modern-Ice",
    XCURSOR_SIZE = "24",

    BROWSER = vars.browser,
    -- Terminals get nvim from fish
    EDITOR = "zeditor --wait",
}

for key, value in pairs(envs) do
    hl.env(key, value)
end
