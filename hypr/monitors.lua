local headless = require("headless")
local headless_on = headless.active()

if headless_on then
    hl.monitor({
        output = headless.output,
        mode = headless.mode,
        position = "0x0",
        scale = 1,
    })
end

local enabled_outputs = {
    ["DP-1"] = true,
    ["DP-2"] = true,
}

local monitors = {
    {
        output = "DP-1",
        mode = "2560x1440@280",
        position = "0x0",
        scale = "1",
        transform = 0,
        -- cm = "hdr",
        vrr = 2
    },

    {
        output = "DP-2",
        mode = "1920x1080@60",
        position = "2560x0",
        scale = "1",
        transform = 0,
        -- cm = "hdr",
    },
}

for _, monitor in ipairs(monitors) do
    if enabled_outputs[monitor.output] and not headless_on then
        hl.monitor(monitor)
    else
        hl.monitor({
            output = monitor.output,
            disabled = true,
        })
    end
end
