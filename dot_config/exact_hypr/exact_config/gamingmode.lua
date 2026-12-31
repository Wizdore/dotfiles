local GAMING_NAME = "gaming"
local gamingApps = "^(steam_app.*|gamescope|umu-.*|.*\\.exe|com-nuvio-app-MainKt)$"
local gamingWorkspace = "name:gaming"

local HOME_WS     = 1



local HIDE_BAR = "noctalia msg bar-hide"
local SHOW_BAR = "noctalia msg bar-show"

local on_gaming = false

hl.on("workspace.active", function(ws)
    ws = ws or hl.get_active_workspace()
    local now = ws and ws.name == GAMING_NAME

    if now and not on_gaming then
        hl.exec_cmd(HIDE_BAR)
    elseif not now and on_gaming then
        hl.exec_cmd(SHOW_BAR)
    end
    on_gaming = now
end)


hl.on("window.close", function(w)
    if not w.workspace or w.workspace.name ~= GAMING_NAME then return end

    -- any other window still on gaming? then stay
    for _, other in ipairs(hl.get_windows()) do
        if other.address ~= w.address
           and other.workspace
           and other.workspace.name == GAMING_NAME then
            return
        end
    end

    -- only go home if the gaming workspace is the one in view
    local active = hl.get_active_workspace()
    if not active or active.name ~= GAMING_NAME then return end
    hl.dispatch(hl.dsp.focus({ workspace = HOME_WS }))
end)


local function force_fullscreen(w)
    if not w or not w.workspace or w.workspace.name ~= GAMING_NAME then return end
    hl.dispatch(hl.dsp.window.fullscreen({
        window = w,
        mode   = "fullscreen",
        action = "set",
    }))
end

hl.on("window.open", force_fullscreen)
hl.on("window.class", force_fullscreen)
hl.on("window.title", force_fullscreen)
hl.on("window.move_to_workspace", function(w) force_fullscreen(w) end)


hl.window_rule({ match = { content = "game" }, workspace = gamingWorkspace })
hl.window_rule({ match = { class = gamingApps }, workspace = gamingWorkspace })
hl.window_rule({ match = { class = "^(steam)$", title = "^(Friends List)$" }, float = true })
hl.window_rule({
    match = {
        class = "^(steam)$",
        title = "^(Launching\\.{3})$"
    },
    float     = true,
    center    = true,
    workspace = gamingWorkspace,
})
hl.window_rule({
    match = { class = gamingApps },
    fullscreen = true,
})
hl.window_rule({
    match = {
        class         = "^(steam_app.*)$",
        initial_title = "^$",
    },
    float            = true,
    center           = true,
    fullscreen       = false,
    fullscreen_state = 0,
})

-- Let the Steam button bring Big Picture forward, and let Steam hand focus back to the game
hl.window_rule({ match = { class = "^(steam)$", title = "^(Steam Big Picture Mode)$" }, focus_on_activate = true })
hl.window_rule({ match = { class = gamingApps }, focus_on_activate = true })
