-- OmaRaptor skin theme layer (Winamp-classic contract).
-- Every HUD surface (help, volume, OSD, menus, playlist popups, arm card)
-- reads from theme.current(). apply(id) swaps the whole look in one call.
-- F-22 entries are the live HUD constants so selecting F-22 does not change it.

local M = {}

-- ASS colour helpers store BGR hex, same as omaraptor-hud.lua's bgr().
local function bgr(hex)
  hex = tostring(hex):gsub("^#", "")
  if not hex:match("^%x%x%x%x%x%x$") then hex = "2EE6A6" end
  return hex:sub(5, 6) .. hex:sub(3, 4) .. hex:sub(1, 2)
end

-- RGB tuples from the official 300ZX v4 palette, stored as BGR hex for ASS.
local function rgb(r, g, b)
  return string.format("%02X%02X%02X", b, g, r)
end

-- F-22 = Winamp "Base Skin". Values match the merged live HUD exactly.
local F22 = {
  id = "f22",
  name = "F-22",
  accent_rgb = "2EE6A6",
  accent = bgr("2EE6A6"),           -- A6E62E
  ink = "0D110B",
  err = "757CE0",
  amber = "5AA8C9",                 -- #C9A85A
  tile_green = "6AFF4D",
  tile_core = "E0FFE6",
  tile_gray = "8C8C8C",
  alert = "4848F0",
  rust = "4B64C8",
  rust_core = "C8D2F5",
  neon_core = "EAFFF6",
  body = "E6E6E6",
  foot = "AAAAAA",
  mono = "JetBrainsMono Nerd Font",
  neon = "Share Tech Mono",
  display = "Share Tech Mono",
  prog_stops = {
    { 0, bgr("2EE6A6") }, { 0.40, "FFFFFF" }, { 0.75, "5AA8C9" }, { 1, "4B64C8" },
  },
}

-- 300ZX = official v4 LCD palette + Chakra Petch / VT323.
-- PH (190,218,82), AMB (236,156,52), OLV, GRD, RED.
local ZX = {
  id = "300zx",
  name = "300ZX",
  accent_rgb = "BED652",
  accent = rgb(190, 218, 82),       -- phosphor
  ink = rgb(12, 14, 8),            -- near-black olive
  err = rgb(226, 64, 40),
  amber = rgb(236, 156, 52),
  tile_green = rgb(190, 218, 82),
  tile_core = rgb(232, 240, 180),
  tile_gray = rgb(66, 70, 44),
  alert = rgb(226, 64, 40),
  rust = rgb(226, 64, 40),
  rust_core = rgb(255, 200, 160),
  neon_core = rgb(232, 240, 180),
  body = rgb(220, 210, 160),
  foot = rgb(112, 132, 48),
  mono = "Chakra Petch Medium",
  neon = "VT323",
  display = "VT323",
  prog_stops = {
    { 0, rgb(190, 218, 82) }, { 0.40, "FFFFFF" },
    { 0.75, rgb(236, 156, 52) }, { 1, rgb(226, 64, 40) },
  },
}

local PACK = { f22 = F22, ["300zx"] = ZX }

-- GOLF II. Digifiz lime, teal and red. Assigned onto PACK so the F-22 and
-- 300ZX tables above stay the lines they already were.
local GOLF2 = {
  id = "golf2",
  name = "GOLF II",
  accent_rgb = "C6E646",
  accent = rgb(198, 230, 70),
  ink = rgb(12, 14, 10),
  err = rgb(210, 36, 28),
  amber = rgb(224, 160, 40),
  tile_green = rgb(40, 180, 70),
  tile_core = rgb(210, 240, 190),
  tile_gray = rgb(70, 74, 62),
  alert = rgb(210, 36, 28),
  rust = rgb(210, 36, 28),
  rust_core = rgb(255, 190, 170),
  neon_core = rgb(214, 238, 90),
  body = rgb(180, 190, 150),
  foot = rgb(90, 110, 60),
  mono = "Chakra Petch Medium",
  neon = "VT323",
  display = "VT323",
  prog_stops = {
    { 0, rgb(198, 230, 70) }, { 0.40, "FFFFFF" },
    { 0.75, rgb(224, 160, 40) }, { 1, rgb(210, 36, 28) },
  },
}
PACK.golf2 = GOLF2

local cur = F22

function M.get(id)
  return PACK[id or ""] or F22
end

function M.current()
  return cur
end

function M.apply(id)
  cur = PACK[id] or F22
  return cur
end

M.F22, M.ZX, M.bgr = F22, ZX, bgr
return M
