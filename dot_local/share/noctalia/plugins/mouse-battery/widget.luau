-- Show the level only below this percentage
local LOW = 30

-- The mouse doesn't answer while it sleeps, so the last level is saved and shown instead
local COMMAND = [[
level=$(solaar show 2>/dev/null | grep -m1 -oP 'Battery: \K[0-9]+(?=%)')
[ -n "$level" ] && echo "$level" > ~/.cache/mouse-battery
cat ~/.cache/mouse-battery
]]

noctalia.setUpdateInterval(300000)
barWidget.setVisible(false)

function update()
  noctalia.runAsync(COMMAND, function(result)
    local value = tonumber(result.stdout)
    local low = value ~= nil and value < LOW
    barWidget.setVisible(low)
    if not low then return end
    barWidget.render(ui.row({ gap = 6, align = "center" }, {
      ui.glyph({ name = "mouse", size = 14, color = "error" }),
      ui.label({ text = value .. "%", color = "error" }),
      ui.box({ width = 1, height = 16, fill = "outline_variant" }),
    }))
    barWidget.setTooltip("Mouse battery")
  end, 20000) -- Solaar takes about 7 seconds; the default limit is 5
end

update()
