-- Montior wiki https://wiki.hypr.land/Configuring/Basics/Monitors/

hl.monitor({
    output    = "",
    mode      = "preferred",
    position  = "auto",
    scale     = 1,
})

-- Turn the laptop screen off while the lid is closed and another monitor is connected
local LAPTOP = "eDP-1"

local function lid_closed()
    local f = io.open("/proc/acpi/button/lid/LID/state")
    if not f then return false end
    local state = f:read("a")
    f:close()
    return state:find("closed") ~= nil
end

local function update_laptop_screen()
    local laptop_on, external = false, false
    for _, m in ipairs(hl.get_monitors()) do
        if m.name == LAPTOP then
            laptop_on = true
        elseif not m.name:find("^FALLBACK") and not m.name:find("^HEADLESS") then
            external = true
        end
    end

    local want_on = not (lid_closed() and external)
    if want_on == laptop_on then return end
    hl.monitor({ output = LAPTOP, mode = "preferred", position = "auto", scale = 1, disabled = not want_on })
end

-- Short delay so the monitor list and lid state have settled
local function schedule_update()
    hl.timer(update_laptop_screen, { timeout = 500, type = "oneshot" })
end

for _, event in ipairs({ "hyprland.start", "config.reloaded", "monitor.added", "monitor.removed" }) do
    hl.on(event, schedule_update)
end
hl.bind("switch:Lid Switch", schedule_update, { locked = true })
