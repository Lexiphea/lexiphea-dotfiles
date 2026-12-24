-- Headless mode (e.g. for Steam Remote Play): swaps the physical outputs for a virtual one.
-- State lives in Hyprland's runtime dir, so logging out or rebooting returns to normal mode.
local M = { output = "HEADLESS", mode = "2560x1440@144" }

local marker = ("%s/hypr/%s/headless"):format(
    os.getenv("XDG_RUNTIME_DIR"),
    os.getenv("HYPRLAND_INSTANCE_SIGNATURE")
)

local idle_inhibitor = "~/.local/bin/caelestia shell idleInhibitor "

-- Caelestia loses track of its screens when the outputs are swapped (bar and launcher stop drawing),
-- so restart it once the new outputs are in place. Runs last so the inhibitor IPC still reaches it.
-- The lock screen goes with the shell, so a locked session is locked again.
local restart_shell = "; sleep 1; if test \"$(hyprctl locked)\" = false; then ~/Scripts/restart_caelestia.sh;"
    .. " else ~/Scripts/restore_hyprland_session.sh; fi"

-- Returns the marker's contents, or nil when headless mode is off.
local function read_marker()
    local file = io.open(marker, "r")
    if not file then
        return nil
    end
    local text = file:read("a")
    file:close()
    return text
end

function M.active()
    return read_marker() ~= nil
end

-- Keeps Caelestia's idle inhibitor on while headless. If headless mode is what turned it on, the
-- marker says "inhibit" and leaving turns it off again; otherwise it's left as the user had it.
-- monitors.lua and windowrules.lua read active() on reload.
function M.toggle()
    local contents = read_marker()
    if contents then
        local release = contents:find("inhibit") and " && " .. idle_inhibitor .. "disable" or ""
        os.remove(marker)
        -- Restore the physical outputs before removing the last remaining one.
        hl.exec_cmd("hyprctl reload && hyprctl output remove " .. M.output .. release .. restart_shell)
    else
        io.open(marker, "w"):close()
        -- `test`, not `[`: exec_cmd reads a leading [...] as window rules.
        hl.exec_cmd(("test \"$(%sisEnabled)\" = true || { %senable && echo inhibit > '%s'; };"
            .. " hyprctl output create headless %s && hyprctl reload%s"):format(idle_inhibitor, idle_inhibitor, marker, M.output, restart_shell))
    end
end

return M
