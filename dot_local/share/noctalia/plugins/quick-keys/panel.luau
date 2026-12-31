-- Press a letter, or move with arrows / Ctrl+HJKL and press Enter.
-- Items with a "toggle" show their state and keep the panel open.
local COLUMNS = 2
local selected = 1
local states = {}

local function msg(...)
  return { "noctalia", "msg", ... }
end

local items = {
  { key = "w", glyph = "wifi", label = "Wi-Fi", cmd = msg("panel-open", "control-center", "network") },
  { key = "b", glyph = "bluetooth", label = "Bluetooth", cmd = msg("panel-open", "control-center", "bluetooth") },
  { key = "a", glyph = "volume", label = "Audio", cmd = msg("panel-open", "control-center", "audio") },
  { key = "c", glyph = "calendar", label = "Calendar", cmd = msg("panel-open", "control-center", "calendar") },
  { key = "e", glyph = "battery", label = "Battery", cmd = msg("panel-open", "control-center", "power") },
  { key = "m", glyph = "activity", label = "System monitor", cmd = msg("panel-open", "control-center", "system") },
  { key = "d", glyph = "bell-off", label = "Do not disturb", toggle = "dnd", cmd = msg("notification-dnd-toggle") },
  { key = "n", glyph = "moon", label = "Night light", toggle = "night", cmd = msg("nightlight-toggle") },
  { key = "k", glyph = "coffee", label = "Keep awake", toggle = "awake", cmd = msg("caffeine-toggle") },
  { key = "p", glyph = "gauge", label = "Power profile", toggle = "profile", cmd = msg("power-cycle") },
  { key = "s", glyph = "zzz", label = "Suspend", cmd = msg("session", "lock-and-suspend") },
}

local activate

local function tile(index, item)
  local state = states[item.toggle or ""]
  local color = state == "On" and "primary" or "on_surface"
  return ui.row({
    key = item.key, flexGrow = 1, minWidth = 270, height = 48, gap = 12, paddingH = 12, align = "center",
    fill = "surface_container", radius = 8, borderWidth = 2,
    border = index == selected and "primary" or "surface_container",
    onClick = function() activate(index) end,
  }, {
    ui.row({ width = 28, height = 28, fill = "primary", radius = 6, align = "center", justify = "center" }, {
      ui.label({ text = string.upper(item.key), color = "on_primary", fontWeight = "bold" }),
    }),
    ui.glyph({ name = item.glyph, size = 18, color = color }),
    ui.label({ text = item.label, flexGrow = 1 }),
    ui.label({ text = state or "", fontSize = 12, color = color }),
  })
end

local function draw()
  local rows = { ui.label({ text = "Quick keys", fontSize = 16, fontWeight = "bold" }) }
  for i = 1, #items, COLUMNS do
    local row = {}
    for j = i, math.min(i + COLUMNS - 1, #items) do
      table.insert(row, tile(j, items[j]))
    end
    table.insert(rows, ui.row({ key = "row-" .. i, gap = 8 }, row))
  end
  table.insert(rows, ui.label({
    text = "Letter to run  ·  Arrows or Ctrl+HJKL, then Enter  ·  Esc to close",
    fontSize = 11, color = "on_surface_variant",
  }))
  panel.render(ui.column({ gap = 8 }, rows))
end

local function refresh()
  local script = [[
    noctalia msg notification-dnd-status
    systemd-inhibit --list --no-pager --no-legend | grep -qE '^noctalia .* idle +Caffeine' && echo on || echo off
    powerprofilesctl get
  ]]
  noctalia.runAsync(script, function(result)
    local lines = string.split(result.stdout, "\n")
    states.dnd = lines[1] == "on" and "On" or "Off"
    states.awake = lines[2] == "on" and "On" or "Off"
    states.profile = lines[3]
    states.night = noctalia.nightlight.state().enabled and "On" or "Off"
    draw()
  end)
end

activate = function(index)
  local item = items[index]
  selected = index
  if item.toggle then
    noctalia.runAsync(item.cmd, refresh)
    draw()
  else
    panel.close()
    noctalia.runAsync(item.cmd)
  end
end

local moves = {
  Up = -COLUMNS, ["ctrl+k"] = -COLUMNS, Down = COLUMNS, ["ctrl+j"] = COLUMNS,
  Left = -1, ["ctrl+h"] = -1, Right = 1, ["ctrl+l"] = 1,
}

function onOpen()
  selected = 1
  draw()
  refresh()
end

function onKey(chord, pressed)
  if not pressed then return end
  if chord == "Return" or chord == "KP_Enter" then
    activate(selected)
  elseif chord == "Tab" then
    selected = selected % #items + 1
    draw()
  elseif moves[chord] then
    -- Down from the right column still reaches the single tile in the last row
    local target = selected + moves[chord]
    if moves[chord] == COLUMNS and target == #items + 1 then target = #items end
    if target >= 1 and target <= #items then selected = target end
    draw()
  else
    for index, item in ipairs(items) do
      if item.key == chord then activate(index) end
    end
  end
end
