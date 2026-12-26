-- Testumgebung: die BB*- und BLL*-Namen aus Compat_Forever.lua / Lootline_Forever.lua, wie sie im 1.12er Client gelten
-- (reine Weiterleitungen). Erst beim Zugriff aufgeloest, weil jeder Test seine eigenen Ersatzfunktionen spaeter anlegt;
-- fehlt die Ersatzfunktion, ist auch der Name nil - wie im Client.
local alias = {
  BBCreateFrame = "CreateFrame",
  BBGetGlobal = "getglobal",
  BBPlaySound = "PlaySound",
  BBGuildRosterInfo = "GetGuildRosterInfo",
  BBFauxScroll = "FauxScrollFrame_OnVerticalScroll",
  BLLSlotInfo = "GetInventorySlotInfo",
  BLLGetNumTalentTabs = "GetNumTalentTabs",
  BLLGetTalentTabInfo = "GetTalentTabInfo",
  BLLGetNumFactions = "GetNumFactions",
  BLLGetFactionInfo = "GetFactionInfo",
  BLLGetNumAddOns = "GetNumAddOns",
  BLLGetAddOnInfo = "GetAddOnInfo",
}
setmetatable(_G, { __index = function(t, k)
  if alias[k] then return rawget(t, alias[k]) end
end })
BBgfind = string.gfind or string.gmatch
BBFLog = function() end
