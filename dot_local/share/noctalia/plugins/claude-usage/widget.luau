-- save-usage.sh (Claude Code's status line command) writes the numbers this reads.
local COMMAND = "pgrep -x claude >/dev/null && cat ~/.cache/claude-usage.json"

noctalia.setUpdateInterval(3000)
barWidget.setVisible(false)

local function percent(limit)
  if not limit or not limit.used_percentage then return nil end
  -- The window has reset since Claude last reported
  if limit.resets_at and limit.resets_at < os.time() then return 0 end
  return math.floor(limit.used_percentage + 0.5)
end

local function part(name, value)
  local color = value >= 90 and "error" or value >= 70 and "tertiary" or "on_surface"
  return ui.row({ gap = 4, align = "center" }, {
    ui.label({ text = name, color = "on_surface_variant" }),
    ui.label({ text = value .. "%", color = color }),
  })
end

function update()
  noctalia.runAsync(COMMAND, function(result)
    local limits = result.exitCode == 0 and noctalia.json.decode(result.stdout) or {}
    local children, tooltip = { ui.glyph({ name = "sparkles", size = 14, color = "primary" }) }, {}
    for _, window in ipairs({ { "5h", limits.five_hour }, { "7d", limits.seven_day } }) do
      local value = percent(window[2])
      if value then
        table.insert(children, part(window[1], value))
        if window[2].resets_at then
          table.insert(tooltip, { window[1] .. " resets", os.date("%a %H:%M", window[2].resets_at) })
        end
      end
    end
    barWidget.setVisible(#children > 1)
    if #children > 1 then
      table.insert(children, ui.box({ width = 1, height = 16, fill = "outline_variant" }))
      barWidget.render(ui.row({ gap = 8, align = "center" }, children))
      barWidget.setTooltip(tooltip)
    end
  end)
end
