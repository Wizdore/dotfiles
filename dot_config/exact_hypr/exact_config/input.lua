-- Input configuration

hl.config({
    input = {
	accel_profile = "flat",
	kb_layout = "us",
	kb_options = "caps:swapescape",
    },
})

hl.device({
  name = "syna3501:00-06cb:cfc5-touchpad",
  sensitivity = 1.0,  -- range -1.0 to 1.0, 0 = default
  clickfinger_behavior = true,
  scroll_factor = 0.9,
})

hl.device({
    name = "logitech-usb-receiver-mouse",
    sensitivity = 1,
})

hl.device({
    name = "keychron-k3-pro-keyboard",
    kb_options = "",
})

hl.gesture({ fingers = 4, direction = "horizontal", action = "workspace" })
hl.gesture({ fingers = 3, direction = "down",       action = "close" })
hl.gesture({ fingers = 3, direction = "up",         action = "fullscreen" })
hl.gesture({ fingers = 3, direction = "left",       action = "float" })
