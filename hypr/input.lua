hl.config({
    input = {
        kb_layout = "us",
        kb_variant = "",
        kb_model = "",
        kb_options = "",
        kb_rules = "",

        follow_mouse = 1,

        accel_profile           = "flat",
        sensitivity             = 0,
        repeat_rate             = 25,
        emulate_discrete_scroll = 1,
        scroll_factor           = 1,

        touchpad = {
            natural_scroll = false,
        },
    },
})

hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "workspace",
})
