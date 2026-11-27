-- Headless mode (e.g. for Steam Remote Play): swaps the physical outputs for a virtual one.
-- State lives in Hyprland's runtime dir, so logging out or rebooting returns to normal mode.
local M = { output = "HEADLESS", mode = "2560x1440@144" }

local marker = ("%s/hypr/%s/headless"):format(
    os.getenv("XDG_RUNTIME_DIR"),
    os.getenv("HYPRLAND_INSTANCE_SIGNATURE")
)

function M.active()
    local file = io.open(marker, "r")
    if not file then
        return false
    end
    file:close()
    return true
end

-- monitors.lua and windowrules.lua read active() on reload.
function M.toggle()
    if M.active() then
        os.remove(marker)
        -- Restore the physical outputs before removing the last remaining one.
        hl.exec_cmd("hyprctl reload && hyprctl output remove " .. M.output)
    else
        io.open(marker, "w"):close()
        hl.exec_cmd("hyprctl output create headless " .. M.output .. " && hyprctl reload")
    end
end

return M
