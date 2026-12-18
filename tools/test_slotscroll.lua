string.gmatch = nil; select = nil
local function strip(t) t = string.gsub(t, "|c%x%x%x%x%x%x%x%x", ""); return (string.gsub(t, "|r", "")) end
local function newObj(kind)
  local o = { kind = kind, shown = true, h = 0, w = 0, text = "", size = 13, scripts = {}, pts = {} }
  return setmetatable(o, { __index = function(t, k)
    local m = {
      Show = function(self) self.shown = true end, Hide = function(self) self.shown = false end,
      IsShown = function(self) return self.shown end,
      SetHeight = function(self, v) self.h = v end, GetHeight = function(self) return self.h end,
      SetWidth = function(self, v) self.w = v end,
      SetText = function(self, v) self.text = v or "" end,
      SetTexture = function(self, v) self.tex = v end,
      SetFont = function(self, f, s) self.size = s end,
      GetStringWidth = function(self)
        local w = 0
        for line in string.gfind(strip(self.text) .. "\n", "([^\n]*)\n") do
          local lw = string.len(line) * self.size * 0.55
          if lw > w then w = lw end
        end
        return w
      end,
      SetScript = function(self, n, f) self.scripts[n] = f end,
      SetPoint = function(self, a, rel, b, x, y) table.insert(self.pts, { a, x, y }) end,
      ClearAllPoints = function(self) self.pts = {} end,
      CreateTexture = function() return newObj("tex") end,
      CreateFontString = function() return newObj("fs") end,
      SetMinMaxValues = function() end, SetValue = function(self, v) self.val = v end,
    }
    if m[k] then return m[k] end
    if string.find(k, "^%u") then return function() end end
  end })
end
CreateFrame = function(k) return newObj(k) end
GetItemInfo = function() return nil, nil, nil, nil, nil, nil, nil, nil, "Interface\\Icons\\X" end
GetLocale = function() return "deDE" end
GameTooltip = newObj("Tooltip")
GetInventorySlotInfo = function() return 6 end
GetInventoryItemTexture = function() return "Interface\\Icons\\Belt" end
local chat = {}
BananaLootline = { player = { level = 15 } }
dofile("Locale.lua")
local BLL = BananaLootline
BLL.locale = "deDE"
BLL.Print = function(self, m) table.insert(chat, m) end
BLL.Scanner = { GetLines = function() end }
BLL.Weights = { Get = function() return { STA = 1, STR = 1, INT = 0.5, SPI = 0.3, ARMOR = 0.05, AGI = 1 } end }
dofile("UI.lua")
local UI = BLL.UI
UI.frame = newObj("Frame")
UI:BuildDetailPane()
local pane = UI.detail
local sv = pane.slotView
local ok = true
local function check(c, m) if not c then ok = false; print("FEHLER: " .. m) end end

-- Scrollbare Liste in "Pro Item": alle Upgrades statt hoechstens sechs.
-- Ein Jaeger auf Stufe 60 sah fuer seine Distanzwaffe nur ein einziges.
BLL.Gear = { equipped = { RangedSlot = { name = "Dwarven Hand Cannon", quality = 4, stats = { AGI = 5 } } } }
local asked
local many = {}
for i = 1, 23 do
  table.insert(many, { id = 100 + i, name = "Gun " .. i, quality = 3, gain = 50 - i, diff = { AGI = 3 },
                       sources = { { name = "Boss " .. i, chance = 10, zone = "Zone", stype = "U" } } })
end
BLL.Candidates = { pool = {}, Progress = function() return nil end,
  SlotViewAccept = function() return function() return true end end,
  GetUpgrades = function(self, slot, n, accept, scan) asked = { n = n, scan = scan }; return many end }

UI:ShowDetail("RangedSlot")
check(asked.n >= 100, "alle Upgrades angefragt, nicht nur die Zeilenzahl: " .. tostring(asked.n))
check(asked.scan == nil, "kein Abbruch nach 40 Kandidaten bei aktivem Filter")
local rows = table.getn(pane.rows)
check(strip(pane.rows[1].name.text) == "Gun 1", "erste Zeile ist das beste Upgrade")
check(pane.scroll.shown, "Bildlaufleiste sichtbar, wenn mehr als " .. rows)
check(string.find(strip(sv.secUp.right.text), "23 gefunden", 1, true), "Zahl aller Upgrades: " .. strip(sv.secUp.right.text))

-- Mausrad nach unten blaettert eine Zeile weiter
arg1 = -1; pane.wheel()
check(strip(pane.rows[1].name.text) == "Gun 2", "nach einem Schritt steht Gun 2 oben, ist " .. strip(pane.rows[1].name.text))
-- Ganz nach unten: letzte Zeile ist das letzte Upgrade, nicht weiter
arg1 = -100; pane.wheel()
check(strip(pane.rows[rows].name.text) == "Gun 23", "am Ende steht Gun 23 unten")
check(pane.slotOffset == 23 - rows, "Versatz begrenzt")
check(string.find(strip(sv.secUp.right.text), (23 - rows + 1) .. "-23", 1, true), "Bereich angezeigt: " .. strip(sv.secUp.right.text))
-- Und wieder nach oben
arg1 = 100; pane.wheel()
check(pane.slotOffset == 0, "zurueck an den Anfang")

-- Anderer Platz beginnt wieder oben
arg1 = -3; pane.wheel()
BLL.Gear.equipped.MainHandSlot = { name = "Sword", quality = 2, stats = {} }
UI:ShowDetail("MainHandSlot")
check(pane.slotOffset == 0, "neuer Platz beginnt oben")

-- Wenige Upgrades: keine Leiste
local few = { many[1], many[2] }
BLL.Candidates.GetUpgrades = function() return few end
UI:ShowDetail("RangedSlot")
check(not pane.scroll.shown, "bei zwei Upgrades keine Bildlaufleiste")
check(pane.rows[1].shown and pane.rows[2].shown and not pane.rows[3].shown, "zwei Zeilen sichtbar")

print(ok and "ALLE TESTS OK" or "TESTS FEHLGESCHLAGEN")
