local vars = require("variables")

local startup_commands = {
    -- Hyprland logs to $XDG_RUNTIME_DIR, which is wiped on reboot. Mirror it into the journal so a
    -- freeze leaves evidence: journalctl --user -b -1 -t hyprland-log
    "tail -F -n +1 \"$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/hyprland.log\" | systemd-cat -t hyprland-log",
    "xrandr --output DP-1 --primary",
    -- Wayland clients treat the first announced output as primary, and Qt ticks every animation at
    -- that output's refresh rate. Re-adding DP-2 announces it after DP-1, so the shell animates at 280Hz.
    "hyprctl eval 'hl.monitor({ output = \"DP-2\", disabled = true })' && hyprctl reload;"
        .. " dbus-update-activation-environment --systemd --all"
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
