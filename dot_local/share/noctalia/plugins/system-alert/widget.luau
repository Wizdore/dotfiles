-- Show a value only from these levels up
local CPU, TEMP, MEMORY = 90, 80, 90
-- CPU use must stay high this many checks in a row (2 s apart), so short bursts are ignored
local CPU_CHECKS = 3

local COMMAND = [[
awk '/^cpu /{print $2+$3+$4+$7+$8+$9, $2+$3+$4+$5+$6+$7+$8+$9}' /proc/stat
awk '/^MemTotal/{t=$2} /^MemAvailable/{print int(100*(t-$2)/t)}' /proc/meminfo
cat "$(dirname "$(grep -lx k10temp /sys/class/hwmon/*/name)")/temp1_input"
]]

local lastBusy, lastTotal
local highChecks = 0

noctalia.setUpdateInterval(2000)
barWidget.setVisible(false)

function update()
  noctalia.runAsync(COMMAND, function(result)
    local busy, total, memory, temp = string.match(result.stdout, "(%d+) (%d+)%s+(%d+)%s+(%d+)")
    if not busy then return end
    busy, total, memory, temp = tonumber(busy), tonumber(total), tonumber(memory), math.floor(tonumber(temp) / 1000)

    local cpu = 0
    if lastTotal and total > lastTotal then
      cpu = math.floor(100 * (busy - lastBusy) / (total - lastTotal) + 0.5)
    end
    lastBusy, lastTotal = busy, total
    highChecks = cpu >= CPU and highChecks + 1 or 0

    local children = {}
    local function show(glyph, text)
      table.insert(children, ui.glyph({ name = glyph, size = 14, color = "error" }))
      table.insert(children, ui.label({ text = text, color = "error" }))
    end
    if highChecks >= CPU_CHECKS then show("cpu", cpu .. "%") end
    if temp >= TEMP then show("temperature", temp .. "°C") end
    if memory >= MEMORY then show("device-sd-card", memory .. "%") end

    barWidget.setVisible(#children > 0)
    if #children > 0 then
      table.insert(children, ui.box({ width = 1, height = 16, fill = "outline_variant" }))
      barWidget.render(ui.row({ gap = 6, align = "center" }, children))
      barWidget.setTooltip("CPU, temperature or memory is very high")
    end
  end)
end
