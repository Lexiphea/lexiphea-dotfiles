local vars = require("variables")

local startup_commands = {
    "xrandr --output DP-1 --primary",
    "dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_DESKTOP XDG_SESSION_TYPE DISPLAY HYPRLAND_INSTANCE_SIGNATURE QT_QPA_PLATFORM QT_QPA_PLATFORMTHEME HYPRCURSOR_THEME HYPRCURSOR_SIZE XCURSOR_THEME XCURSOR_SIZE"
        .. " && systemctl --user start hyprland-session.target xdg-desktop-portal.service hyprpolkitagent caelestia-shell.service",
    "/usr/lib/pam_kwallet_init",
    "[workspace 1 silent] " .. vars.browser,
    "[workspace 6 silent] vesktop",
    "[workspace 6 silent] zapfast",
    "input-remapper-control --command autoload",
    "easyeffects --gapplication-service",
}

hl.on("hyprland.start", function()
    for _, command in ipairs(startup_commands) do
        hl.exec_cmd(command)
    end
end)
