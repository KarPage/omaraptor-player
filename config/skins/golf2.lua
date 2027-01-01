-- GOLF II 0.2.4. VW Golf MK2 GTI 16V VDO Digifiz, drawn for Bobi.
-- A low cluster along the bottom (about the F-22 bar's height): the curved bar
-- graph is the sound visualizer, the 1-8 scale under it is the seek timeline,
-- the big LCD is elapsed time with the countdown under it, the clock is 12 h.
-- Design space is 1600x900, scaled uniformly and anchored to the bottom edge.
-- Geometry is emitted at quarter-pixel precision (\p3), so slanted segments
-- and bar tops are anti-aliased by libass instead of snapped to whole pixels.
-- The face, ghosts, legends and key caps are one cached overlay. Lit segments,
-- bars, digits, lamps and pressed keys are a second overlay, resubmitted only
-- when their signature changes. No per-frame blur. @g2band is an 8-band
-- side chain (threads=1, measure_overall=none, asetnsamples=2048); the program
-- is copied through bit-exact. Do not register "omaraptor-hud". dofile'd.

local utils = require "mp.utils"
local msg = require "mp.msg"

local Z = {}
local F = {}
local M = {}

local function bgr(r, g, b)
  return string.format("%02X%02X%02X", b, g, r)
end

function F.boot()
  Z.ver = "0.2.4"
  Z.DW, Z.DH = 1600, 900
  Z.s, Z.ox, Z.oy = 1, 0, 0
  Z.sw, Z.sh = 1600, 900
  Z.font = "Chakra Petch Medium"
  Z.font_sb = "Chakra Petch SemiBold"
  Z.font_b = "Chakra Petch Bold"
  Z.font_t = "VT323"
  Z.tick_cw, Z.tick_speed = 7.5, 40
  Z.legend_exact = "Bobi's Golf 2 GTi Mk2"
  Z.legend_caps = "BOBI'S GOLF 2 GTI MK2"
  local ded = (os.getenv("OMARAPTOR_GOLF2_DEDICATION") or "b"):lower()
  if ded ~= "a" and ded ~= "b" and ded ~= "off" then ded = "b" end
  Z.dedication = ded
  local badge = (os.getenv("OMARAPTOR_GOLF2_BADGE") or "vw"):lower()
  Z.badge = (badge == "neutral") and "neutral" or "vw"
  Z.amber = os.getenv("OMARAPTOR_GOLF2_AMBER") == "1"
  Z.caps = os.getenv("OMARAPTOR_GOLF2_CAPS") == "1"
  local phase = (os.getenv("OMARAPTOR_GOLF2_PHASE") or ""):lower()
  if phase == "test" or phase == "bobi" or phase == "run" then Z.phase_lock = phase end
  if Z.caps then Z.legend_text = Z.legend_caps
  elseif Z.dedication == "off" then Z.legend_text = ""
  else Z.legend_text = Z.legend_exact end
  Z.auto = true
  Z.mode = "FULL"
  Z.samples = {}
  Z.fired = {}
  Z.press_down, Z.press_up = {}, {}
  Z.NV = 48
  Z.vis, Z.pk, Z.pk_t = {}, {}, {}
  local i = 1
  while i <= Z.NV do Z.vis[i], Z.pk[i], Z.pk_t[i] = 0, 0, 0; i = i + 1 end
  Z.seg = {
    ["0"] = "abcdef", ["1"] = "bc", ["2"] = "abdeg", ["3"] = "abcdg",
    ["4"] = "bcfg", ["5"] = "acdfg", ["6"] = "acdefg", ["7"] = "abc",
    ["8"] = "abcdefg", ["9"] = "abcdfg",
    -- bOBI: lowercase b, O as 0, b again, I as 1. Unlit segments stay ghost.
    b = "cdefg", o = "abcdef", i = "bc", ["-"] = "g", [" "] = "",
  }
  local lime, teal, red = bgr(214, 238, 90), bgr(61, 206, 160), bgr(232, 40, 28)
  local amber, orange = bgr(236, 172, 46), bgr(230, 116, 26)
  local green, blue = bgr(52, 206, 96), bgr(52, 132, 236)
  if Z.amber then
    lime, teal, green, blue, orange = amber, amber, amber, amber, amber
  end
  Z.pal = {
    face = bgr(6, 9, 7),
    glass_hi = bgr(170, 200, 180),
    bezel = bgr(30, 31, 30),
    bezel_top = bgr(44, 45, 43),
    bezel_hi = bgr(96, 98, 92),
    bezel_lo = bgr(8, 8, 8),
    edge = bgr(0, 0, 0),
    lcd_edge = bgr(26, 34, 24),
    lime = lime, teal = teal, red = red, amber = amber,
    orange = orange, green = green, blue = blue,
    -- Ghosts stay faint (the 0.1.1 level) so lit digits clearly pop.
    ghost = Z.amber and bgr(44, 36, 18) or bgr(26, 38, 28),
    ghost_dim = Z.amber and bgr(26, 22, 12) or bgr(16, 24, 18),
    ghost_icon = Z.amber and bgr(96, 74, 30) or bgr(62, 84, 56),
    ghost_win = Z.amber and bgr(60, 44, 16) or bgr(30, 46, 30),
    legend = Z.amber and bgr(178, 146, 72) or bgr(150, 162, 124),
    legend_dim = Z.amber and bgr(110, 90, 46) or bgr(88, 98, 76),
    -- 0.2.5: bright printed-legend ink for small captions (reads from a distance).
    label = Z.amber and bgr(232, 204, 132) or bgr(214, 226, 186),
    win = Z.amber and bgr(30, 22, 8) or bgr(8, 30, 26),
    rule = Z.amber and bgr(84, 66, 32) or bgr(40, 58, 40),
    key_side = bgr(22, 23, 22),
    key = bgr(56, 58, 55),
    key_top = bgr(70, 72, 68),
    key_hi = bgr(140, 142, 134),
    key_lo = bgr(14, 14, 13),
    key_ink = bgr(240, 242, 232),
    key_down = bgr(36, 37, 35),
    silver = bgr(196, 200, 192),
    cut = bgr(6, 9, 7),
    black = bgr(0, 0, 0),
    lime_dim = Z.amber and bgr(140, 100, 28) or bgr(90, 130, 50),
    teal_hi = Z.amber and bgr(220, 180, 90) or bgr(180, 230, 220),
    vol_g = Z.amber and bgr(80, 56, 16) or bgr(16, 36, 18),
    vol_a = Z.amber and bgr(90, 50, 12) or bgr(42, 28, 10),
    vol_r = Z.amber and bgr(80, 24, 12) or bgr(42, 12, 10),
    sys_dim = Z.amber and bgr(40, 32, 16) or bgr(14, 28, 30),
    lamp_well = bgr(8, 8, 8),
    lamp_ridge = bgr(28, 28, 28),
    lamp_div = bgr(4, 4, 4),
    lamp_hi = bgr(70, 74, 70),
    -- Dim (about 20%) ISO tints so unlit telltales stay visible behind the glass.
    lamp_dim_green = bgr(12, 42, 20),
    lamp_dim_orange = bgr(48, 24, 8),
    lamp_dim_red = bgr(46, 10, 8),
    lamp_dim_blue = bgr(12, 26, 52),
    lamp_glyph_dim = Z.amber and bgr(150, 116, 52) or bgr(112, 168, 118),
    -- 0.2.6 telltale OFF state: one dark neutral plate + dim glyph for all 11.
    tt_off_plate = bgr(16, 19, 17),
    tt_off_glyph = Z.amber and bgr(140, 112, 60) or bgr(112, 136, 112),
    lamp_white = bgr(236, 240, 236),
    vol_green = bgr(90, 210, 140),
    vol_green_line = bgr(16, 48, 36),
    vol_teal_off = bgr(14, 48, 50),
    vol_maroon = bgr(80, 22, 30),
    vol_hot = bgr(220, 36, 40),
    strip_red = bgr(210, 36, 40),
    strip_white = bgr(224, 228, 224),
    strip_yellow = bgr(222, 196, 64),
    led_slot = bgr(22, 28, 22),
  }
  Z.lamps = {
    { id = "play", kind = "play", col = "green" },
    { id = "hold", kind = "brake", col = "red" },
    { id = "mute", kind = "mute", col = "orange" },
    { id = "loop", kind = "loop", col = "green" },
    { id = "live", kind = "live", col = "red" },
    { id = "auto", kind = "auto", col = "green" },
    { id = "hud", kind = "hud", col = "green" },
    { id = "pin", kind = "pin", col = "green" },
    { id = "night", kind = "beam", col = "blue" },
    { id = "cc", kind = "cc", col = "green" },
    { id = "spd", kind = "spd", col = "orange" },
  }
  Z.keys = {
    -- Transport keys show only standard glyphs; the rest show a large word.
    { id = "prev", legend = "PREV", w = 64 },
    { id = "back", legend = "REW", w = 64 },
    { id = "play", legend = "PLAY", w = 96 },
    { id = "fwd", legend = "FF", w = 64 },
    { id = "next", legend = "NEXT", w = 64 },
    { id = "spd-", legend = "SPEED-", w = 86 },
    { id = "spd+", legend = "SPEED+", w = 86 },
    { id = "vol", legend = "MUTE", w = 72 },
    { id = "loop", legend = "REPEAT", w = 86 },
    { id = "auto", legend = "AUTO", w = 70 },
    { id = "hud", legend = "HUD", w = 64 },
    { id = "pin", legend = "PIN", w = 58 },
    { id = "night", legend = "NIGHT", w = 76 },
    { id = "cc", legend = "CC", w = 52 },
    { id = "fs", legend = "FULL", w = 70 },
    { id = "smaller", legend = "SIZE-", w = 72 },
    { id = "larger", legend = "SIZE+", w = 72 },
    { id = "help", legend = "HELP", w = 68 },
    { id = "new", legend = "NEW", w = 60 },
    { id = "link", legend = "LIST", w = 64 },
  }
  Z.speeds = { 0.5, 0.75, 1, 1.25, 1.5, 1.75, 2 }
  Z.level = 0
end

function F.esc(s)
  return (tostring(s):gsub("\\", "\\\\"):gsub("{", "\\{"):gsub("}", "\\}"))
end

function F.X(x) return Z.ox + x * Z.s end
function F.Y(y) return Z.oy + y * Z.s end
-- Quarter-pixel drawing units for \p3.
local function Q(v) return math.floor(v * 4 + 0.5) end

function F.batch()
  return { g = {}, o = {}, tx = {} }
end

function F.group(b, color, alpha, tag)
  alpha = alpha or 0
  local g = b.o[#b.o]
  if not g or g.c ~= color or g.a ~= alpha or g.t ~= tag then
    g = { c = color, a = alpha, t = tag, p = {} }
    b.o[#b.o + 1] = g
  end
  return g
end

-- Axis-aligned rect, edges snapped to whole device pixels (crisp hairlines).
function F.B(b, x, y, w, h, color, alpha)
  if w <= 0 or h <= 0 then return end
  local x0 = math.floor(F.X(x) + 0.5)
  local y0 = math.floor(F.Y(y) + 0.5)
  local x1 = math.floor(F.X(x + w) + 0.5)
  local y1 = math.floor(F.Y(y + h) + 0.5)
  if x1 <= x0 then x1 = x0 + 1 end
  if y1 <= y0 then y1 = y0 + 1 end
  local g = F.group(b, color, alpha)
  g.p[#g.p + 1] = string.format("m %d %d l %d %d l %d %d l %d %d ",
    x0 * 4, y0 * 4, x1 * 4, y0 * 4, x1 * 4, y1 * 4, x0 * 4, y1 * 4)
end

-- Free polygon at quarter-pixel precision (anti-aliased edges).
function F.poly(b, color, alpha, pts, tag)
  local cmds, i = {}, 1
  while i <= #pts do
    cmds[#cmds + 1] = ((i == 1) and "m " or "l ") .. Q(F.X(pts[i])) .. " " .. Q(F.Y(pts[i + 1]))
    i = i + 2
  end
  local g = F.group(b, color, alpha, tag)
  g.p[#g.p + 1] = table.concat(cmds, " ") .. " "
end

-- Unsnapped rect (bars whose tops move smoothly).
function F.R(b, x, y, w, h, color, alpha, tag)
  if w <= 0 or h <= 0 then return end
  F.poly(b, color, alpha, { x, y, x + w, y, x + w, y + h, x, y + h }, tag)
end

-- Sharp chamfered rect (industrial corners, never rounded).
function F.cham(b, x, y, w, h, c, color, alpha)
  if c > w / 2 then c = w / 2 end
  if c > h / 2 then c = h / 2 end
  F.poly(b, color, alpha, { x + c, y, x + w - c, y, x + w, y + c, x + w, y + h - c,
    x + w - c, y + h, x + c, y + h, x, y + h - c, x, y + c })
end

function F.line(b, x0, y0, x1, y1, th, color, alpha)
  local dx, dy = x1 - x0, y1 - y0
  local len = math.sqrt(dx * dx + dy * dy)
  if len < 0.2 then return end
  local nx, ny = -dy / len * th * 0.5, dx / len * th * 0.5
  F.poly(b, color, alpha, { x0 + nx, y0 + ny, x1 + nx, y1 + ny, x1 - nx, y1 - ny, x0 - nx, y0 - ny })
end

function F.circle(b, cx, cy, r, color, alpha, segs)
  segs = segs or 40
  local pts, i = {}, 0
  while i < segs do
    local a = (i / segs) * math.pi * 2
    pts[#pts + 1] = cx + math.cos(a) * r
    pts[#pts + 1] = cy + math.sin(a) * r
    i = i + 1
  end
  F.poly(b, color, alpha, pts)
end

function F.T(b, x, y, text, font, fs, color, an, extra)
  if not text or text == "" then return end
  b.tx[#b.tx + 1] = string.format(
    "{\\an%d\\pos(%.2f,%.2f)\\fn%s\\fs%.2f\\bord0\\shad0\\1c&H%s&\\1a&H00&%s}%s",
    an or 7, F.X(x), F.Y(y), font or Z.font, math.max(1, (fs or 14) * Z.s),
    color, extra or "", F.esc(text))
end

-- 0.2.5 label legibility: captions never drop below min_px screen pixels, so on
-- smaller screens (1280x720, 1600x900) they stay large enough to read from a
-- distance. Returns a design-unit font size.
function F.lab_fs(fs, min_px)
  local sc = Z.s or 1
  if sc > 0 and fs * sc < min_px then return min_px / sc end
  return fs
end

function F.emit(b)
  local parts, i = {}, 1
  while i <= #b.o do
    local g = b.o[i]
    parts[#parts + 1] = string.format(
      "{\\an7\\pos(0,0)\\bord0\\shad0\\1c&H%s&\\1a&H%02X&\\p3}%s{\\p0}",
      g.c, g.a, table.concat(g.p))
    i = i + 1
  end
  i = 1
  while i <= #b.tx do
    parts[#parts + 1] = b.tx[i]
    i = i + 1
  end
  return table.concat(parts, "\n")
end

function F.frame(b, x, y, w, h, t, color, alpha)
  F.B(b, x, y, w, t, color, alpha)
  F.B(b, x, y + h - t, w, t, color, alpha)
  F.B(b, x, y + t, t, h - 2 * t, color, alpha)
  F.B(b, x + w - t, y + t, t, h - 2 * t, color, alpha)
end

-- Seven-segment cell with pointed (hexagonal) segments and the slight forward
-- lean of the Digifiz LCD. Segments a-g: top, upper-right, lower-right, bottom,
-- lower-left, upper-left, middle. Ghost 8s use the same polygons.
Z.LEAN = 0.07
function F.seg(b, which, x, y, w, h, color, alpha)
  local t = math.max(1.6, w * 0.18)
  local ht = t * 0.5
  local g = math.max(0.5, t * 0.16)
  local mid = y + h * 0.5
  local bot = y + h
  local pts
  if which == "a" or which == "d" or which == "g" then
    local cy = (which == "a" and y + ht) or (which == "d" and bot - ht) or mid
    local x0, x1 = x + g + ht * 0.2, x + w - g - ht * 0.2
    pts = { x0, cy, x0 + ht, cy - ht, x1 - ht, cy - ht, x1, cy, x1 - ht, cy + ht, x0 + ht, cy + ht }
  else
    local cx = (which == "f" or which == "e") and (x + ht) or (x + w - ht)
    local y0, y1
    if which == "f" or which == "b" then y0, y1 = y + g + ht * 0.2, mid - g
    else y0, y1 = mid + g, bot - g - ht * 0.2 end
    pts = { cx, y0, cx + ht, y0 + ht, cx + ht, y1 - ht, cx, y1, cx - ht, y1 - ht, cx - ht, y0 + ht }
  end
  local j = 1
  while j <= #pts do
    pts[j] = pts[j] + (bot - pts[j + 1]) * Z.LEAN
    j = j + 2
  end
  F.poly(b, color, alpha, pts)
end

function F.segpat(ch)
  if not ch or ch == "" then return "" end
  local p = Z.seg[ch] or Z.seg[ch:lower()]
  return p or ""
end

function F.digit(b, x, y, w, h, ch, color)
  local pat = F.segpat(ch)
  local i = 1
  while i <= #pat do
    F.seg(b, pat:sub(i, i), x, y, w, h, color, 0)
    i = i + 1
  end
end

-- Draws text in 7-seg cells; ":" is a narrow colon cell. Returns the end x.
function F.digs(b, x, y, dw, dh, text, color, gap)
  local cursor, i = x, 1
  gap = gap or math.max(2, dw * 0.16)
  while i <= #text do
    local ch = text:sub(i, i)
    if ch == ":" or ch == ";" or ch == "/" then
      local cw = dw * 0.40
      if ch == ":" then
        local s = math.max(1.6, dw * 0.15)
        local cx = cursor + cw * 0.5 - gap * 0.4
        F.poly(b, color, 0, F.diamond(cx + dh * 0.70 * Z.LEAN, y + dh * 0.30, s))
        F.poly(b, color, 0, F.diamond(cx + dh * 0.30 * Z.LEAN, y + dh * 0.70, s))
      elseif ch == "/" then
        local cx = cursor + cw * 0.5
        F.line(b, cx + dh * 0.18, y + dh * 0.12, cx - dh * 0.06, y + dh * 0.88, math.max(1.4, dw * 0.12), color, 0)
      end
      cursor = cursor + cw
    else
      F.digit(b, cursor, y, dw, dh, ch, color)
      cursor = cursor + dw + gap
    end
    i = i + 1
  end
  return cursor
end

function F.digs_w(text, dw, gap)
  gap = gap or math.max(2, dw * 0.16)
  local w, i = 0, 1
  while i <= #text do
    local ch = text:sub(i, i)
    if ch == ":" or ch == ";" or ch == "/" then w = w + dw * 0.40 else w = w + dw + gap end
    i = i + 1
  end
  return w - gap
end

function F.diamond(cx, cy, s)
  local h = s * 0.5
  return { cx - h, cy - h, cx + h, cy - h, cx + h, cy + h, cx - h, cy + h }
end

-- Visualizer: NV bars under the Digifiz tach curve, short at the left,
-- rising, then flattening. Base line at Z.vbase.
function F.vis_seg(i)
  local n = Z.NV
  local t = (i - 1) / (n - 1)
  local u = 1 - (1 - t) ^ 1.7
  local v = Z.V
  local segw = v.segw
  local gap = (v.w - n * segw) / (n - 1)
  local x = v.x + (i - 1) * (segw + gap)
  local h = v.h0 + (v.h1 - v.h0) * u
  return x, v.base - h, segw, h, v.base
end

function F.red_zone(i)
  return i > Z.NV - 6
end

-- Uniform scale from the 1600x900 design, centred across, anchored to the bottom
-- so the cluster always sits low over the video (window and fullscreen).
function F.geom()
  local w, h = mp.get_osd_size()
  if not w or w < 64 or not h or h < 64 then return false end
  local s = math.min(w / Z.DW, h / Z.DH)
  Z.s, Z.ox, Z.oy, Z.sw, Z.sh = s, (w - Z.DW * s) / 2, h - Z.DH * s, w, h
  Z.fs = mp.get_property_bool("fullscreen") and true or false
  if Z.fs_force ~= nil then Z.fs = Z.fs_force end
  return true
end

function F.cruise()
  return Z.mode == "CRUISE"
end

function F.layout()
  local hits = {}
  local function add(x, y, w, h, id, drag)
    hits[#hits + 1] = { x = x, y = y, w = w, h = h, id = id, drag = drag }
  end
  local cruise = F.cruise()
  -- Bezel and LCD glass. CRUISE (the H key) folds the key row away.
  Z.bezel = { x = 40, y = 690, w = 1520, h = cruise and 156 or 198 }
  Z.lcd = { x = 54, y = 700, w = 1492, h = 136 }
  Z.V = { x = 126, w = 634, base = 798, h0 = 16, h1 = 82, segw = 9.2 }
  -- Keys: same order, clustered with silkscreen group labels for a long row.
  Z.key_groups = {
    { name = "TRANSPORT", ids = { "prev", "back", "play", "fwd", "next" } },
    { name = "SPEED", ids = { "spd-", "spd+" } },
    { name = "AUDIO", ids = { "vol" } },
    { name = "MODE", ids = { "loop", "auto", "hud", "pin", "night", "cc", "fs" } },
    { name = "SIZE", ids = { "smaller", "larger" } },
    { name = "SYSTEM", ids = { "help", "new", "link" } },
  }
  Z.key_boxes = {}
  if not cruise then
    local by_id = {}
    local i = 1
    while i <= #Z.keys do by_id[Z.keys[i].id] = Z.keys[i]; i = i + 1 end
    local inner, outer, span = 4, 16, 1492
    local total, gaps, g = 0, 0, 1
    while g <= #Z.key_groups do
      local ids = Z.key_groups[g].ids
      local j = 1
      while j <= #ids do total = total + by_id[ids[j]].w; j = j + 1 end
      gaps = gaps + inner * (#ids - 1)
      g = g + 1
    end
    gaps = gaps + outer * (#Z.key_groups - 1)
    local scale = (span - gaps) / total
    local x, ky, kh = 54, 846, 38
    local bi = 1
    g = 1
    while g <= #Z.key_groups do
      local grp = Z.key_groups[g]
      local gx, gw, j = x, 0, 1
      while j <= #grp.ids do
        local k = by_id[grp.ids[j]]
        local w = k.w * scale
        add(x, ky, w, kh + 3, k.id, nil)
        Z.key_boxes[bi] = { x = x, y = ky, w = w, h = kh, id = k.id, legend = k.legend, group = grp.name }
        x = x + w + inner
        gw = gw + w + ((j < #grp.ids) and inner or 0)
        bi, j = bi + 1, j + 1
      end
      grp.x, grp.w, grp.y = gx, gw, ky - 10
      x = x - inner + outer
      g = g + 1
    end
  end
  -- In CRUISE the row folds away. A slim KEYS tab on the bezel lip brings it back
  -- (the H key and the HUD telltale also restore it, so you cannot get stuck).
  Z.keys_tab = nil
  if cruise then
    local tw, th = 108, 18
    local tx, ty = 54 + (1492 - tw) * 0.5, 846 - 4
    Z.keys_tab = { x = tx, y = ty, w = tw, h = th, id = "hud", legend = "KEYS" }
    add(tx, ty, tw, th + 2, "hud", nil)
  end
  -- Right block: lamps row, odometer and ticker, VDO + legend, clock.
  local lx, ly, lw, lh, n = 1072, 800, 30, 30, #Z.lamps
  local span = 1462 - lx
  local lg = (span - n * lw) / (n - 1)
  Z.lamp_boxes = {}
  local i = 1
  while i <= n do
    local L = Z.lamps[i]
    local x0 = lx + (i - 1) * (lw + lg)
    Z.lamp_boxes[i] = { x = x0, y = ly, w = lw, h = lh, id = L.id, kind = L.kind, col = L.col }
    add(x0, ly, lw, lh, L.id, nil)
    i = i + 1
  end
  Z.odo_box = { x = 1072, y = 756, w = 166, h = 36, id = "odo" }
  add(1072, 756, 166, 36, "odo", nil)
  Z.title_box = { x = 1246, y = 756, w = 216, h = 36 }
  Z.clock_box = { x = 1294, y = 708, w = 172, h = 42 }
  Z.legend_at = { x = 1074, y = 708 }
  -- Elapsed LCD and the countdown window under it.
  Z.speed_box = { x = 784, y = 708, w = 272, h = 86 }
  Z.rem_box = { x = 784, y = 798, w = 272, h = 34 }
  -- SYS lives on the left screen edge now (see F.edge_layout), not on the dash.
  -- VOL coolant gauge, right edge of the dash: ten clean solid blocks (amber
  -- at the bottom, green through the middle, red at the top) beside the
  -- red/white/yellow strip, an exact 1 % marker, and 7-segment percent digits.
  Z.vol_box = { x = 1488, y = 722, w = 20, h = 88, n = 10, id = "pvol", drag = "pvol" }
  Z.vol_strip = { x = 1513, y = 722, w = 5, h = 88 }
  Z.vol_glyph = { x = 1481, y = 704, w = 18, h = 15 }
  Z.vol_head = { x = 1503, y = 705 }
  Z.vol_digits = { cx = 1500, y = 816, dw = 9, dh = 15, gap = 3 }
  add(1466, 710, 84, 122, "pvol", "pvol")
  hits[#hits].ty, hits[#hits].th = 722, 88
  Z.tl = { x = Z.V.x, y = 806, w = Z.V.w }
  -- 0.2.6: only the TIME row (32-LED meter + ruler ticks + labels, y 800..834)
  -- seeks on click/drag. The SOUND spectrum above it (y 708..800) never seeks;
  -- a click there cycles the visualizer style.
  add(Z.V.x - 6, 800, Z.V.w + 12, 34, "tach", "seek")
  add(Z.V.x - 6, 708, Z.V.w + 12, 92, "vis", nil)
  F.edge_layout(hits)
  Z.hits = hits
  Z.base = Z.V.base
end

function F.hit_at(x, y)
  if not Z.hits then F.layout() end
  if Z.drag then return Z.drag end
  local function inside(box)
    if box.sc then
      if not Z.visible or Z.modal then return false end
      return x >= box.x and y >= box.y and x < box.x + box.w and y < box.y + box.h
    end
    local sx, sy = F.X(box.x), F.Y(box.y)
    local sw, sh = box.w * Z.s, box.h * Z.s
    return x >= sx and y >= sy and x < sx + sw and y < sy + sh
  end
  local i = 1
  while i <= #Z.hits do
    local box = Z.hits[i]
    if inside(box) then return box end
    i = i + 1
  end
  if Z.bezel and inside(Z.bezel) then return { id = "chrome", x = Z.bezel.x, y = Z.bezel.y, w = Z.bezel.w, h = Z.bezel.h } end
  return nil
end

function F.phase()
  if Z.phase_lock then return Z.phase_lock end
  local t = mp.get_time() - (Z.t0 or mp.get_time())
  if Z.dedication == "b" then
    if t < 1.1 then return "bobi" end
    return "run"
  end
  if t < 2.0 then return "test" end
  return "run"
end

function F.live_now()
  if Z.force_live then return true end
  local dur = mp.get_property_number("duration")
  local via = mp.get_property_bool("demuxer-via-network")
  if via and (not dur or dur <= 0 or dur > 6 * 3600) then return true end
  return false
end

function F.muted()
  return mp.get_property_bool("mute") and true or false
end

function F.loop_on()
  local v = mp.get_property("loop-file")
  return v == "inf" or v == "yes" or v == true
end

function F.night_level()
  local ud = mp.get_property_native("user-data/omaraptor-hud")
  if type(ud) == "table" then return tonumber(ud.night) or 0 end
  return 0
end

function F.cc_on()
  if (mp.get_property_number("sid") or 0) <= 0 then return false end
  if mp.get_property_bool("sub-visibility") == false then return false end
  return true
end

function F.blink(hz)
  return math.floor(mp.get_time() * hz) % 2 == 0
end

-- Power-on sweep fraction (0..1) while the BOBI/test phase runs, else nil.
function F.sweep()
  local ph = F.phase()
  if ph == "test" then return 1 end
  if ph == "bobi" then
    if Z.phase_lock == "bobi" then return 0.72 end
    local t = mp.get_time() - (Z.t0 or mp.get_time())
    local f = t / 0.55
    if f > 1 then f = 2 - f end
    if f < 0.05 then f = 0.05 end
    return math.min(1, f)
  end
  return nil
end

function F.progress()
  if F.live_now() then return 1 end
  local dur = mp.get_property_number("duration") or 0
  if dur <= 0 then return 0 end
  local pos = mp.get_property_number("time-pos") or 0
  local f = pos / dur
  if f < 0 then f = 0 elseif f > 1 then f = 1 end
  return f
end

function F.near_end()
  if F.phase() ~= "run" or F.live_now() then return false end
  local dur = mp.get_property_number("duration") or 0
  if dur <= 0 then return false end
  local pos = mp.get_property_number("time-pos") or 0
  return pos / dur >= (7 / 8)
end

function F.clock_hms(t)
  t = math.floor(math.max(0, t or 0))
  local h = math.floor(t / 3600)
  local m = math.floor(t / 60) % 60
  if h > 0 then
    if h > 9 then h = 9 end
    return string.format("%d:%02d:%02d", h, m, t % 60)
  end
  return string.format("%02d:%02d", m, t % 60)
end

-- Elapsed format changes the ghost layout, so it is part of the static key.
function F.long_media()
  local dur = mp.get_property_number("duration") or 0
  local pos = mp.get_property_number("time-pos") or 0
  return dur >= 3600 or pos >= 3600
end

function F.elapsed_text()
  local ph = F.phase()
  if ph ~= "run" then return F.long_media() and "8:88:88" or "88:88" end
  return F.clock_hms(mp.get_property_number("time-pos") or 0)
end

-- Fixed-width remain odometer: -DD:HH:MM:SS, leading zeros always present.
function F.remain_hms(t)
  t = math.floor(math.max(0, t or 0))
  local d = math.floor(t / 86400)
  if d > 99 then d = 99 end
  t = t % 86400
  local h = math.floor(t / 3600)
  local m = math.floor(t / 60) % 60
  return string.format("-%02d:%02d:%02d:%02d", d, h, m, t % 60)
end

function F.remain_secs()
  if Z.force_remain_secs then return math.max(0, Z.force_remain_secs) end
  local dur = mp.get_property_number("duration") or 0
  local pos = mp.get_property_number("time-pos") or 0
  if dur <= 0 then return 0 end
  return math.max(0, dur - pos)
end

function F.remain_text()
  if Z.force_remain then return Z.force_remain end
  local ph = F.phase()
  if ph ~= "run" then return "-88:88:88:88" end
  if F.live_now() then return "LIVE" end
  return F.remain_hms(F.remain_secs())
end

-- Hundredths of a second after SS. Hidden for LIVE. Frozen when paused
-- (time-pos does not move). Updates on the existing play tick (~14 Hz).
function F.remain_cs()
  if Z.force_remain == "LIVE" then return nil end
  if F.phase() == "run" and not Z.force_remain and F.live_now() then return nil end
  if F.phase() ~= "run" and not Z.force_cs then return "88" end
  if Z.force_cs then return Z.force_cs end
  local rem = F.remain_secs()
  return string.format("%02d", math.floor(rem * 100 + 1e-6) % 100)
end

function F.state_dir()
  local x = os.getenv("XDG_STATE_HOME")
  if x and x ~= "" then return x .. "/omaraptor" end
  return (os.getenv("HOME") or "") .. "/.local/state/omaraptor"
end

function F.odo_path()
  return F.state_dir() .. "/golf2-odo"
end

function F.odo_load()
  if Z.odo_life ~= nil then return end
  Z.odo_life, Z.odo_trip, Z.odo_mode = 0, 0, "temp"
  Z.odo_dirty, Z.odo_wrote, Z.odo_tick_t = false, 0, nil
  local f = io.open(F.odo_path(), "r")
  if f then
    local body = f:read("*a") or ""
    f:close()
    local sec = tonumber(body:match("seconds=(%d+)"))
    if sec then Z.odo_life = sec end
  end
end

function F.odo_save(force)
  if not Z.odo_dirty and not force then return end
  if not force and (mp.get_time() - (Z.odo_wrote or 0)) < 60 then return end
  local dir = F.state_dir()
  os.execute("mkdir -p " .. string.format("%q", dir))
  local tmp, dest = F.odo_path() .. ".tmp", F.odo_path()
  local f = io.open(tmp, "w")
  if not f then return end
  f:write(string.format("seconds=%d\n", math.floor(Z.odo_life or 0)))
  f:close()
  os.rename(tmp, dest)
  Z.odo_dirty, Z.odo_wrote = false, mp.get_time()
end

-- Accumulate only while actually playing. Called from the paint tick, never writes here.
function F.odo_tick()
  F.odo_load()
  local now = mp.get_time()
  local last = Z.odo_tick_t
  Z.odo_tick_t = now
  if not last then return end
  if Z.paused or mp.get_property_bool("idle-active") or F.phase() ~= "run" then return end
  local dt = now - last
  if dt < 0 or dt > 5 then return end
  Z.odo_life = (Z.odo_life or 0) + dt
  Z.odo_trip = (Z.odo_trip or 0) + dt
  Z.odo_dirty = true
end

function F.track_count()
  return math.floor(mp.get_property_number("playlist-count") or 0)
end

function F.track_pos()
  return math.floor((mp.get_property_number("playlist-pos") or 0) + 1)
end

function F.has_trk()
  return F.track_count() > 1
end

function F.cycle_odo()
  F.odo_load()
  local m = Z.odo_mode or "temp"
  if m == "temp" then Z.odo_mode = "odo"
  elseif m == "odo" then Z.odo_mode = "trip"
  elseif m == "trip" then Z.odo_mode = F.has_trk() and "trk" or "temp"
  else Z.odo_mode = "temp" end
  Z.sig, Z.static_key = nil, nil
end

function F.hmm_cells(sec)
  sec = math.max(0, math.floor(sec or 0))
  local m = math.floor(sec / 60)
  local h = math.floor(m / 60)
  m = m % 60
  if h > 999 then h = 999 end
  return string.format("%03d:%02d", h, m)
end

-- TEMP / ODO / TRIP / TRK window. BOBI still owns the cells during dedication.
function F.odo_text()
  local ph = F.phase()
  if ph == "bobi" then return "bobi" end
  F.odo_load()
  local m = Z.odo_mode or "temp"
  if ph == "test" then
    if m == "temp" then return "88" end
    return "888:88"
  end
  if m == "temp" then return F.temp_display() end
  if m == "trk" and F.has_trk() then
    local n, tot = F.track_pos(), F.track_count()
    if n < 0 then n = 0 end
    if tot > 99 then
      return string.format("%06d", n)
    end
    return string.format("%02d/%02d", math.min(99, n), math.min(99, tot))
  end
  if m == "trip" then return F.hmm_cells(Z.odo_trip or 0) end
  if m == "odo" then return F.hmm_cells(Z.odo_life or 0) end
  return F.temp_display()
end

function F.odo_legend()
  local m = Z.odo_mode or "temp"
  if m == "temp" then return (Z.temp_unit == "C") and "°C" or "°F" end
  if m == "trip" then return "TRIP" end
  if m == "trk" and F.has_trk() then return "TRK" end
  if m == "odo" then return "ODO" end
  return "°F"
end


function F.config_dir()
  local x = os.getenv("XDG_CONFIG_HOME")
  if x and x ~= "" then return x .. "/omaraptor" end
  return (os.getenv("HOME") or "") .. "/.config/omaraptor"
end

function F.temp_conf_path()
  return F.config_dir() .. "/golf2.conf"
end

function F.temp_cache_path()
  return F.state_dir() .. "/golf2-temp"
end

-- City-level only. Default is Los Angeles, never a street address.
function F.temp_load()
  if Z.temp_ready then return end
  Z.temp_ready, Z.temp_lat, Z.temp_lon, Z.temp_unit = true, 34.05, -118.24, "F"
  Z.temp_c, Z.temp_fetched, Z.temp_mock, Z.temp_busy = nil, 0, false, false
  local f = io.open(F.temp_conf_path(), "r")
  if f then
    local body = f:read("*a") or ""
    f:close()
    local lat, lon = tonumber(body:match("lat=([%-%d.]+)")), tonumber(body:match("lon=([%-%d.]+)"))
    if lat and lon then Z.temp_lat, Z.temp_lon = lat, lon end
    local u = (body:match("unit=([FC])") or ""):upper()
    if u == "C" or u == "F" then Z.temp_unit = u end
  end
  local c = io.open(F.temp_cache_path(), "r")
  if c then
    local body = c:read("*a") or ""
    c:close()
    Z.temp_c = tonumber(body:match("celsius=([%-%d.]+)"))
    Z.temp_fetched = tonumber(body:match("fetched=(%d+)")) or 0
  end
end

function F.temp_save_unit()
  local dir = F.config_dir()
  os.execute("mkdir -p " .. string.format("%q", dir))
  local f = io.open(F.temp_conf_path(), "w")
  if not f then return end
  f:write(string.format("lat=%.2f\nlon=%.2f\nunit=%s\n", Z.temp_lat or 34.05, Z.temp_lon or -118.24, Z.temp_unit or "F"))
  f:close()
end

function F.temp_cache_save()
  local dir = F.state_dir()
  os.execute("mkdir -p " .. string.format("%q", dir))
  local f = io.open(F.temp_cache_path(), "w")
  if not f then return end
  f:write(string.format("celsius=%.2f\nfetched=%d\n", Z.temp_c or 0, Z.temp_fetched or 0))
  f:close()
end

function F.temp_has()
  F.temp_load()
  if Z.temp_c == nil then return false end
  return (os.time() - (Z.temp_fetched or 0)) <= 7200
end

function F.temp_display()
  F.temp_load()
  if not F.temp_has() then return "--" end
  local c = Z.temp_c
  if Z.temp_unit == "C" then return string.format("%d", math.floor(c + (c >= 0 and 0.5 or -0.5))) end
  local f = c * 9 / 5 + 32
  return string.format("%d", math.floor(f + (f >= 0 and 0.5 or -0.5)))
end

function F.temp_ice()
  if not F.temp_has() then return false end
  return Z.temp_c <= 3
end

-- TEMP window layout: digits centred between the snowflake and the legend,
-- ghost 8s behind every cell.
function F.temp_geom()
  local ob = Z.odo_box
  local text = F.odo_text()
  local n = math.max(2, math.min(3, #text))
  local gap, avail, dh = 4, 80, 28
  local dw = math.min(30, math.floor((avail - gap * (n - 1)) / n))
  local width = n * dw + (n - 1) * gap
  return { n = n, dw = dw, dh = dh, gap = gap, text = text:sub(-3),
    x = ob.x + 40 + (avail - width) / 2, y = ob.y + (ob.h - dh) / 2, ghost = string.rep("8", n) }
end

function F.temp_toggle_unit()
  F.temp_load()
  Z.temp_unit = (Z.temp_unit == "C") and "F" or "C"
  F.temp_save_unit()
  Z.static_key, Z.sig = nil, nil
end

function F.has_curl()
  if Z.has_curl ~= nil then return Z.has_curl end
  local r = utils.subprocess({ args = { "curl", "--version" }, cancellable = false, playback_only = false })
  Z.has_curl = r and (r.status == 0)
  return Z.has_curl
end

function F.temp_fetch()
  F.temp_load()
  if Z.temp_mock then return end
  if os.getenv("OMARAPTOR_SANDBOX") == "1" then return end
  if Z.temp_busy then return end
  if not F.has_curl() then return end
  local url = string.format(
    "https://api.open-meteo.com/v1/forecast?latitude=%.4f&longitude=%.4f&current=temperature_2m",
    Z.temp_lat, Z.temp_lon)
  Z.temp_busy = true
  mp.command_native_async({
    name = "subprocess",
    args = { "curl", "-sS", "--max-time", "5", "--url", url },
    playback_only = false,
    capture_stdout = true,
    capture_stderr = true,
  }, function(ok, res)
    Z.temp_busy = false
    if not ok or not res or (res.status or 1) ~= 0 then return end
    local body = res.stdout or ""
    local c
    local data = utils.parse_json(body)
    if data and data.current then c = tonumber(data.current.temperature_2m) end
    if not c then c = tonumber(body:match('"temperature_2m"%s*:%s*([%-%d.]+)')) end
    if not c then return end
    Z.temp_c, Z.temp_fetched = c, os.time()
    F.temp_cache_save()
    Z.sig = nil
    if Z.active and Z.visible and not Z.modal then F.paint() end
  end)
end

-- Wall clock, 12 h with AM/PM. Hours under 10 show a blank first cell.
-- Colon blinks with wall-clock seconds (on 0-0.5 s, off 0.5-1 s).
function F.wall_frac()
  if Z.force_colon ~= nil then return Z.force_colon and 0.0 or 0.6 end
  local ok, ffi = pcall(require, "ffi")
  if ok and not F._rt then
    -- Declared here too (identical text, pcall) so this never depends on load order.
    pcall(ffi.cdef, [[
      typedef struct omr_timespec { long tv_sec; long tv_nsec; } omr_timespec;
      int clock_gettime(int clk_id, struct omr_timespec *tp);
    ]])
    local ts_ok, ts = pcall(ffi.new, "struct omr_timespec")
    if ts_ok then
      F._rt = function()
        ffi.C.clock_gettime(0, ts)
        return tonumber(ts.tv_sec) + tonumber(ts.tv_nsec) / 1e9
      end
    end
  end
  if F._rt then return F._rt() % 1 end
  -- Fallback: even/odd half-seconds of the integer wall second is unknown,
  -- so flip with mpv time. Tests can force the colon.
  return (mp.get_time() * 2) % 1
end

function F.colon_on()
  if F.phase() ~= "run" then return true end
  return F.wall_frac() < 0.5
end

function F.clock_parts()
  if F.phase() ~= "run" then return "88:88", "both" end
  local t = os.date("*t")
  local h = t.hour % 12
  if h == 0 then h = 12 end
  local hm = string.format("%2d:%02d", h, t.min)
  if Z.force_ap == "AM" or Z.force_ap == "PM" then return hm, Z.force_ap end
  return hm, (t.hour < 12) and "AM" or "PM"
end

function F.clock_display()
  local hm, ap = F.clock_parts()
  if F.phase() == "run" and not F.colon_on() then hm = hm:gsub(":", ";", 1) end
  return hm, ap
end

function F.clock_text()
  local hm, ap = F.clock_parts()
  if ap == "both" then return hm end
  return (hm:gsub("^ ", "")) .. " " .. ap
end

function F.lamp_on(id)
  if Z.force_lamps == "on" then return true end
  if Z.force_lamps == "off" then return false end
  local ph = F.phase()
  if ph == "test" or ph == "bobi" then return true end
  if id == "play" then return not Z.paused end
  if id == "hold" then return Z.paused and true or false end
  if id == "mute" then return F.muted() end
  if id == "loop" then return F.loop_on() end
  if id == "live" then return F.live_now() end
  if id == "auto" then return Z.auto and true or false end
  if id == "hud" then return Z.mode ~= "CRUISE" end
  if id == "pin" then return Z.pinned and true or false end
  if id == "night" then return F.night_level() > 0 end
  if id == "cc" then return F.cc_on() end
  if id == "spd" then return math.abs((mp.get_property_number("speed") or 1) - 1) > 0.02 end
  return false
end

-- Characters in a UTF-8 string (VT323 is monospaced, so width = count * cell).
function F.u8len(s)
  local _, n = s:gsub("[^\128-\191]", "")
  return n
end

-- Title ticker geometry: the title scrolls only when it does not fit the dash
-- window, and then it runs edge to edge, clipped cleanly at the window frame.
function F.ticker_info(title)
  local tb = Z.title_box or { w = 216 }
  local n = F.u8len(title)
  local cw = Z.tick_cw
  local inner = tb.w - 16
  if n * cw <= inner then return { scroll = false, text = title, period = 0 } end
  local unit = title .. "      "
  return { scroll = true, text = unit .. unit, period = math.floor((n + 6) * cw + 0.5) }
end

function F.title_parts()
  local title = mp.get_property("media-title") or mp.get_property("filename") or ""
  title = title:gsub("[%c]", " ")
  local cue = nil
  if F.phase() == "run" and Z.paused then cue = "PRESS PLAY" end
  local off = 0
  if F.phase() == "run" then
    local info = F.ticker_info(title)
    if info.scroll and info.period > 0 then
      if Z.force_tick_off then
        off = math.floor(Z.force_tick_off) % info.period
      elseif not Z.paused then
        off = math.floor(mp.get_time() * Z.tick_speed) % info.period
      end
    end
  end
  return cue, title, off
end

function F.hot_key()
  if Z.hot and Z.hot_until and mp.get_time() < Z.hot_until then return Z.hot end
  return ""
end

function F.vol_raw()
  return mp.get_property_number("volume") or 0
end

function F.vol01()
  local v = F.vol_raw() / 100
  if v < 0 then v = 0 elseif v > 1 then v = 1 end
  return v
end

-- Quantized bar heights for the signature: 24 steps per bar.
function F.vis_q()
  local t, i = {}, 1
  local sw = F.sweep()
  while i <= Z.NV do
    local v = sw and ((i / Z.NV <= sw) and 1 or 0) or (Z.vis[i] or 0)
    t[i] = string.char(65 + math.floor(v * 24 + 0.5))
    i = i + 1
  end
  return table.concat(t)
end

function F.signature()
  local lamps, i = {}, 1
  while i <= #Z.lamps do
    lamps[i] = F.lamp_on(Z.lamps[i].id) and "1" or "0"
    i = i + 1
  end
  local cue, title, off = F.title_parts()
  local hm, ap = F.clock_parts()
  return table.concat({
    F.phase(), F.vis_q(), string.format("%.0f", F.progress() * 2000),
    F.elapsed_text(), F.remain_text(), F.remain_cs() or "", F.odo_text(), F.odo_legend(), hm, ap,
    F.colon_on() and "1" or "0",
    table.concat(lamps), F.lamp_fade_q(), F.hot_key(), cue or "", tostring(off), title,
    Z.paused and "p" or "g", F.live_now() and "L" or "", F.near_end() and "N" or "",
    string.format("%.0f", F.vol_raw()),
    F.muted() and "m" or "", Z.odo_hint and "R" or "", Z.fs and "F" or "",
    F.temp_ice() and "I" or "",
  }, "|")
end

function F.db01(db)
  if not db or db ~= db then return 0 end
  if db <= -54 then return 0 end
  if db >= -10 then return 1 end
  return (db + 54) / 44
end

-- Eight band-pass RMS levels on a mono side chain (the 300ZX meter's bands).
-- Program channels are pan-copied, so the file stays bit-exact.
Z.HZ = { 60, 150, 400, 1000, 2400, 6000, 12000, 16000 }
function F.af_graph(n)
  local layout, mono, nc
  if n == 1 then
    layout, mono, nc = "mono", "anull", 1
  elseif n == 6 then
    layout, nc = "5.1", 6
    mono = "pan=mono|c0=0.5*c0+0.5*c1+0.7*c2+0.2*c3+0.5*c4+0.5*c5"
  else
    layout, mono, nc = "stereo", "pan=mono|c0=0.5*c0+0.5*c1", 2
  end
  local parts = {
    "asetnsamples=n=2048:p=0,asplit=2[main][side]",
    "[side]" .. mono .. ",asplit=8[s0][s1][s2][s3][s4][s5][s6][s7]",
  }
  local ins = "[main]"
  local i = 1
  while i <= 8 do
    parts[#parts + 1] = string.format("[s%d]bandpass=f=%d:width_type=o:w=1[b%d]", i - 1, Z.HZ[i], i - 1)
    ins = ins .. "[b" .. (i - 1) .. "]"
    i = i + 1
  end
  local copy = {}
  i = 0
  while i < nc do
    copy[#copy + 1] = string.format("c%d=c%d", i, i)
    i = i + 1
  end
  parts[#parts + 1] = ins .. "amerge=inputs=9,astats=metadata=1:reset=1:measure_perchannel=RMS_level:measure_overall=none,pan="
    .. layout .. "|" .. table.concat(copy, "|")
  return table.concat(parts, ";")
end

function F.af_has(label)
  local af = mp.get_property_native("af")
  if type(af) ~= "table" then return false end
  local i = 1
  while i <= #af do
    if af[i] and af[i].label == label then return true end
    i = i + 1
  end
  return false
end

function F.ytfeq_steal()
  if F.af_has("ytfeq") then
    mp.commandv("af", "remove", "@ytfeq")
    Z.ytfeq_stolen = true
  end
end

function F.ytfeq_restore()
  if not Z.ytfeq_stolen then return end
  Z.ytfeq_stolen = false
  if F.af_has("ytfeq") then return end
  mp.commandv("af", "add", "@ytfeq:lavfi=[astats=metadata=1:reset=2:measure_perchannel=Peak_level:measure_overall=RMS_level]")
end

function F.af_ensure()
  local n = mp.get_property_number("audio-params/channel-count") or 0
  if n < 1 then return end
  if n ~= 1 and n ~= 2 and n ~= 6 then n = 2 end
  if Z.own_af and Z.af_nch == n and F.af_has("g2band") then
    F.ytfeq_steal()
    return
  end
  if F.af_has("g2band") then mp.commandv("af", "remove", "@g2band") end
  mp.commandv("af", "add", "@g2band:lavfi=[" .. F.af_graph(n) .. "]:o=[threads=1,thread_type=0]")
  Z.own_af = F.af_has("g2band") and true or false
  Z.af_nch = n
  if Z.own_af then F.ytfeq_steal() end
end

function F.af_drop()
  if F.af_has("g2band") then mp.commandv("af", "remove", "@g2band") end
  Z.own_af = false
  F.ytfeq_restore()
end

function F.af_sync()
  local need = Z.active and Z.visible and not Z.modal and not Z.paused
    and not mp.get_property_bool("idle-active")
  if need then F.af_ensure() else F.af_drop() end
end

function F.vis_zero()
  local i = 1
  while i <= Z.NV do Z.vis[i] = 0; i = i + 1 end
  Z.level = 0
end

-- Band levels -> NV bars. Fast attack, smooth release, a short peak hold.
function F.sample_audio()
  local now = mp.get_time()
  local raw = {}
  if Z.force_level then
    local i = 1
    while i <= 8 do raw[i] = Z.force_level * (0.55 + 0.45 * math.sin(i * 1.3) ^ 2); i = i + 1 end
  elseif Z.paused or F.muted() then
    F.vis_zero()
    return
  else
    local md = mp.get_property_native("af-metadata/g2band")
    if type(md) ~= "table" then
      F.vis_zero()
      return
    end
    local nch = Z.af_nch or 2
    -- Each band in dB, with a gentle 2.5 dB per band treble tilt. Bars are drawn
    -- relative to the loudest band (a 30 dB window, so the curve shows the
    -- spectrum's shape), scaled by how loud that band is (quiet passages sit low).
    local dbs, top = {}, -200
    local i = 1
    while i <= 8 do
      local db = tonumber(md["lavfi.astats." .. (nch + i) .. ".RMS_level"])
      if not db or db ~= db or db < -120 then db = -120 end
      db = db + (i - 1) * 2.5
      dbs[i] = db
      if db > top then top = db end
      i = i + 1
    end
    local gain = (top + 46) / 30
    if gain < 0 then gain = 0 elseif gain > 1 then gain = 1 end
    i = 1
    while i <= 8 do
      local rel = (dbs[i] - (top - 30)) / 30
      if rel < 0 then rel = 0 elseif rel > 1 then rel = 1 end
      raw[i] = rel * rel * gain
      i = i + 1
    end
  end
  local n, i = Z.NV, 1
  local sum = 0
  while i <= n do
    local x = (n <= 1) and 0 or ((i - 1) * 7 / (n - 1))
    local i0 = math.floor(x)
    local i1 = math.min(7, i0 + 1)
    local f = x - i0
    local a = raw[i0 + 1] or 0
    local v = a + ((raw[i1 + 1] or a) - a) * f
    local old = Z.vis[i] or 0
    if v < old then v = old + (v - old) * 0.42 end
    Z.vis[i] = v
    sum = sum + v
    if v >= (Z.pk[i] or 0) then Z.pk[i], Z.pk_t[i] = v, now
    elseif now - (Z.pk_t[i] or now) > 0.7 then Z.pk[i] = Z.pk[i] + (v - Z.pk[i]) * 0.35 end
    i = i + 1
  end
  Z.level = sum / n
end

function F.roundel(b, cx, cy, r)
  F.circle(b, cx, cy, r, Z.pal.silver, 0, 48)
  F.circle(b, cx, cy, r * 0.78, Z.pal.face, 0, 28)
  F.circle(b, cx, cy, r * 0.78 - 1.6, Z.pal.bezel, 0, 28)
  F.circle(b, cx, cy, r * 0.62, Z.pal.face, 0, 24)
  if Z.badge ~= "vw" then return end
  -- Classic roundel: V stacked on W, with the bar through the middle.
  local s = r * 0.52
  local thick = math.max(1.7, r * 0.07)
  local silver = Z.pal.silver
  F.R(b, cx - s * 0.92, cy - thick * 0.45, s * 1.84, thick, silver, 0)
  local top, bot = cy - thick * 0.2, cy + s * 0.78
  local wl, wr = cx - s * 0.88, cx + s * 0.88
  local span = wr - wl
  local p1, mid, p3 = wl + span * 0.25, wl + span * 0.50, wl + span * 0.75
  local valley = cy + s * 0.08
  F.line(b, wl, top, p1, bot, thick, silver, 0)
  F.line(b, p1, bot, mid, valley, thick, silver, 0)
  F.line(b, mid, valley, p3, bot, thick, silver, 0)
  F.line(b, p3, bot, wr, top, thick, silver, 0)
  local vtop = cy - s * 0.78
  F.line(b, cx - s * 0.46, vtop, cx, cy + thick * 0.2, thick, silver, 0)
  F.line(b, cx + s * 0.46, vtop, cx, cy + thick * 0.2, thick, silver, 0)
end

function F.ring(b, cx, cy, r, t, col, bg)
  F.circle(b, cx, cy, r, col, 0, 20)
  if r - t > 0.6 then F.circle(b, cx, cy, r - t, bg, 0, 16) end
end

function F.icon(b, kind, x, y, w, h, col, page, bg)
  local cx, cy = x + w * 0.5, y + h * 0.5
  local s = math.min(w, h) * 0.36
  local th = math.max(2.0, s * 0.16)
  bg = bg or Z.pal.face
  if F.tt_icon(b, kind, x, y, w, h, col, bg) then return end
  if kind == "play" then
    F.poly(b, col, 0, { cx - s * 0.7, cy - s, cx - s * 0.7, cy + s, cx + s * 1.05, cy })
  elseif kind == "brake" then
    F.ring(b, cx, cy, s * 1.02, th * 1.05, col, bg)
    F.R(b, cx - th * 0.5, cy - s * 0.46, th, s * 0.48, col, 0)
    F.R(b, cx - th * 0.55, cy + s * 0.18, th * 1.1, th * 1.1, col, 0)
  elseif kind == "mute" then
    -- Standard speaker + one clean slash.
    F.R(b, cx - s * 0.95, cy - s * 0.28, s * 0.34, s * 0.56, col, 0)
    F.poly(b, col, 0, {
      cx - s * 0.62, cy - s * 0.28,
      cx + s * 0.15, cy - s * 0.82,
      cx + s * 0.15, cy + s * 0.82,
      cx - s * 0.62, cy + s * 0.28,
    })
    F.line(b, cx - s * 0.7, cy + s * 0.9, cx + s * 0.95, cy - s * 0.9, math.max(2.2, th * 1.2), col, 0)
  elseif kind == "loop" then
    -- Standard repeat: two opposing arrows forming a rectangle.
    F.R(b, cx - s * 0.62, cy - s * 0.42, s * 1.05, th, col, 0)
    F.R(b, cx + s * 0.42, cy - s * 0.42, th, s * 0.84, col, 0)
    F.poly(b, col, 0, {
      cx + s * 0.22, cy - s * 0.72,
      cx + s * 0.88, cy - s * 0.42 + th * 0.5,
      cx + s * 0.22, cy - s * 0.12,
    })
    F.R(b, cx - s * 0.42, cy + s * 0.42 - th, s * 1.05, th, col, 0)
    F.R(b, cx - s * 0.42 - th, cy - s * 0.42, th, s * 0.84, col, 0)
    F.poly(b, col, 0, {
      cx - s * 0.22, cy + s * 0.12,
      cx - s * 0.88, cy + s * 0.42 - th * 0.5,
      cx - s * 0.22, cy + s * 0.72,
    })
    elseif kind == "live" then
    F.circle(b, cx - s * 0.55, cy, s * 0.26, col, 0, 12)
    local k = 1
    while k <= 2 do
      local rad = s * (0.42 + k * 0.36)
      local i = -2
      while i <= 1 do
        local a0 = i * 0.42
        local a1 = (i + 1) * 0.42
        F.line(b,
          cx - s * 0.12 + math.cos(a0) * rad, cy + math.sin(a0) * rad,
          cx - s * 0.12 + math.cos(a1) * rad, cy + math.sin(a1) * rad,
          th * 0.85, col, 0)
        i = i + 1
      end
      k = k + 1
    end
  elseif kind == "auto" then
    F.ring(b, cx, cy, s * 1.05, th, col, bg)
    F.poly(b, col, 0, { cx - s * 0.28, cy - s * 0.42, cx - s * 0.28, cy + s * 0.42, cx + s * 0.55, cy })
    F.poly(b, col, 0, {
      cx + s * 0.55, cy - s * 0.85,
      cx + s * 0.95, cy - s * 0.35,
      cx + s * 0.25, cy - s * 0.35,
    })
  elseif kind == "hud" then
    F.poly(b, col, 0, {
      cx - s * 0.95, cy + s * 0.55,
      cx - s * 0.62, cy - s * 0.7,
      cx + s * 0.62, cy - s * 0.7,
      cx + s * 0.95, cy + s * 0.55,
    })
    F.line(b, cx - s * 0.42, cy - s * 0.08, cx + s * 0.42, cy - s * 0.08, th, bg, 0)
    F.line(b, cx - s * 0.7, cy + s * 0.22, cx + s * 0.7, cy + s * 0.22, th * 0.85, bg, 0)
  elseif kind == "pin" then
    F.poly(b, col, 0, {
      cx - s * 0.42, cy - s * 0.12,
      cx + s * 0.42, cy - s * 0.12,
      cx, cy + s * 1.02,
    })
    F.circle(b, cx, cy - s * 0.36, s * 0.5, col, 0, 16)
    F.circle(b, cx, cy - s * 0.36, s * 0.2, bg, 0, 12)
  elseif kind == "beam" then
    F.circle(b, cx - s * 0.06, cy, s * 0.9, col, 0, 20)
    F.circle(b, cx + s * 0.38, cy - s * 0.2, s * 0.72, bg, 0, 18)
  elseif kind == "cc" then
    local i, steps = 0, 6
    while i < steps do
      local a0 = math.pi * (1.18 + 0.64 * i / steps)
      local a1 = math.pi * (1.18 + 0.64 * (i + 1) / steps)
      F.line(b, cx + math.cos(a0) * s, cy + s * 0.35 + math.sin(a0) * s,
        cx + math.cos(a1) * s, cy + s * 0.35 + math.sin(a1) * s, th, col, 0)
      i = i + 1
    end
    F.line(b, cx, cy + s * 0.35, cx + s * 0.15, cy - s * 0.55, th * 1.1, col, 0)
    F.circle(b, cx, cy + s * 0.35, s * 0.14, col, 0, 10)
    F.R(b, cx + s * 0.42, cy + s * 0.48, s * 0.4, th, col, 0)
  elseif kind == "spd" then
    local i, steps = 0, 7
    while i < steps do
      local a0 = math.pi * (1.16 + 0.68 * i / steps)
      local a1 = math.pi * (1.16 + 0.68 * (i + 1) / steps)
      local rad = s * 0.92
      F.line(b, cx + math.cos(a0) * rad, cy + s * 0.28 + math.sin(a0) * rad,
        cx + math.cos(a1) * rad, cy + s * 0.28 + math.sin(a1) * rad, th, col, 0)
      i = i + 1
    end
    F.line(b, cx, cy + s * 0.28, cx + s * 0.58, cy - s * 0.5, th * 1.1, col, 0)
    F.circle(b, cx, cy + s * 0.28, s * 0.15, col, 0, 10)
  elseif kind == "mfa" then
    F.T(b, cx, cy - s * 0.28, "MFA", Z.font_b, 11 * w / 44, col, 5, "\\fsp1")
    F.T(b, cx, cy + s * 0.38, tostring(page or Z.mfa or 1), Z.font_b, 16 * w / 44, col, 5)
  elseif kind == "prev" then
    F.R(b, cx - s * 0.95, cy - s * 0.7, th * 1.1, s * 1.4, col, 0)
    F.poly(b, col, 0, { cx - s * 0.15, cy, cx + s * 0.95, cy - s * 0.78, cx + s * 0.95, cy + s * 0.78 })
  elseif kind == "next" then
    F.poly(b, col, 0, { cx - s * 0.95, cy - s * 0.78, cx - s * 0.95, cy + s * 0.78, cx + s * 0.15, cy })
    F.R(b, cx + s * 0.55, cy - s * 0.7, th * 1.1, s * 1.4, col, 0)
  elseif kind == "rew" then
    F.poly(b, col, 0, { cx - s * 0.05, cy, cx + s * 0.95, cy - s * 0.7, cx + s * 0.95, cy + s * 0.7 })
    F.poly(b, col, 0, { cx - s * 1.0, cy, cx - s * 0.05, cy - s * 0.7, cx - s * 0.05, cy + s * 0.7 })
  elseif kind == "ff" then
    F.poly(b, col, 0, { cx - s * 0.95, cy - s * 0.7, cx - s * 0.95, cy + s * 0.7, cx + s * 0.05, cy })
    F.poly(b, col, 0, { cx - s * 0.05, cy - s * 0.7, cx - s * 0.05, cy + s * 0.7, cx + s * 0.95, cy })
  elseif kind == "spdminus" or kind == "spdplus" then
    local i, steps = 0, 5
    while i < steps do
      local a0 = math.pi * (1.2 + 0.6 * i / steps)
      local a1 = math.pi * (1.2 + 0.6 * (i + 1) / steps)
      F.line(b, cx + math.cos(a0) * s * 0.85, cy + s * 0.4 + math.sin(a0) * s * 0.85,
        cx + math.cos(a1) * s * 0.85, cy + s * 0.4 + math.sin(a1) * s * 0.85, th, col, 0)
      i = i + 1
    end
    if kind == "spdplus" then
      F.R(b, cx - s * 0.08, cy - s * 0.55, th, s * 0.7, col, 0)
    end
    F.R(b, cx - s * 0.38, cy - s * 0.22, s * 0.76, th, col, 0)
  elseif kind == "fs" then
    local a = s * 0.85
    F.R(b, cx - a, cy - a, s * 0.42, th, col, 0)
    F.R(b, cx - a, cy - a, th, s * 0.42, col, 0)
    F.R(b, cx + a - s * 0.42, cy - a, s * 0.42, th, col, 0)
    F.R(b, cx + a - th, cy - a, th, s * 0.42, col, 0)
    F.R(b, cx - a, cy + a - th, s * 0.42, th, col, 0)
    F.R(b, cx - a, cy + a - s * 0.42, th, s * 0.42, col, 0)
    F.R(b, cx + a - s * 0.42, cy + a - th, s * 0.42, th, col, 0)
    F.R(b, cx + a - th, cy + a - s * 0.42, th, s * 0.42, col, 0)
  elseif kind == "sminus" then
    F.frame(b, cx - s * 0.55, cy - s * 0.4, s * 1.1, s * 0.8, th, col, 0)
    F.R(b, cx - s * 0.28, cy - th * 0.5, s * 0.56, th, col, 0)
  elseif kind == "splus" then
    F.frame(b, cx - s * 0.7, cy - s * 0.55, s * 1.4, s * 1.1, th, col, 0)
    F.R(b, cx - s * 0.32, cy - th * 0.5, s * 0.64, th, col, 0)
    F.R(b, cx - th * 0.5, cy - s * 0.32, th, s * 0.64, col, 0)
  elseif kind == "help" then
    F.ring(b, cx, cy, s * 1.05, th, col, bg)
    F.T(b, cx, cy + 1, "?", Z.font_b, math.max(9, s * 1.7), col, 5)
  elseif kind == "new" then
    F.frame(b, cx - s * 0.7, cy - s * 0.7, s * 1.4, s * 1.4, th, col, 0)
    F.R(b, cx - s * 0.38, cy - th * 0.5, s * 0.76, th, col, 0)
    F.R(b, cx - th * 0.5, cy - s * 0.38, th, s * 0.76, col, 0)
  elseif kind == "list" then
    local j = -1
    while j <= 1 do
      F.R(b, cx - s * 0.85, cy + j * s * 0.55 - th * 0.5, s * 1.7, th, col, 0)
      j = j + 1
    end
  end
end


function F.el_geom()
  local sb = Z.speed_box
  local long = F.long_media()
  local text = long and "8:88:88" or "88:88"
  local dw, dh, gap = 40, 64, 8
  if long then dw, gap = 30, 6 end
  local x0, w0 = sb.x + 24, sb.w - 34
  local tw = F.digs_w(text, dw, gap)
  return x0 + (w0 - tw) / 2, sb.y + (sb.h - dh) / 2, dw, dh, gap, text
end

function F.rem_geom()
  local rb = Z.rem_box
  local text = "-88:88:88:88"
  local dw, dh, gap = 13, 18, 2.6
  local tw = F.digs_w(text, dw, gap)
  -- Leave room under the drums for D H M S, and for the smaller .CC field.
  return rb.x + 48, rb.y + 2, dw, dh, gap, text, tw
end

function F.rem_cs_geom()
  local rx, ry, rdw, rdh, rgap, rtext, tw = F.rem_geom()
  local cdw, cdh, cgap = 8, 12, 1.8
  local cx = rx + tw + 4
  local cy = ry + rdh - cdh
  return cx, cy, cdw, cdh, cgap, "88"
end

function F.odo_geom()
  local ob = Z.odo_box
  local text = "888:88"
  local dw, dh, gap = 18, 22, 3
  local tw = F.digs_w(text, dw, gap)
  return ob.x + 6, ob.y + 6, dw, dh, gap, text, tw
end

-- Leading zeros slightly dimmer; minus and separators follow the next digit.
function F.digs_odo(b, x, y, dw, dh, text, bright, dim, gap)
  dim = dim or bright
  local cols, seen, i = {}, false, 1
  while i <= #text do
    local ch = text:sub(i, i)
    if ch:match("%d") and ch ~= "0" then seen = true end
    cols[i] = (ch == "-" or seen or not ch:match("[%d:]")) and bright or dim
    i = i + 1
  end
  -- Colons between still-dim groups stay dim.
  i = 1
  local cursor = x
  gap = gap or math.max(2, dw * 0.16)
  while i <= #text do
    F.digs(b, cursor, y, dw, dh, text:sub(i, i), cols[i], gap)
    cursor = cursor + F.digs_w(text:sub(i, i) .. " ", dw, gap) - F.digs_w(" ", dw, gap)
    -- F.digs_w of one char: use explicit
    i = i + 1
  end
  return x
end

function F.char_w(ch, dw, gap)
  if ch == ":" or ch == ";" or ch == "/" then return dw * 0.40 end
  return dw + (gap or math.max(2, dw * 0.16))
end

function F.digs_colored(b, x, y, dw, dh, text, colors, gap)
  gap = gap or math.max(2, dw * 0.16)
  local cursor, i = x, 1
  while i <= #text do
    local ch = text:sub(i, i)
    F.digs(b, cursor, y, dw, dh, ch, colors[i], gap)
    cursor = cursor + F.char_w(ch, dw, gap)
    i = i + 1
  end
  return cursor
end

function F.odo_colors(text, bright, dim)
  local cols, seen, i = {}, false, 1
  while i <= #text do
    local ch = text:sub(i, i)
    if ch:match("[1-9]") then seen = true end
    if ch == "-" or ch == "/" or ch == "b" or ch == "o" or ch == "i" or ch == "B" then
      cols[i] = bright
    else
      cols[i] = seen and bright or dim
    end
    i = i + 1
  end
  return cols
end

function F.drum_cells(b, x, y, dw, dh, text, gap)
  local P = Z.pal
  gap = gap or math.max(2, dw * 0.16)
  local cursor, i = x, 1
  while i <= #text do
    local ch = text:sub(i, i)
    if ch == ":" or ch == ";" or ch == "/" then
      cursor = cursor + dw * 0.40
    else
      F.B(b, cursor - 1.4, y - 2.2, dw + 2.8, dh + 5.2, P.black, 0x30)
      F.B(b, cursor - 1.0, y - 1.6, dw + 2.0, dh + 4.0, P.face, 0)
      F.B(b, cursor - 0.8, y - 1.4, dw + 1.6, 1.1, P.black, 0x88)
      F.B(b, cursor - 0.8, y + dh + 1.6, dw + 1.6, 0.8, P.lcd_edge, 0)
      F.B(b, cursor + dw + gap * 0.5 - 0.35, y - 1.2, 0.7, dh + 3.6, P.rule, 0)
      cursor = cursor + dw + gap
    end
    i = i + 1
  end
end

function F.vol_col(i, n, lit)
  local P = Z.pal
  if i >= n - 1 then return lit and P.red or P.vol_r end
  if i >= n - 3 then return lit and P.amber or P.vol_a end
  return lit and P.lime or P.vol_g
end

function F.meter_cells(b, box, n, lit, colfn, slim)
  local gap = 2.4
  local sh = (box.h - (n - 1) * gap) / n
  local x, w = box.x, box.w
  if slim then
    w = math.max(6, box.w * 0.62)
    x = box.x + (box.w - w) * 0.5
  end
  local i = 1
  while i <= n do
    local y = box.y + box.h - i * sh - (i - 1) * gap
    local on = lit and i <= lit
    local col = colfn and colfn(i, n, on) or (on and Z.pal.lime or Z.pal.ghost)
    F.B(b, x, y, w, sh, col, 0)
    if on and not slim then
      F.B(b, x + 1, y, w - 2, math.max(0.6, sh * 0.28), Z.pal.teal_hi, 0x90)
    end
    i = i + 1
  end
end

function F.key_latched(id)
  if id == "play" then return (not Z.paused) and F.phase() == "run" end
  if id == "vol" or id == "mute" then return F.muted() end
  if id == "loop" then return F.loop_on() end
  if id == "auto" then return Z.auto and true or false end
  if id == "hud" then return Z.mode ~= "CRUISE" end
  if id == "pin" then return Z.pinned and true or false end
  if id == "night" then return F.night_level() > 0 end
  if id == "cc" then return F.cc_on() end
  if id == "fs" then return Z.fs and true or false end
  return false
end

function F.key_kind(id)
  local map = {
    prev = "prev", back = "rew", play = "play", fwd = "ff", next = "next",
    ["spd-"] = "spdminus", ["spd+"] = "spdplus", vol = "mute", loop = "loop",
    auto = "auto", hud = "hud", pin = "pin", night = "beam", cc = "cc",
    fs = "fs", smaller = "sminus", larger = "splus", help = "help",
    new = "new", link = "list",
  }
  return map[id] or "play"
end

function F.window(b, box)
  local P = Z.pal
  F.B(b, box.x - 1, box.y - 1, box.w + 2, box.h + 2, P.bezel_lo, 0)
  F.B(b, box.x, box.y, box.w, box.h, P.win, 0)
  F.B(b, box.x, box.y, box.w, 2, P.black, 0x90)
  F.B(b, box.x, box.y + box.h - 1, box.w, 1, P.lcd_edge, 0)
end

function F.cells(b, box, n, lit, col)
  local gap = 2.5
  local sh = (box.h - (n - 1) * gap) / n
  local i = 1
  while i <= (lit or n) do
    local y = box.y + box.h - i * sh - (i - 1) * gap
    F.B(b, box.x, y, box.w, sh, col, 0)
    i = i + 1
  end
end

function F.key_is_transport(id)
  return id == "prev" or id == "back" or id == "play" or id == "fwd" or id == "next"
end

function F.key_led_col(id)
  local P = Z.pal
  if id == "vol" or id == "mute" then return P.orange end
  if id == "night" then return P.blue end
  if id == "play" then return P.green end
  return P.lime
end

-- One large, standard transport glyph. No label.
function F.transport_glyph(b, id, x, y, w, h, col, face)
  local cx, cy = x + w * 0.5, y + h * 0.5
  local s = math.min(w, h) * 0.34
  local th = math.max(2.4, s * 0.22)
  if id == "play" then
    if (not Z.paused) and F.phase() == "run" then
      F.R(b, cx - s * 0.62, cy - s * 0.85, th * 1.35, s * 1.7, col, 0)
      F.R(b, cx + s * 0.28, cy - s * 0.85, th * 1.35, s * 1.7, col, 0)
    else
      F.poly(b, col, 0, { cx - s * 0.7, cy - s, cx - s * 0.7, cy + s, cx + s * 1.1, cy })
    end
  elseif id == "prev" then
    F.R(b, cx - s * 1.05, cy - s * 0.85, th * 1.15, s * 1.7, col, 0)
    F.poly(b, col, 0, { cx - s * 0.25, cy, cx + s * 1.05, cy - s * 0.9, cx + s * 1.05, cy + s * 0.9 })
  elseif id == "next" then
    F.poly(b, col, 0, { cx - s * 1.05, cy - s * 0.9, cx - s * 1.05, cy + s * 0.9, cx + s * 0.25, cy })
    F.R(b, cx + s * 0.55, cy - s * 0.85, th * 1.15, s * 1.7, col, 0)
  elseif id == "back" then
    F.poly(b, col, 0, { cx - s * 0.08, cy, cx + s * 1.05, cy - s * 0.8, cx + s * 1.05, cy + s * 0.8 })
    F.poly(b, col, 0, { cx - s * 1.1, cy, cx - s * 0.05, cy - s * 0.8, cx - s * 0.05, cy + s * 0.8 })
  elseif id == "fwd" then
    F.poly(b, col, 0, { cx - s * 1.05, cy - s * 0.8, cx - s * 1.05, cy + s * 0.8, cx + s * 0.08, cy })
    F.poly(b, col, 0, { cx - s * 0.05, cy - s * 0.8, cx - s * 0.05, cy + s * 0.8, cx + s * 1.1, cy })
  end
end


function F.lamp_fade_q()
  local t, i = {}, 1
  Z.lamp_fade = Z.lamp_fade or {}
  while i <= #Z.lamps do
    local id = Z.lamps[i].id
    local a = Z.lamp_fade[id]
    if a == nil then a = F.lamp_on(id) and 1 or 0 end
    t[i] = string.char(48 + math.floor(a * 9 + 0.5))
    i = i + 1
  end
  return table.concat(t)
end

function F.lamp_advance()
  local now = mp.get_time()
  local last = Z.lamp_fade_t or now
  Z.lamp_fade_t = now
  local dt = now - last
  if dt < 0 or dt > 0.5 then dt = 0.05 end
  local speed = 1 / 0.10
  local moving = false
  Z.lamp_fade = Z.lamp_fade or {}
  local i = 1
  while i <= #Z.lamps do
    local id = Z.lamps[i].id
    local tgt = F.lamp_on(id) and 1 or 0
    local cur = Z.lamp_fade[id]
    if cur == nil then
      cur = tgt
    elseif cur < tgt then
      cur = math.min(tgt, cur + dt * speed)
      if cur < tgt then moving = true end
    elseif cur > tgt then
      cur = math.max(tgt, cur - dt * speed)
      if cur > tgt then moving = true end
    end
    Z.lamp_fade[id] = cur
    i = i + 1
  end
  if moving and not Z.fade_t then
    Z.fade_t = mp.add_timeout(0.05, function()
      Z.fade_t = nil
      Z.sig = nil
      if Z.active and Z.visible and not Z.modal then F.paint() end
    end)
  end
end

function F.telltale_cell(L)
  return L.x + 2, L.y + 5, 26, 20
end

function F.telltale_band(b)
  local P = Z.pal
  local first, last = Z.lamp_boxes[1], Z.lamp_boxes[#Z.lamp_boxes]
  if not first then return end
  local sx, sy = first.x - 4, first.y + 4
  local sw = (last.x + last.w + 4) - sx
  local y2 = first.y + 26
  F.B(b, sx, sy, sw, 1, P.bezel_lo, 0)
  F.B(b, sx, y2, sw, 1, P.bezel_lo, 0)
end

function F.draw_telltale(b, L, amt, unlit_only)
  -- 0.2.6: one on/off scheme for all 11 telltales.
  -- OFF: the same dark neutral plate, dim glyph, no coloured background.
  -- ON: a bright plate in the telltale's own colour with a dark knockout glyph.
  local P = Z.pal
  local name = L.col or "green"
  local x, y, w, h = F.telltale_cell(L)
  local off_plate, off_glyph = P.tt_off_plate, P.tt_off_glyph
  local fill = P[name] or P.green
  if unlit_only then
    F.B(b, x, y, w, h, off_plate, 0)
    F.icon(b, L.kind, x + 1, y, w - 2, h, off_glyph, 1, off_plate)
    return
  end
  if amt <= 0.01 then return end
  local a = math.floor((1 - amt) * 255)
  if a < 0 then a = 0 elseif a > 240 then a = 240 end
  F.B(b, x, y, w, h, fill, a)
  if amt > 0.55 then
    F.icon(b, L.kind, x + 1, y, w - 2, h, P.cut, 1, fill)
  end
end

function F.snowflake(b, cx, cy, r, col, a)
  F.B(b, cx - 0.8, cy - r, 1.6, r * 2, col, a)
  local dx, dy = r * 0.866, r * 0.5
  F.poly(b, col, a, {
    cx - dx, cy - dy, cx - dx + 1.3, cy - dy - 0.7,
    cx + dx + 1.3, cy + dy - 0.7, cx + dx, cy + dy,
    cx + dx - 1.3, cy + dy + 0.7, cx - dx - 1.3, cy - dy + 0.7
  })
  F.poly(b, col, a, {
    cx + dx, cy - dy, cx + dx + 1.3, cy - dy + 0.7,
    cx - dx + 1.3, cy + dy + 0.7, cx - dx, cy + dy,
    cx - dx - 1.3, cy + dy - 0.7, cx + dx - 1.3, cy - dy - 0.7
  })
end

-- ---------------------------------------------------------------------------
-- 0.2.5 vector icon kit. Shapes are designed on a 100x100 grid and mapped into
-- the target box, so every icon keeps its proportions at any size. Curves are
-- cubic Beziers flattened at quarter-pixel precision, which libass anti-aliases.
-- Outlines and strokes are explicit polygons (no even-odd holes), and nothing
-- paints with a background colour that would not match a faded telltale fill.
-- ---------------------------------------------------------------------------
function F.bez(out, x0, y0, x1, y1, x2, y2, x3, y3, n)
  n = n or 10
  local i = 1
  while i <= n do
    local t = i / n
    local u = 1 - t
    out[#out + 1] = u * u * u * x0 + 3 * u * u * t * x1 + 3 * u * t * t * x2 + t * t * t * x3
    out[#out + 1] = u * u * u * y0 + 3 * u * u * t * y1 + 3 * u * t * t * y2 + t * t * t * y3
    i = i + 1
  end
end

-- Circular arc from a0 to a1 (radians) around (cx, cy), appended to out.
function F.arc(out, cx, cy, r, a0, a1, n)
  n = n or math.max(6, math.floor(math.abs(a1 - a0) / 0.16))
  local i = 0
  while i <= n do
    local a = a0 + (a1 - a0) * i / n
    out[#out + 1] = cx + math.cos(a) * r
    out[#out + 1] = cy + math.sin(a) * r
    i = i + 1
  end
end

function F.map_pts(pts, ox, oy, sc)
  local o, i = {}, 1
  while i <= #pts do
    o[i] = ox + pts[i] * sc
    o[i + 1] = oy + pts[i + 1] * sc
    i = i + 2
  end
  return o
end

-- Stroke along a polyline with butt caps (w = width in the same units).
function F.stroke(b, pts, w, col, a)
  local n = #pts / 2
  if n < 2 then return end
  local hw = w * 0.5
  local L, R = {}, {}
  local i = 1
  while i <= n do
    local x, y = pts[2 * i - 1], pts[2 * i]
    -- tangent from neighbours
    local px, py = pts[2 * i - 3] or x, pts[2 * i - 2] or y
    local nx, ny = pts[2 * i + 1] or x, pts[2 * i + 2] or y
    local tx, ty = nx - px, ny - py
    local len = math.sqrt(tx * tx + ty * ty)
    if len < 1e-6 then tx, ty, len = 1, 0, 1 end
    local ox, oy = -ty / len * hw, tx / len * hw
    L[#L + 1] = x + ox; L[#L + 1] = y + oy
    table.insert(R, 1, y - oy); table.insert(R, 1, x - ox)
    i = i + 1
  end
  local all = L
  i = 1
  while i <= #R do all[#all + 1] = R[i]; i = i + 1 end
  F.poly(b, col, a, all)
end

-- Ring sector (annulus) between r0 and r1, angles a0..a1.
function F.ring_sector(b, cx, cy, r0, r1, a0, a1, col, a)
  local o = {}
  F.arc(o, cx, cy, r1, a0, a1)
  F.arc(o, cx, cy, r0, a1, a0)
  F.poly(b, col, a, o)
end

-- The speaker body: magnet box + flared cone, as one filled silhouette.
function F.spk_body(out, x, y, s)
  -- x,y = left of the magnet box, s = scale (100 units tall overall)
  local o = out
  local function p(px, py) o[#o + 1] = x + px * s; o[#o + 1] = y + py * s end
  p(0, 36); p(20, 36); p(50, 8); p(58, 8); p(58, 92); p(50, 92); p(20, 64); p(0, 64)
end

function F.speaker_glyph(b, x, y, w, h, col, a)
  -- Fit a 100-unit design (body 0..58, waves to 100) into the box.
  local s = math.min(w / 100, h / 100)
  local ox = x + (w - 100 * s) / 2
  local oy = y + (h - 100 * s) / 2
  local body = {}
  F.spk_body(body, ox, oy, s)
  F.poly(b, col, a, body)
  -- two sound waves: short and long arcs opening to the right
  local cx, cy = ox + 60 * s, oy + 50 * s
  F.ring_sector(b, cx, cy, 14 * s, 21 * s, -0.95, 0.95, col, a)
  F.ring_sector(b, cx, cy, 30 * s, 37 * s, -0.95, 0.95, col, a)
end

-- ISO 2575 engine coolant temperature: an outlined thermometer (rounded stem,
-- round bulb, mercury) standing in two smooth coolant waves below the bulb.
function F.coolant_symbol(b, x, y, w, h, col)
  local P = Z.pal
  local s = math.min(w / 72, h / 100)
  local ox = x + (w - 72 * s) / 2
  local oy = y + (h - 100 * s) / 2
  local function X(v) return ox + v * s end
  local function Y(v) return oy + v * s end
  local cx = 32
  local ro, ri = 9, 5
  local top_c = 11
  local bulb_cy, bo, bi = 54, 16, 10.5
  -- waves first (behind), under the bulb
  local lw = math.max(1.2, 5 * s)
  local function wave(yc)
    local p = { X(0), Y(yc) }
    F.bez(p, X(0), Y(yc), X(9), Y(yc - 7), X(18), Y(yc - 7), X(27), Y(yc), 10)
    F.bez(p, X(27), Y(yc), X(36), Y(yc + 7), X(45), Y(yc + 7), X(54), Y(yc), 10)
    F.bez(p, X(54), Y(yc), X(62), Y(yc - 6), X(68), Y(yc - 5), X(72), Y(yc - 2), 10)
    F.stroke(b, p, lw, col, 0)
  end
  wave(82)
  wave(95)
  -- bulb, then stem (both solid), then the hollow interior
  F.circle(b, X(cx), Y(bulb_cy), bo * s, col, 0, 40)
  local stem_top = top_c
  local stem_bot = bulb_cy
  F.B(b, X(cx - ro), Y(stem_top), 2 * ro * s, (stem_bot - stem_top) * s, col, 0)
  F.circle(b, X(cx), Y(stem_top), ro * s, col, 0, 28)
  -- hollow interior
  F.circle(b, X(cx), Y(bulb_cy), bi * s, P.face, 0, 36)
  F.B(b, X(cx - ri), Y(stem_top), 2 * ri * s, (stem_bot - stem_top) * s, P.face, 0)
  F.circle(b, X(cx), Y(stem_top), ri * s, P.face, 0, 24)
  -- mercury
  local mw = 2.3
  F.B(b, X(cx - mw), Y(26), 2 * mw * s, (bulb_cy - 26) * s, col, 0)
  F.circle(b, X(cx), Y(bulb_cy), 6.6 * s, col, 0, 28)
  -- graduation marks to the right of the stem
  local k = 0
  while k < 3 do
    F.B(b, X(cx + ro + 5), Y(19 + k * 9), 9 * s, math.max(1.1, 3.0 * s), col, 0)
    k = k + 1
  end
end


-- 0.2.5 telltale icons: bold vector drawings on a 100-unit grid (about 2.3 px
-- strokes in the 26x20 cell), ISO / automotive shapes where they exist.
function F.tt_icon(b, kind, x, y, w, h, col, bg)
  local u = math.min(w, h) * 0.0101
  local cx, cy = x + w * 0.5, y + h * 0.5
  local function P_(pts)
    local o, i = {}, 1
    while i <= #pts do
      o[i] = cx + pts[i] * u
      o[i + 1] = cy + pts[i + 1] * u
      i = i + 2
    end
    return o
  end
  local function poly(pts, c) F.poly(b, c or col, 0, P_(pts)) end
  local function stroke(pts, wd) F.stroke(b, P_(pts), wd * u, col, 0) end
  local function disc(px, py, r, c) F.circle(b, cx + px * u, cy + py * u, r * u, c or col, 0, 36) end
  local function sector(px, py, r0, r1, a0, a1)
    F.ring_sector(b, cx + px * u, cy + py * u, r0 * u, r1 * u, a0, a1, col, 0)
  end
  local function bar(x0, y0, x1, y1, wd, c) F.line(b, cx + x0 * u, cy + y0 * u, cx + x1 * u, cy + y1 * u, wd * u, c or col, 0) end
  local PI = math.pi
  if kind == "play" then
    poly({ -30, -44, -30, 44, 48, 0 })
  elseif kind == "brake" then
    -- ISO brake-system warning: "(!)" with a bracket each side.
    sector(0, 0, 19, 31, 0, 2 * PI)
    poly({ -6.5, -17, 6.5, -17, 4.2, 6, -4.2, 6 })
    disc(0, 16, 5.8)
    sector(0, 0, 38, 47, PI - 0.78, PI + 0.78)
    sector(0, 0, 38, 47, -0.78, 0.78)
  elseif kind == "mute" then
    -- Bold speaker (magnet + cone) with one clean slash, separated from the
    -- speaker by a thin knockout gap.
    poly({ -48, -15, -30, -15, -6, -40, 4, -40, 4, 40, -6, 40, -30, 15, -48, 15 })
    bar(-34, 46, 48, -40, 24, bg)
    bar(-32, 44, 46, -38, 11)
  elseif kind == "loop" then
    -- Standard repeat: top arrow to the right, bottom arrow to the left,
    -- joined by rounded ends into one rectangular loop.
    local top = { -30, 2, -30, -18 }
    F.arc(top, -18, -18, 12, PI, 1.5 * PI, 8)
    top[#top + 1] = 18; top[#top + 1] = -30
    stroke(top, 12)
    poly({ 13, -47, 13, -13, 45, -30 })
    local bot = { 30, -2, 30, 18 }
    F.arc(bot, 18, 18, 12, 0, 0.5 * PI, 8)
    bot[#bot + 1] = -18; bot[#bot + 1] = 30
    stroke(bot, 12)
    poly({ -13, 13, -13, 47, -45, 30 })
  elseif kind == "live" then
    disc(-31, 0, 12)
    sector(-31, 0, 26, 38, -0.85, 0.85)
    sector(-31, 0, 49, 61, -0.85, 0.85)
  elseif kind == "auto" then
    local a0, a1 = -0.30, 4.30
    sector(0, 0, 25, 37, a0, a1)
    local tx, ty = -math.sin(a1), math.cos(a1)
    local nx, ny = math.cos(a1), math.sin(a1)
    local bx, by = nx * 30.5, ny * 30.5
    poly({ bx + nx * 17, by + ny * 17, bx - nx * 17, by - ny * 17, bx + tx * 22, by + ty * 22 })
    poly({ -9, -15, -9, 15, 18, 0 })
  elseif kind == "hud" then
    poly({ -48, 34, -31, -36, 31, -36, 48, 34 })
    poly({ -32, -15, 32, -15, 34, -8, -34, -8 }, bg)
    poly({ -37, 4, 37, 4, 39, 11, -39, 11 }, bg)
  elseif kind == "pin" then
    local t = {}
    F.arc(t, 0, -14, 33, 2.618, 6.807, 30)
    t[#t + 1] = 0; t[#t + 1] = 48
    poly(t)
    disc(0, -14, 12, bg)
  elseif kind == "beam" then
    disc(-4, 4, 38)
    disc(14, -8, 31, bg)
    poly({ 33, -46, 36.5, -36.5, 46, -33, 36.5, -29.5, 33, -20, 29.5, -29.5, 20, -33, 29.5, -36.5 })
  elseif kind == "cc" then
    -- Closed captions: a framed CC mark (two C rings).
    local o = {}
    local X0, Y0, X1, Y1, r = -50, -36, 50, 36, 8
    F.arc(o, X1 - r, Y0 + r, r, -PI / 2, 0, 5)
    F.arc(o, X1 - r, Y1 - r, r, 0, PI / 2, 5)
    F.arc(o, X0 + r, Y1 - r, r, PI / 2, PI, 5)
    F.arc(o, X0 + r, Y0 + r, r, PI, 1.5 * PI, 5)
    local outer = P_(o)
    local inn = {}
    local t = 8
    X0, Y0, X1, Y1, r = X0 + t, Y0 + t, X1 - t, Y1 - t, 3
    F.arc(inn, X0 + r, Y0 + r, r, 1.5 * PI, PI, 5)
    F.arc(inn, X0 + r, Y1 - r, r, PI, PI / 2, 5)
    F.arc(inn, X1 - r, Y1 - r, r, PI / 2, 0, 5)
    F.arc(inn, X1 - r, Y0 + r, r, 0, -PI / 2, 5)
    local inner = P_(inn)
    local i = 1
    while i <= #inner do outer[#outer + 1] = inner[i]; i = i + 1 end
    F.poly(b, col, 0, outer)
    for _, ccx in ipairs({ -19, 19 }) do
      sector(ccx, 0, 9, 18, 0.92, 2 * PI - 0.92)
    end
  elseif kind == "spd" then
    -- Playback speed: speedometer dial with needle and baseline.
    sector(0, 14, 28, 41, PI + 0.17, 2 * PI - 0.17)
    bar(0, 14, 21, -15, 11)
    disc(0, 14, 9)
    poly({ -40, 28, 40, 28, 40, 37, -40, 37 })
  else
    return false
  end
  return true
end


-- VOL block colours, bottom to top: amber blending into yellow, green through
-- the middle, red at the top (the same order as the side strip).
Z.vol_zone_rgb = {
  { 236, 172, 44 }, { 224, 198, 70 }, { 150, 206, 100 }, { 90, 210, 140 }, { 90, 210, 140 },
  { 90, 210, 140 }, { 90, 210, 140 }, { 90, 210, 140 }, { 222, 40, 44 }, { 222, 40, 44 },
}

function F.vol_block_col(i, on, muted)
  local c = Z.vol_zone_rgb[i] or Z.vol_zone_rgb[#Z.vol_zone_rgb]
  if on then
    if muted then return Z.pal.orange end
    return bgr(c[1], c[2], c[3])
  end
  return bgr(math.floor(c[1] * 0.17) + 5, math.floor(c[2] * 0.17) + 8, math.floor(c[3] * 0.17) + 6)
end

-- ISO coolant-temperature symbol (thermometer standing in two waves), drawn as
-- a quiet tribute on the VOL gauge.
-- layer "static": strip, dim blocks, ghost digits, VOL label, speaker, percent sign.
-- layer "lit": lit blocks, exact 1 % marker, live 7-seg percentage.
-- Bold vector percent sign (two rings and a slash) in proportion with the 7-seg
-- digits: 11 px tall against the 15 px digits, strokes about as heavy as a segment.
function F.vol_percent(b, x, base, col)
  local H, W = 11, 11
  local top = base - H
  F.ring_sector(b, x + 3.2, top + 3.2, 1.3, 3.2, 0, 2 * math.pi, col, 0)
  F.ring_sector(b, x + W - 3.2, base - 3.2, 1.3, 3.2, 0, 2 * math.pi, col, 0)
  F.line(b, x + W - 1.4, top + 0.6, x + 1.4, base - 0.6, 2.0, col, 0)
end

function F.draw_vol_stack(b, raw, muted, sw, layer)
  local P = Z.pal
  local vb, st = Z.vol_box, Z.vol_strip
  if not vb then return end
  local n = vb.n or 10
  local dg = Z.vol_digits
  local w3 = F.digs_w("888", dg.dw, dg.gap)
  local dx = dg.cx - w3 / 2
  local bh, bgap = 7, 2
  local i = 1
  if layer == "static" then
    if st then
      local h1, h3 = st.h * 0.22, st.h * 0.28
      local h2 = st.h - h1 - h3
      F.B(b, st.x, st.y, st.w, h1, P.strip_red, 0)
      F.B(b, st.x, st.y + h1, st.w, h2, P.strip_white, 0)
      F.B(b, st.x, st.y + h1 + h2, st.w, h3, P.strip_yellow, 0)
    end
    while i <= n do
      local y = vb.y + vb.h - i * bh - (i - 1) * bgap
      F.B(b, vb.x, y, vb.w, bh, F.vol_block_col(i, false, false), 0)
      i = i + 1
    end
    local hd = Z.vol_head
    F.T(b, hd.x, hd.y, "VOL", Z.font_b, F.lab_fs(16, 14), P.label, 7, "\\fsp1")
    local g = Z.vol_glyph
    F.speaker_glyph(b, g.x, g.y, g.w, g.h, P.legend, 0)
    F.digs(b, dx, dg.y, dg.dw, dg.dh, "888", P.ghost_win, dg.gap)
    F.vol_percent(b, dg.cx + w3 / 2 + 4, dg.y + dg.dh, P.legend)
    return
  end
  local lit_n = sw and n or math.floor(math.min(100, raw) / 100 * n + 0.5)
  while i <= lit_n do
    local y = vb.y + vb.h - i * bh - (i - 1) * bgap
    F.B(b, vb.x, y, vb.w, bh, F.vol_block_col(i, true, muted), 0)
    i = i + 1
  end
  -- Exact 1 % marker: a chevron and tick on the strip side, one pixel-ish per step.
  local fr = sw and 1 or F.clamp01(raw / 100)
  local my = vb.y + vb.h - fr * vb.h
  local mc = muted and P.orange or P.lamp_white
  F.poly(b, mc, 0, { st.x + st.w + 2, my, st.x + st.w + 10, my - 4, st.x + st.w + 10, my + 4 })
  F.B(b, st.x - 1, my - 0.7, st.w + 2, 1.4, mc, 0)
  if muted then
    local g = Z.vol_glyph
    F.speaker_glyph(b, g.x, g.y, g.w, g.h, P.orange, 0)
  end
  local txt = string.format("%d", sw and 100 or math.floor(raw + 0.5))
  if #txt > 3 then txt = "999" end
  local tw = F.digs_w(txt, dg.dw, dg.gap)
  F.digs(b, dx + (w3 - tw), dg.y, dg.dw, dg.dh, txt, muted and P.orange or P.lime, dg.gap)
end

-- ---------------------------------------------------------------------------
-- Edge instruments (0.2.3, restyled 0.2.4). Same places and functions as F-22's fullscreen cockpit: SYS VOL
-- tape on the left edge, REMAIN tape on the right edge, a +/-60 s time tape at
-- the top centre, and the "?" button in the top-right corner. Everything here
-- is drawn in screen pixels with F-22's own geometry (omaraptor-hud.lua,
-- layout()), so the positions match F-22 to the pixel on every skin.
-- ---------------------------------------------------------------------------

function F.in_screen(fn, b)
  local s, ox, oy = Z.s, Z.ox, Z.oy
  Z.s, Z.ox, Z.oy = 1, 0, 0
  local ok, err = pcall(fn, b)
  Z.s, Z.ox, Z.oy = s, ox, oy
  if not ok then error(err, 0) end
end

function F.edge_layout(hits)
  local w, h = Z.sw or 1600, Z.sh or 900
  local fsm = Z.fs and true or false
  local u, bottom, side, cs, cy_off
  if fsm then
    u = math.floor(math.max(38, math.min(88, h * 0.042)) + 0.5)
    bottom = math.max(20, math.floor(h * 0.055))
    side = math.max(20, math.floor(w * 0.045))
  else
    u = math.floor(math.max(20, math.min(38, h * 0.075)) + 0.5)
    bottom = math.max(20, math.floor(h * 0.04))
    side = math.max(20, math.floor(w * 0.03))
  end
  local cs_row = math.floor(u * 0.9)
  cs, cy_off = cs_row, 0
  if fsm then
    cs = math.max(22, math.floor(u * 0.72))
    cy_off = math.floor((cs_row - cs) / 2)
  end
  local E = { w = w, h = h, fsm = fsm }
  E.help = { x = w - side - cs, y = bottom + cy_off, w = cs, h = cs }
  hits[#hits + 1] = { x = E.help.x, y = E.help.y, w = E.help.w, h = E.help.h, id = "help", drag = nil, sc = true }
  -- 0.2.6: the left SYS VOL and right REMAIN columns are removed from Golf
  -- completely (window and fullscreen). The top-centre tape went in 0.2.5.
  Z.E = E
end

-- Dark bezel housing (the dash's frame), windows are cut into it.
function F.vdo_housing(b, x, y, w, h)
  local P = Z.pal
  F.B(b, x - 1, y - 1, w + 2, h + 2, P.edge, 0)
  F.B(b, x, y, w, h, P.bezel, 0)
  F.B(b, x, y, w, 1, P.bezel_hi, 0x50)
  F.B(b, x, y + h - 1, w, 1, P.bezel_lo, 0)
end

-- ---- "?" button, same box as F-22's top-right help --------------------------
-- A VDO bezel around a recessed window with a lit "?" in the dash font.
function F.draw_help_btn(b, E, down)
  local P = Z.pal
  local r = E.help
  local x, y, w, h = r.x, r.y, r.w, r.h
  F.vdo_housing(b, x, y, w, h)
  local pad = math.max(3, math.floor(h * 0.14))
  local win = { x = x + pad, y = y + pad, w = w - 2 * pad, h = h - 2 * pad }
  F.window(b, win)
  if down then F.frame(b, win.x, win.y, win.w, win.h, 1, P.lime, 0x40) end
  F.T(b, win.x + win.w / 2, win.y + win.h / 2 + 2, "?", Z.font_b, math.floor(win.h * 1.1),
    down and P.lamp_white or P.lime, 5, "\\fsp0")
end

function F.draw_edge(b)
  local E = Z.E
  if not E then return end
  F.draw_help_btn(b, E, F.hot_key() == "help")
end

function F.edge_sig()
  local E = Z.E
  return table.concat({
    Z.sw or 0, Z.sh or 0, Z.fs and "F" or "W", Z.mode,
    F.hot_key() == "help" and "h" or "",
    F.phase(), Z.amber and "a" or "g",
  }, "|")
end

function F.edge_paint()
  if not Z.active or not Z.visible or Z.modal or not Z.E then return end
  local sig = F.edge_sig()
  if sig == Z.edge_sig then return end
  local b = F.batch()
  F.in_screen(F.draw_edge, b)
  F.finish(Z.edge, 19, F.emit(b))
  Z.edge_sig = sig
end

function F.draw_key(b, k, down, lit)
  local P = Z.pal
  local x, y, w, h = k.x, k.y, k.w, k.h
  if down then
    F.B(b, x - 1, y - 1, w + 3, h + 5, P.bezel, 0)
    F.cham(b, x, y + 2, w, h - 1, 2.5, P.key_side, 0)
    F.cham(b, x + 1.5, y + 3.4, w - 3, h - 5, 1.8, P.key_down, 0)
    F.B(b, x + 2.5, y + 3.4, w - 5, 1.6, P.black, 0x50)
  else
    F.B(b, x + 1, y + 3, w, h, P.black, 0x60)
    F.cham(b, x, y, w, h, 2.5, P.key_side, 0)
    F.cham(b, x + 1.5, y + 1.2, w - 3, h - 4.6, 1.8, P.key, 0)
    F.B(b, x + 2.5, y + 2.2, w - 5, (h - 6) * 0.38, P.key_top, 0)
    F.B(b, x + 3, y + 1.2, w - 6, 1, P.key_hi, 0x40)
    F.B(b, x + 1.5, y + h - 3.4, w - 3, 1, P.key_lo, 0)
  end
  local ink = lit and P.lime or P.key_ink
  local ly = down and (y + 4.4) or (y + 2.6)
  F.B(b, x + 5, ly, w - 10, 2.2, P.led_slot, 0)
  if lit then
    F.B(b, x + 5, ly, w - 10, 2.2, F.key_led_col(k.id), 0)
  end
  if F.key_is_transport(k.id) then
    local iy = down and (y + 5) or (y + 2)
    F.transport_glyph(b, k.id, x, iy, w, h - 8, ink, down and Z.pal.key_down or Z.pal.key)
  else
    local label = k.legend or ""
    local fs = 17
    if #label >= 7 then fs = 15 end
    if w < 58 then fs = math.min(fs, 15) end
    local ty = y + (down and 3.6 or 1.4) + (h - 5) * 0.5
    F.T(b, x + w * 0.5, ty, label, Z.font_b, fs, ink, 5, "\\fsp0.15")
  end
end

function F.key_up(b, k)
  F.draw_key(b, k, false, false)
end

function F.key_down(b, k)
  F.draw_key(b, k, true, true)
end

function F.lamp_well(b, L, lit)
  local P = Z.pal
  local x, y, w, h = L.x, L.y, L.w, L.h
  F.B(b, x, y, w, h, P.lamp_well, 0)
  F.B(b, x, y, w, 1, P.black, 0)
  F.B(b, x, y + h - 1, w, 1, P.lamp_ridge, 0)
  F.B(b, x + 1, y + 1, w - 2, 1, P.lamp_hi, lit and 0x70 or 0xB0)
end

function F.lamp_bloom(b, L, col)
  -- Soft glow from stacked translucent rects, no blur filter.
  local x, y, w, h = L.x, L.y, L.w, L.h
  F.B(b, x - 2, y - 2, w + 4, h + 4, col, 0xC0)
  F.B(b, x - 1, y - 1, w + 2, h + 2, col, 0x90)
  F.B(b, x, y, w, h, col, 0x40)
  F.B(b, x + 2, y + 2, w - 4, h - 4, col, 0x20)
end

-- ---------------------------------------------------------------------------
-- 0.2.6 per-song time ruler under the LED track. Ticks: major (labelled) at an
-- adaptive step, medium at half that step, minor in between. The ruler ends at
-- the song's real duration with an END label showing that time. The layout is
-- computed once per (duration, size) and cached; nothing here runs per frame
-- unless the duration or the window size changed. Tick counts are bounded, so a
-- forged huge duration cannot create unbounded work.
-- ---------------------------------------------------------------------------
Z.ruler_cache = {}
-- 0.2.7: the label step is chosen from the measured label text width (Chakra
-- Petch Bold advances) plus a clear gap: centre-to-centre spacing must be at
-- least 1.5x the longest label, and at least the label plus 3 digit widths.
-- Nice major steps: 10 s, 15 s, 30 s, 1, 2, 5, 10, 15, 30 min, 1 h.
local RULER_STEPS = {
  -- { major, medium, minor } in seconds
  { 10, 5, 1 }, { 15, 5, 1 }, { 30, 10, 5 }, { 60, 30, 10 }, { 120, 60, 30 },
  { 300, 60, 30 }, { 600, 300, 60 }, { 900, 300, 60 }, { 1800, 600, 300 },
  { 3600, 1800, 600 },
}
local RULER_MAX_TICKS = 400
local RULER_ADV = {
  ["0"] = 0.652, ["1"] = 0.382, ["2"] = 0.574, ["3"] = 0.603, ["4"] = 0.579,
  ["5"] = 0.606, ["6"] = 0.622, ["7"] = 0.522, ["8"] = 0.638, ["9"] = 0.627,
  [":"] = 0.232, [" "] = 0.272, ["E"] = 0.606, ["N"] = 0.697, ["D"] = 0.688,
}

function F.ruler_label(t)
  t = math.floor(t + 0.5)
  if t < 0 then t = 0 end
  local h = math.floor(t / 3600)
  local m = math.floor(t / 60) % 60
  local sec = t % 60
  if h > 0 then return string.format("%d:%02d:%02d", h, m, sec) end
  return string.format("%d:%02d", m, sec)
end

-- Text width in screen px: glyph advances x font size, plus ASS \fsp spacing
-- (screen px) between characters.
function F.ruler_text_w(text, fs_px, fsp)
  local w, n = 0, #text
  for i = 1, n do
    w = w + (RULER_ADV[text:sub(i, i)] or 0.62) * fs_px
  end
  if n > 1 then w = w + (fsp or 0) * (n - 1) end
  return w
end

-- Pure layout: dur in seconds, width_px = ruler width in screen pixels,
-- label_fs_px / end_fs_px = screen-pixel font sizes of the major labels and the
-- END label. Returns nil for live / unknown / invalid durations.
function F.ruler_layout(dur, width_px, label_fs_px, end_fs_px)
  if type(dur) ~= "number" or dur ~= dur or dur <= 0 or dur == math.huge then return nil end
  width_px = math.max(40, width_px or 600)
  label_fs_px = label_fs_px or 15
  end_fs_px = end_fs_px or 14
  local char_w = RULER_ADV["0"] * label_fs_px
  -- longest label at this scale: the last labelled major, or the END time
  local longest = math.max(
    F.ruler_text_w(F.ruler_label(dur), label_fs_px, 0.2),
    F.ruler_text_w(F.ruler_label(math.max(0, dur - 1)), label_fs_px, 0.2))
  local clear_gap = math.max(0.5 * longest, 3 * char_w)
  local min_gap = longest + clear_gap
  -- step up the nice majors until labels fit; past 1 h keep doubling so a
  -- forged huge duration can never make the labels collide
  local k = 1
  while k < #RULER_STEPS and RULER_STEPS[k][1] / dur * width_px < min_gap do
    k = k + 1
  end
  local major, medium, minor = RULER_STEPS[k][1], RULER_STEPS[k][2], RULER_STEPS[k][3]
  local guard = 0
  while guard < 64 and major / dur * width_px < min_gap do
    major, medium, minor = major * 2, medium * 2, minor * 2
    guard = guard + 1
  end
  -- bound the tick count on its own: thin out minor, then medium ticks
  guard = 0
  while guard < 64 and math.floor((dur - 0.001) / minor) > RULER_MAX_TICKS do
    if minor < medium then minor = minor * 2
    elseif medium < major then medium, minor = medium * 2, medium * 2
    else major, medium, minor = major * 2, medium * 2, minor * 2 end
    guard = guard + 1
  end
  local ticks, labels = {}, {}
  local n = 0
  local t = minor
  while t < dur - 0.001 and n < RULER_MAX_TICKS do
    local kind = "minor"
    local r = t / major
    if math.abs(r - math.floor(r + 0.5)) < 1e-6 then kind = "major"
    else
      local rm = t / medium
      if math.abs(rm - math.floor(rm + 0.5)) < 1e-6 then kind = "medium" end
    end
    -- drop minor ticks that would be closer than 4 px
    if kind ~= "minor" or minor / dur * width_px >= 4 then
      n = n + 1
      ticks[n] = { t = t, kind = kind }
      if kind == "major" then
        labels[#labels + 1] = { t = t, text = F.ruler_label(t) }
      end
    end
    t = t + minor
  end
  -- END label is right-aligned at the right edge; drop a major label whose
  -- right edge would come within the clear gap of the END label's left edge.
  local end_text = F.ruler_label(dur)
  local end_w = F.ruler_text_w("END " .. end_text, end_fs_px, 0.4)
  local end_left = width_px - end_w
  local end_clear = 2 * char_w
  local keep = {}
  for _, L in ipairs(labels) do
    local x = L.t / dur * width_px
    local right = x + F.ruler_text_w(L.text, label_fs_px, 0.2) * 0.5
    -- 0.2.7b (Nik, 9:46 PM): keep the last major on short songs when it fits
    -- beside END: about 2 digit widths of clear space, not the full label spacing.
    if end_left - right >= end_clear then keep[#keep + 1] = L end
  end
  return { dur = dur, major = major, medium = medium, minor = minor, ticks = ticks,
           labels = keep, end_text = end_text, n = n, min_gap = min_gap, longest = longest }
end

function F.ruler_duration()
  if F.live_now() then return nil end
  local dur = mp.get_property_number("duration")
  if not dur or dur ~= dur or dur <= 0 then return nil end
  return dur
end

function F.ruler_cached(tl)
  local dur = F.ruler_duration()
  local wpx = tl.w * (Z.s or 1)
  local key = string.format("%s:%.1f:%d", tostring(dur and math.floor(dur * 100 + 0.5) or "live"), wpx, Z.sh or 0)
  if Z.ruler_cache.key == key then return Z.ruler_cache.layout, Z.ruler_cache.live end
  -- 0.2.7: measured label widths use the screen-pixel font sizes F.draw_ruler draws.
  local sc = Z.s or 1
  local lfs = F.lab_fs(15, 13) * sc
  local efs = F.lab_fs(14, 12) * sc
  local layout = dur and F.ruler_layout(dur, wpx, lfs, efs) or nil
  Z.ruler_cache = { key = key, layout = layout, live = (layout == nil) }
  return layout, layout == nil
end

function F.draw_ruler(b, tl)
  local P = Z.pal
  local R = F.ruler_cached(tl)
  local tick_col = P.legend
  if not R then
    -- Live / unknown duration: plain evenly spaced unlabelled ticks + LIVE.
    local i = 0
    while i <= 8 do
      local x = tl.x + tl.w * i / 8
      F.B(b, x - 1, tl.y + 4, 2, 6, tick_col, 0)
      i = i + 1
    end
    F.T(b, tl.x + tl.w, tl.y + 14, "LIVE", Z.font_b, F.lab_fs(14, 12), P.red, 9, "\\fsp1")
    return
  end
  local dur = R.dur
  for _, tk in ipairs(R.ticks) do
    local x = tl.x + tl.w * tk.t / dur
    if tk.kind == "major" then
      F.B(b, x - 1.2, tl.y + 4, 2.4, 9, tick_col, 0)
    elseif tk.kind == "medium" then
      F.B(b, x - 1, tl.y + 4, 2, 6.5, tick_col, 0)
    else
      F.B(b, x - 0.8, tl.y + 4, 1.6, 4, P.legend_dim, 0)
    end
  end
  -- end tick
  F.B(b, tl.x + tl.w - 1.2, tl.y + 4, 2.4, 9, P.red, 0)
  local lfs = F.lab_fs(15, 13)
  for _, L in ipairs(R.labels) do
    local x = tl.x + tl.w * L.t / dur
    F.T(b, x, tl.y + 15, L.text, Z.font_b, lfs, P.label, 5, "\\fsp0.2")
  end
  F.T(b, tl.x + tl.w, tl.y + 15, "END " .. R.end_text, Z.font_b, F.lab_fs(14, 12), P.red, 9, "\\fsp0.4")
end

function F.draw_static(b)
  local P = Z.pal
  local bz, lcd = Z.bezel, Z.lcd
  -- Soft contact shadow above the cluster, then the machined bezel.
  F.B(b, bz.x + 4, bz.y - 6, bz.w - 8, 2, P.black, 0xE0)
  F.B(b, bz.x + 2, bz.y - 4, bz.w - 4, 2, P.black, 0xC8)
  F.B(b, bz.x + 1, bz.y - 2, bz.w - 2, 2, P.black, 0xA0)
  F.cham(b, bz.x, bz.y, bz.w, bz.h, 7, P.edge, 0)
  F.cham(b, bz.x + 1, bz.y + 1, bz.w - 2, bz.h - 2, 6, P.bezel, 0)
  F.B(b, bz.x + 8, bz.y + 2, bz.w - 16, 5, P.bezel_top, 0)
  F.B(b, bz.x + 8, bz.y + 1.5, bz.w - 16, 1, P.bezel_hi, 0x50)
  F.B(b, bz.x + 8, bz.y + bz.h - 3, bz.w - 16, 1.5, P.bezel_lo, 0)
  -- Recessed LCD glass.
  F.B(b, lcd.x - 2, lcd.y - 2, lcd.w + 4, lcd.h + 4, P.bezel_lo, 0)
  F.B(b, lcd.x, lcd.y, lcd.w, lcd.h, P.face, 0)
  F.B(b, lcd.x, lcd.y, lcd.w, 3, P.black, 0x60)
  F.B(b, lcd.x, lcd.y + 3, lcd.w, 3, P.black, 0xA8)
  F.B(b, lcd.x, lcd.y + lcd.h - 1, lcd.w, 1, P.glass_hi, 0xE4)
  -- Left gutter, SYS gone: roundel, SOUND and TIME centred on the gutter's axis.
  F.roundel(b, 90, 742, 23)
  F.T(b, 90, 774, "SOUND", Z.font_b, F.lab_fs(17, 15), P.label, 8, "\\fsp1.5")
  F.T(b, 90, 812, "TIME", Z.font_b, F.lab_fs(17, 15), P.label, 8, "\\fsp1.5")
  -- Ghost bars under the tach curve (bars style only; VU/scope draw a centre line).
  local i = 1
  if not F.sweep() and F.vis_mode() ~= "bars" then i = Z.NV + 1 end
  while i <= Z.NV do
    local x, y, w, h = F.vis_seg(i)
    F.R(b, x, y, w, h, P.ghost, 0)
    i = i + 1
  end
  -- Timeline: 32-LED track (unchanged) and, 0.2.6, a real per-song time ruler.
  local tl = Z.tl
  Z.tl_leds = 32
  local nled, gapl, ledh = Z.tl_leds, 1.4, 5
  local ledw = (tl.w - (nled - 1) * gapl) / nled
  local ly0 = tl.y - 3
  i = 1
  while i <= nled do
    local x = tl.x + (i - 1) * (ledw + gapl)
    local redz = (i - 0.5) / nled >= 0.875
    F.B(b, x, ly0, ledw, ledh, redz and P.vol_r or P.ghost, 0)
    i = i + 1
  end
  F.draw_ruler(b, tl)
  -- Elapsed LCD and the countdown under it.
  local sb = Z.speed_box
  F.window(b, sb)
  F.T(b, sb.x + 11, sb.y + sb.h / 2, "ELAPSED", Z.font_b, F.lab_fs(14, 12), P.label, 5, "\\frz90\\fsp1.5")
  local ex, ey, edw, edh, egap, etext = F.el_geom()
  F.digs(b, ex, ey, edw, edh, etext, P.ghost_win, egap)
  local rb = Z.rem_box
  F.window(b, rb)
  F.T(b, rb.x + 6, rb.y + 12, "REMAIN", Z.font_b, F.lab_fs(13, 12), P.label, 4, "\\fsp0.6")
  local rx, ry, rdw, rdh, rgap, rtext = F.rem_geom()
  F.drum_cells(b, rx, ry, rdw, rdh, rtext, rgap)
  F.digs(b, rx, ry, rdw, rdh, rtext, P.ghost_win, rgap)
  local cx, cy, cdw, cdh, cgap, ctext = F.rem_cs_geom()
  F.T(b, cx - 1, cy + cdh * 0.72, ".", Z.font_b, 12, P.ghost_win, 5)
  F.drum_cells(b, cx + 3, cy, cdw, cdh, ctext, cgap)
  F.digs(b, cx + 3, cy, cdw, cdh, ctext, P.ghost_win, cgap)
  F.T(b, cx + 3 + F.digs_w(ctext, cdw, cgap) * 0.5, rb.y + rb.h - 2.2, "cs", Z.font_b, F.lab_fs(11, 10), P.label, 8, "\\fsp0.4")
  -- Labels sit under the second digit  -- Labels sit under the second digit of each pair: positions 2,5,8,11 of -DD:HH:MM:SS
  do
    local marks = { { 2, "D" }, { 5, "H" }, { 8, "M" }, { 11, "S" } }
    local mi = 1
    while mi <= #marks do
      local cursor, j = rx, 1
      while j < marks[mi][1] do
        cursor = cursor + F.char_w(rtext:sub(j, j), rdw, rgap)
        j = j + 1
      end
      F.T(b, cursor + rdw * 0.5, rb.y + rb.h - 2.2, marks[mi][2], Z.font_b, F.lab_fs(11, 10), P.label, 8, "\\fsp0.6")
      mi = mi + 1
    end
  end
  -- VDO mark and the dedication, same face weight, near each other.
  local la = Z.legend_at
  F.T(b, la.x, la.y - 1, "VDO", Z.font_b, 18, P.legend, 7, "\\fsp4")
  if Z.legend_text ~= "" then
    F.T(b, la.x, la.y + 20, Z.legend_text, Z.font_sb, 18, P.legend, 7, "\\fsp0.6")
  end
  -- Clock with printed AM / PM, larger type.
  local cb = Z.clock_box
  F.window(b, cb)
  F.digs(b, cb.x + 8, cb.y + 6, 22, 30, "88:88", P.ghost_win, 5)
  F.T(b, cb.x + cb.w - 8, cb.y + 7, "AM", Z.font_b, 16, P.ghost_icon, 9, "\\fsp0.8")
  F.T(b, cb.x + cb.w - 8, cb.y + 24, "PM", Z.font_b, 16, P.ghost_icon, 9, "\\fsp0.8")
  -- Odometer / outside-temp window. Legend is lit so it can change.
  local ob = Z.odo_box
  F.window(b, ob)
  if (Z.odo_mode or "temp") == "temp" and F.phase() ~= "bobi" then
    local tg = F.temp_geom()
    F.digs(b, tg.x, tg.y, tg.dw, tg.dh, tg.ghost, P.ghost_win, tg.gap)
    F.T(b, ob.x + ob.w - 7, ob.y + ob.h / 2 + 1, F.odo_legend(), Z.font_b, 30, P.ghost_icon, 6, "\\fsp0.4")
    F.snowflake(b, ob.x + 18, ob.y + ob.h / 2, 9, P.ghost_win, 0)
  else
    local ox, oy, odw, odh, ogap, otext = F.odo_geom()
    F.drum_cells(b, ox, oy, odw, odh, otext, ogap)
    F.digs(b, ox, oy, odw, odh, otext, P.ghost_win, ogap)
  end
  F.window(b, Z.title_box)
  -- Telltale strip: flat VDO colour blocks between two thin rules.
  F.telltale_band(b)
  i = 1
  while i <= #Z.lamp_boxes do
    F.draw_telltale(b, Z.lamp_boxes[i], 0, true)
    i = i + 1
  end
  -- VOL coolant gauge (right edge of the dash): strip, dim blocks, ghost digits.
  F.draw_vol_stack(b, 0, false, false, "static")
  -- Faint glass sheen across the top-left, over the ghosts.
  F.poly(b, P.glass_hi, 0xF6, { lcd.x + 4, lcd.y + 6, lcd.x + 620, lcd.y + 6, lcd.x + 560, lcd.y + 40, lcd.x + 4, lcd.y + 40 })
  -- Molded keys (raised / unlit). Group gaps stay; no silkscreen labels.
  i = 1
  while i <= #Z.key_boxes do
    F.key_up(b, Z.key_boxes[i])
    i = i + 1
  end
  if Z.keys_tab then
    local t = Z.keys_tab
    F.B(b, t.x + 1, t.y + 2, t.w, t.h, P.black, 0x60)
    F.cham(b, t.x, t.y, t.w, t.h, 2.2, P.key_side, 0)
    F.cham(b, t.x + 1.4, t.y + 1, t.w - 2.8, t.h - 3.2, 1.6, P.key, 0)
    F.B(b, t.x + 2, t.y + 1, t.w - 4, 1, P.key_hi, 0x50)
    F.T(b, t.x + t.w * 0.5, t.y + t.h * 0.48, t.legend, Z.font_b, 13, P.key_ink, 5, "\\fsp0.8")
  end
end

-- 0.2.6: SOUND graphic styles, cycled by a click on the spectrum (never a seek).
-- 1 bars (the original LED bars), 2 vu (mirrored from a centre line), 3 scope
-- (thin oscilloscope-style wave line). Same Z.vis / Z.pk band data, no filters.
local VIS_MODES = { "bars", "vu", "scope" }

function F.vis_path()
  return F.state_dir() .. "/golf2-vis"
end

function F.vis_mode()
  if Z.vismode then return Z.vismode end
  local m = "bars"
  local f = io.open(F.vis_path(), "r")
  if f then
    local body = f:read(64) or ""
    f:close()
    local v = body:match("mode=(%a+)")
    for _, k in ipairs(VIS_MODES) do if v == k then m = k end end
  end
  Z.vismode = m
  return m
end

function F.vis_cycle()
  local cur = F.vis_mode()
  local nxt = VIS_MODES[1]
  for k, v in ipairs(VIS_MODES) do
    if v == cur then nxt = VIS_MODES[k % #VIS_MODES + 1] end
  end
  Z.vismode = nxt
  -- Written only on change, atomically.
  local dir = F.state_dir()
  os.execute("mkdir -p " .. string.format("%q", dir))
  local tmp = F.vis_path() .. ".tmp"
  local f = io.open(tmp, "w")
  if f then
    f:write("mode=" .. nxt .. "\n")
    f:close()
    os.rename(tmp, F.vis_path())
  end
  Z.vis_hint = mp.get_time() + 1.0
  if Z.vis_hint_t then Z.vis_hint_t:kill() end
  Z.vis_hint_t = mp.add_timeout(1.05, function()
    Z.vis_hint_t, Z.vis_hint = nil, nil
    Z.sig = nil
    if Z.active and Z.visible then F.paint() end
  end)
  Z.fired[#Z.fired + 1] = "vis:" .. nxt
  Z.sig = nil
  if Z.visible and not Z.modal then F.paint() end
end

local VIS_HINT = { bars = "LED BARS", vu = "MIRRORED VU", scope = "SCOPE" }

function F.draw_vis_hint(b)
  if not Z.vis_hint or mp.get_time() > Z.vis_hint then return end
  local P = Z.pal
  local v = Z.V
  local txt = VIS_HINT[F.vis_mode()] or ""
  local w, h = 12 + #txt * 7.2, 20
  local x = v.x + v.w - w - 6
  local y = 710
  F.B(b, x + 1, y + 3, w, h, P.black, 0x60)
  F.cham(b, x, y, w, h, 2.5, P.key_side, 0)
  F.cham(b, x + 1.5, y + 1.2, w - 3, h - 4.6, 1.8, P.key, 0)
  F.T(b, x + w / 2, y + (h - 3) / 2, txt, Z.font_b, F.lab_fs(12, 11), P.legend, 5, "\\fsp1")
end

-- Mirrored VU and scope. Each band uses the same level and peak-hold as the bars.
function F.draw_vis_alt(b, mode, live)
  local P = Z.pal
  local v = Z.V
  -- Centre line: middle of the tallest ghost bar under the tach curve.
  local cy = v.base - v.h1 * 0.5
  F.B(b, v.x, cy - 0.6, v.w, 1.2, P.legend_dim, 0x60)
  local prev_x, prev_up, prev_dn
  local i = 1
  while i <= Z.NV do
    local x, _, w, h, base = F.vis_seg(i)
    local lvl = math.min(1, Z.vis[i] or 0)
    local pk = Z.pk[i] or 0
    local half = (base - cy)
    local cx = x + w * 0.5
    if mode == "vu" then
      local a = half * lvl
      local red_from = half * 0.84
      if a > 0.3 then
        local body = math.min(a, red_from)
        F.R(b, x, cy - body, w, body * 2, P.teal, 0)
        if a > red_from then
          local tip = a - red_from
          local col = live and P.teal or P.red
          F.R(b, x, cy - a, w, tip, col, 0, "r")
          F.R(b, x, cy + red_from, w, tip, col, 0, "r")
        end
      end
      if pk > lvl + 0.08 then
        local pa = half * math.min(1, pk)
        F.B(b, x, cy - pa - 1.6, w, 1.6, P.teal, 0x40)
        F.B(b, x, cy + pa, w, 1.6, P.teal, 0x40)
      end
    else
      local a = half * lvl
      if prev_x then
        F.line(b, prev_x, prev_up, cx, cy - a, 1.8, P.teal, 0)
        F.line(b, prev_x, prev_dn, cx, cy + a, 1.8, P.teal, 0)
      end
      prev_x, prev_up, prev_dn = cx, cy - a, cy + a
      if pk > lvl + 0.08 then
        local pa = half * math.min(1, pk)
        F.B(b, cx - 0.8, cy - pa - 3, 1.6, 3, P.teal, 0x40)
        F.B(b, cx - 0.8, cy + pa, 1.6, 3, P.teal, 0x40)
      end
    end
    i = i + 1
  end
end

function F.draw_lit(b)
  local P = Z.pal
  local live = F.live_now() and F.phase() == "run"
  local sw = F.sweep()
  local i = 1
  -- Sound visualizer: each bar fills to its band level under the tach curve;
  -- the top of a loud bar runs into the red line.
  -- 0.2.6: the SOUND graphic has three click-cycled styles (bars, mirrored VU, scope).
  local vmode = F.vis_mode()
  if not sw and vmode ~= "bars" then
    F.draw_vis_alt(b, vmode, live)
    i = Z.NV + 1
  end
  while i <= Z.NV do
    local x, y, w, h, base = F.vis_seg(i)
    local v
    if sw then v = (i / Z.NV <= sw) and 1 or 0 else v = Z.vis[i] or 0 end
    if v > 0.004 then
      local lit = h * math.min(1, v)
      local cap = h * 0.84
      F.R(b, x, base - math.min(lit, cap), w, math.min(lit, cap), P.teal, 0)
      if lit > cap then
        F.R(b, x, base - lit, w, lit - cap, live and P.teal or P.red, 0, "r")
      end
    end
    if not sw then
      local pk = Z.pk[i] or 0
      if pk > (Z.vis[i] or 0) + 0.08 then
        F.R(b, x, base - h * math.min(1, pk) - 1.6, w, 1.6, P.teal, 0x40, "p")
      end
    end
    i = i + 1
  end
  F.draw_vis_hint(b)
  -- Timeline LED fill and the playhead.
  local tl = Z.tl
  local f = sw or F.progress()
  local nled, gapl, ledh = Z.tl_leds or 32, 1.4, 5
  local ledw = (tl.w - (nled - 1) * gapl) / nled
  local ly0 = tl.y - 3
  if live then
    i = 1
    while i <= nled do
      local x = tl.x + (i - 1) * (ledw + gapl)
      F.B(b, x, ly0, ledw, ledh, P.teal, 0)
      i = i + 1
    end
  else
    local litn = math.floor(f * nled + 0.0001)
    if f > 0 and litn < 1 then litn = 1 end
    if litn > nled then litn = nled end
    i = 1
    while i <= litn do
      local x = tl.x + (i - 1) * (ledw + gapl)
      local redz = (i - 0.5) / nled >= 0.875
      F.B(b, x, ly0, ledw, ledh, redz and ((i - 0.5) / nled >= 0.95 and P.red or P.amber) or P.lime, 0)
      i = i + 1
    end
    local px = tl.x + tl.w * f
    local near = F.near_end()
    local nc = near and P.red or P.lime
    F.poly(b, nc, 0, { px - 4.5, ly0 - 7, px + 4.5, ly0 - 7, px, ly0 - 1 })
    F.R(b, px - 0.8, ly0 - 2, 1.6, ledh + 6, nc, 0)
  end
  -- Elapsed and remaining.
  local ex, ey, edw, edh, egap = F.el_geom()
  F.digs(b, ex, ey, edw, edh, F.elapsed_text(), P.lime, egap)
  local rem = F.remain_text()
  local rb = Z.rem_box
  local rx, ry, rdw, rdh, rgap, rtext = F.rem_geom()
  if rem == "LIVE" then
    F.T(b, rx + F.digs_w(rtext, rdw, rgap) * 0.5, ry + rdh * 0.5, "LIVE", Z.font_b, 18, P.red, 5, "\\fsp3")
  else
    F.digs_colored(b, rx, ry, rdw, rdh, rem, F.odo_colors(rem, P.lime, P.lime_dim), rgap)
    local cs = F.remain_cs()
    if cs then
      local cx, cy, cdw, cdh, cgap = F.rem_cs_geom()
      F.T(b, cx - 1, cy + cdh * 0.72, ".", Z.font_b, 12, P.lime, 5)
      F.digs_colored(b, cx + 3, cy, cdw, cdh, cs, F.odo_colors(cs, P.lime, P.lime_dim), cgap)
    end
  end
  -- Clock, colon omitted  -- Clock, colon omitted when off so the ghost colon shows through.
  local cb = Z.clock_box
  local hm, ap = F.clock_display()
  F.digs(b, cb.x + 8, cb.y + 6, 22, 30, hm, P.lime, 5)
  if ap == "AM" or ap == "both" then F.T(b, cb.x + cb.w - 8, cb.y + 7, "AM", Z.font_b, 16, P.lime, 9, "\\fsp0.8") end
  if ap == "PM" or ap == "both" then F.T(b, cb.x + cb.w - 8, cb.y + 24, "PM", Z.font_b, 16, P.lime, 9, "\\fsp0.8") end
  -- TEMP / ODO / TRIP / TRK window.
  local ob = Z.odo_box
  local omode = Z.odo_mode or "temp"
  if omode == "temp" and F.phase() ~= "bobi" then
    local odo = F.odo_text()
    local ok = F.temp_has()
    local col = ok and P.lime or P.lime_dim
    local tg = F.temp_geom()
    F.digs(b, tg.x + (tg.n - #tg.text) * (tg.dw + tg.gap), tg.y, tg.dw, tg.dh, tg.text, col, tg.gap)
    F.T(b, ob.x + ob.w - 7, ob.y + ob.h / 2 + 1, F.odo_legend(), Z.font_b, 30, ok and P.legend or P.ghost_icon, 6, "\\fsp0.4")
    if F.temp_ice() then
      F.snowflake(b, ob.x + 18, ob.y + ob.h / 2, 9, P.lime, 0)
    end
  else
    local ox, oy, odw, odh, ogap, otext = F.odo_geom()
    local odo = F.odo_text()
    local oxd = ox
    local tw, gw = F.digs_w(odo, odw, ogap), F.digs_w(otext, odw, ogap)
    if tw < gw then oxd = ox + (gw - tw) end
    F.digs_colored(b, oxd, oy, odw, odh, odo, F.odo_colors(odo, P.lime, P.lime_dim), ogap)
    F.T(b, ob.x + ob.w - 5, ob.y + 13, F.odo_legend(), Z.font_b, 13, P.legend, 6, "\\fsp0.8")
    if Z.odo_hint and omode == "trip" then
      F.T(b, ob.x + ob.w - 5, ob.y + ob.h - 4, "RESET", Z.font_sb, 8, P.lime, 6, "\\fsp1")
    end
  end
  -- Title strip.
  local tb = Z.title_box
  local cue, title, off = F.title_parts()
  if cue then
    F.T(b, tb.x + 8, tb.y + tb.h / 2, cue, Z.font_b, 14, P.lime, 4, "\\fsp2")
  else
    local tk = F.ticker_info(title)
    if tk.scroll then
      local clip = string.format("\\q2\\clip(%d,%d,%d,%d)", math.floor(F.X(tb.x + 3)), math.floor(F.Y(tb.y)),
        math.ceil(F.X(tb.x + tb.w - 3)), math.ceil(F.Y(tb.y + tb.h)))
      F.T(b, tb.x + 8 - off, tb.y + tb.h / 2 + 1, tk.text, Z.font_t, 24, P.lime, 4, clip)
    else
      F.T(b, tb.x + 8, tb.y + tb.h / 2 + 1, title, Z.font_t, 24, P.lime, 4, "\\q2")
    end
  end
  -- Lit telltales: flat ISO colour blocks, short fade, knockout glyphs.
  i = 1
  while i <= #Z.lamp_boxes do
    local L = Z.lamp_boxes[i]
    local amt = (Z.lamp_fade and Z.lamp_fade[L.id]) or (F.lamp_on(L.id) and 1 or 0)
    if amt > 0.01 then
      F.draw_telltale(b, L, amt, false)
    end
    i = i + 1
  end
  -- VOL coolant gauge: solid zone blocks, exact 1 % marker, live 7-segment percent.
  F.draw_vol_stack(b, F.vol_raw(), F.muted(), sw, "lit")
  -- Keys: latched toggles sit pressed-in with a lit icon; a press is momentary.
  local hot = F.hot_key()
  if hot ~= "" then Z.press_down[hot] = true end
  if Z.drawn_hot and Z.drawn_hot ~= "" and Z.drawn_hot ~= hot then Z.press_up[Z.drawn_hot] = true end
  Z.drawn_hot = hot
  i = 1
  while i <= #Z.key_boxes do
    local k = Z.key_boxes[i]
    local latched = F.key_latched(k.id)
    if k.id == hot or latched then
      F.draw_key(b, k, true, true)
    end
    i = i + 1
  end
end

function F.overlays_make()
  if Z.static then return end
  Z.static = mp.create_osd_overlay("ass-events")
  Z.lit = mp.create_osd_overlay("ass-events")
  Z.edge = mp.create_osd_overlay("ass-events")
  Z.time = mp.create_osd_overlay("ass-events")
  Z.static.z = 21
  Z.lit.z = 22
  Z.edge.z = 19
  Z.time.z = 20
end

function F.overlay_drop(ov)
  if not ov then return end
  ov:remove()
  ov.data = nil
  ov._due = false
end

function F.overlays_off()
  F.overlay_drop(Z.static)
  F.overlay_drop(Z.lit)
  F.overlay_drop(Z.edge)
  F.overlay_drop(Z.time)
  Z.static_key, Z.sig, Z.edge_sig, Z.time_sig = nil, nil, nil, nil
end

function F.submit_due()
  Z.submit_t = nil
  local list, i = { Z.static, Z.lit, Z.edge, Z.time }, 1
  while i <= 4 do
    local ov = list[i]
    if ov and ov._due and ov.id then
      ov._due = false
      mp.command_native_async({
        name = "osd-overlay", id = ov.id, format = ov.format or "ass-events",
        data = ov.data, res_x = ov.res_x, res_y = ov.res_y, z = ov.z,
      }, function() end)
    end
    i = i + 1
  end
end

function F.finish(ov, z, data)
  if not ov then return end
  if ov.id and ov.data == data and ov._resx == Z.sw and ov._resy == Z.sh and ov._z == z then
    return
  end
  ov.data = data
  ov._resx, ov._resy, ov._z = Z.sw, Z.sh, z
  ov.res_x, ov.res_y, ov.z = Z.sw, Z.sh, z
  if not ov.id then
    ov:update()
    return
  end
  ov._due = true
  if Z.submit_t then return end
  Z.submit_t = mp.add_timeout(0, F.submit_due)
end

function F.paint_body()
  if not F.geom() then return false end
  F.sample_audio()
  if not Z.hits then F.layout() end
  F.lamp_advance()
  local skey = string.format("%dx%d:%.4f:%s:%s:%s:%s:%s:%s:%s", Z.sw, Z.sh, Z.s,
    Z.amber and "a" or "g", Z.badge, Z.legend_text, Z.mode, F.long_media() and "L" or "S",
    Z.odo_mode or "temp", Z.temp_unit or "F")
  skey = skey .. ":" .. ((Z.odo_mode or "temp") == "temp" and math.max(2, math.min(3, #F.odo_text())) or 0)
  do local rd = F.ruler_duration(); skey = skey .. ":" .. (rd and string.format("%.2f", rd) or "live") end
  skey = skey .. ":" .. ((not F.sweep() and F.vis_mode() ~= "bars") and "noghost" or "ghost")
  if skey ~= Z.static_key then
    F.overlays_make()
    F.layout()
    local b = F.batch()
    F.draw_static(b)
    F.finish(Z.static, 21, F.emit(b))
    Z.static_key = skey
    Z.sig = nil
  end
  local sig = F.signature()
  if sig ~= Z.sig then
    local b = F.batch()
    F.draw_lit(b)
    F.finish(Z.lit, 22, F.emit(b))
    Z.sig = sig
  end
  F.edge_paint()
  return true
end

local thread_now
do
  local ok, ffi = pcall(require, "ffi")
  if ok then
    -- Same declaration as 300zx.lua. Both skins share one process, and a second
    -- clock_gettime prototype with a different struct makes the other skin's
    -- paint throw (and the HUD script dies). pcall so a repeat cannot abort.
    pcall(ffi.cdef, [[
      typedef struct omr_timespec { long tv_sec; long tv_nsec; } omr_timespec;
      int clock_gettime(int clk_id, struct omr_timespec *tp);
    ]])
    local ts_ok, ts = pcall(ffi.new, "struct omr_timespec")
    if not ts_ok then ts = nil end
    if ts then
      thread_now = function()
        ffi.C.clock_gettime(3, ts)
        return tonumber(ts.tv_sec) + tonumber(ts.tv_nsec) / 1e9
      end
    end
  end
end

function F.note(ms)
  if not Z.t_ready then Z.t_ready = mp.get_time() + 1.0 end
  if mp.get_time() < Z.t_ready then return end
  local n = Z.sn or 0
  if n < 240 then n = n + 1 else n = (Z.si or 0) % 240 + 1 end
  Z.sn, Z.si = math.min((Z.sn or 0) + 1, 240), n
  Z.samples[n] = ms
  Z.last_ms = ms
end

function F.paint()
  if Z.defer_paint or Z.painting or not Z.active or not Z.visible or Z.modal then return end
  Z.painting = true
  F.af_sync()
  collectgarbage("stop")
  local now = thread_now or mp.get_time
  local t0 = now()
  local ok, drew = pcall(F.paint_body)
  local ms = (now() - t0) * 1000
  collectgarbage("restart")
  Z.painting = false
  if not ok then
    msg.error("golf2 paint: " .. tostring(drew))
    return
  end
  if drew then F.note(ms) end
  pcall(function()
    mp.set_property("user-data/omaraptor-golf2-ms", string.format("%.3f", Z.last_ms or ms))
  end)
  collectgarbage("step", 80)
end

function F.tick()
  if not Z.active or not Z.visible or Z.modal then return end
  F.odo_tick()
  F.odo_save(false)
  F.paint()
end

function F.retune()
  if not Z.active or not Z.visible or Z.modal then
    if Z.timer then Z.timer:kill(); Z.timer = nil end
    return
  end
  local play = not Z.paused and not mp.get_property_bool("idle-active")
  local iv = play and (1 / 14) or 0.5
  if not Z.timer then
    Z.timer = mp.add_periodic_timer(iv, F.tick)
    return
  end
  if math.abs((Z.timer.timeout or 0) - iv) > 0.0001 or not Z.timer:is_enabled() then
    Z.timer:kill()
    Z.timer.timeout = iv
    Z.timer:resume()
  end
end

function F.flush_arm()
  if Z.flush_timer or not Z.active or not Z.visible then return end
  Z.flush_timer = mp.add_periodic_timer(1.0, F.flush)
end

function F.flush_stop()
  if Z.flush_timer then Z.flush_timer:kill(); Z.flush_timer = nil end
end

function F.mark_visible()
  pcall(function()
    mp.set_property("user-data/omaraptor-golf2-visible", Z.visible and "true" or "false")
  end)
end

function F.arm_hide(secs)
  if Z.hide_t then Z.hide_t:kill(); Z.hide_t = nil end
  if Z.paused or Z.pinned or Z.modal or not Z.visible then return end
  Z.hide_t = mp.add_timeout(secs or 7, function()
    Z.hide_t = nil
    if not Z.active or Z.drag or Z.paused or Z.pinned or Z.modal then return end
    F.hide()
  end)
end

function F.show()
  if not Z.active or Z.modal or Z.noboot then return end
  F.overlays_make()
  local was = Z.visible
  Z.visible = true
  F.mark_visible()
  F.retune()
  F.af_sync()
  F.flush_arm()
  if not was then F.paint() end
end

function F.hide()
  Z.visible = false
  Z.drag = nil
  if Z.hide_t then Z.hide_t:kill(); Z.hide_t = nil end
  if Z.submit_t then Z.submit_t:kill(); Z.submit_t = nil end
  if Z.static then Z.static._due = false end
  if Z.lit then Z.lit._due = false end
  if Z.edge then Z.edge._due = false end
  if Z.time then Z.time._due = false end
  F.overlays_off()
  F.af_drop()
  F.flush_stop()
  if Z.timer then Z.timer:kill(); Z.timer = nil end
  F.mark_visible()
end

function F.speed_index()
  local cur = mp.get_property_number("speed") or 1
  local best, i = 1, 1
  while i <= #Z.speeds do
    if math.abs(Z.speeds[i] - cur) < math.abs(Z.speeds[best] - cur) then best = i end
    i = i + 1
  end
  return best
end

-- keys: clamp. lamp left-click: wrap from 2x back to 1x (not 0.5).
function F.speed_step(dir, wrap)
  local j = F.speed_index() + dir
  if wrap and dir > 0 and j > #Z.speeds then
    local i = 1
    while i <= #Z.speeds do
      if math.abs(Z.speeds[i] - 1) < 0.001 then j = i; break end
      i = i + 1
    end
  elseif j < 1 then j = 1
  elseif j > #Z.speeds then j = #Z.speeds end
  mp.set_property_number("speed", Z.speeds[j])
end

function F.speed_reset()
  mp.set_property_number("speed", 1)
end

function F.clamp01(v)
  if v < 0 then return 0 elseif v > 1 then return 1 end
  return v
end

-- Grab bookkeeping for the screen-space tapes: grabbing the pointer box keeps
-- the offset (no jump), exactly like F-22's tapes. Returns false when the
-- press was handled outright (LIVE edge jump).
function F.drag_begin(hit, m)
  hit.my0, hit.moved, hit.gbox, hit.gdy = m.y, false, false, 0
  return true
end

function F.apply_drag(m, final)
  local d = Z.drag
  if not d or not m then return end
  if d.my0 and math.abs(m.y - d.my0) > 3 then d.moved = true end
  local E = Z.E
  if d.drag == "seek" then
    if F.live_now() or F.phase() ~= "run" then return end
    local dur = mp.get_property_number("duration") or 0
    if dur <= 0 then return end
    local f = F.clamp01((m.x - F.X(d.x)) / math.max(1, d.w * Z.s))
    local now = mp.get_time()
    if final or now - (Z.last_seek or 0) > 0.06 then
      mp.commandv("no-osd", "seek", tostring(f * dur), final and "absolute+exact" or "absolute+keyframes")
      Z.last_seek = now
    end
  elseif d.drag == "pvol" then
    local ty, th = d.ty or d.y, d.th or d.h
    local f = F.clamp01(1 - (m.y - F.Y(ty)) / math.max(1, th * Z.s))
    mp.set_property_number("volume", math.floor(f * 100 + 0.5))
  end
end

function F.fire(id)
  if not id or id == "chrome" or id == "" then return end
  local now = mp.get_time()
  if id == Z.fire_id and now - (Z.fire_t or -10) < 0.05 then return end
  Z.fire_id, Z.fire_t = id, now
  Z.fired[#Z.fired + 1] = id
  if #Z.fired > 64 then table.remove(Z.fired, 1) end
  -- Pressed-in look for 0.18 s, then one repaint lets the key spring back.
  Z.hot, Z.hot_until = id, now + 0.18
  if Z.hot_t then Z.hot_t:kill() end
  Z.hot_t = mp.add_timeout(0.19, function()
    Z.hot_t = nil
    Z.sig = nil
    if Z.active and Z.visible and not Z.modal then F.paint() end
  end)
  -- Paint the pushed-in key before the action runs, so keys that open a
  -- panel (HELP, LIST) still show the press.
  Z.sig = nil
  if Z.visible and not Z.modal then F.paint() end
  local a = Z.ctx and Z.ctx.actions
  if id == "play" or id == "hold" then
    if a and a.play then a.play() end
  elseif id == "prev" and a and a.prev then a.prev()
  elseif id == "next" and a and a.next then a.next()
  elseif id == "back" and a and a.back then a.back()
  elseif id == "fwd" and a and a.fwd then a.fwd()
  elseif id == "spd-" then F.speed_step(-1, false)
  elseif id == "spd+" then F.speed_step(1, false)
  elseif id == "spd" then F.speed_step(1, true)
  elseif (id == "vol" or id == "mute") and a and a.vol then a.vol()
  elseif id == "loop" and a and a.loop then a.loop()
  elseif id == "auto" then Z.auto = not Z.auto
  elseif id == "hud" then
    -- Same path as the H hotkey (arm_toggle), which lands in M.toggle_mode.
    if a and a.hud then a.hud() else M.toggle_mode() end
  elseif id == "pin" and a and a.pin then a.pin()
  elseif id == "night" and a and a.night then a.night()
  elseif id == "cc" then
    if (mp.get_property_number("sid") or 0) > 0 then mp.commandv("cycle", "sub-visibility") end
  elseif id == "fs" and a and a.fs then a.fs()
  elseif id == "smaller" and a and a.smaller then a.smaller()
  elseif id == "larger" and a and a.larger then a.larger()
  elseif id == "help" and a and a.help then a.help()
  elseif id == "new" and a and a.new then a.new()
  elseif id == "link" then mp.commandv("script-message", "omaraptor-hud", "prompt")
  end
  Z.sig = nil
  if Z.visible then F.paint() end
end

function F.clear_hold()
  if Z.hold_t then Z.hold_t:kill(); Z.hold_t = nil end
  Z.hold_id, Z.hold_did = nil, false
end

function F.begin_hold(id, secs, fn)
  F.clear_hold()
  Z.hold_id = id
  Z.hold_t = mp.add_timeout(secs or 0.45, function()
    Z.hold_t = nil
    Z.hold_did = true
    fn()
    Z.sig = nil
    if Z.active and Z.visible and not Z.modal then F.paint() end
  end)
end

function F.spd_click(kind)
  -- kind: "up" (wrap), "down", "reset"
  if kind == "down" then F.speed_step(-1, false)
  elseif kind == "reset" then F.speed_reset()
  else F.speed_step(1, true) end
  Z.hot, Z.hot_until = "spd", mp.get_time() + 0.18
  Z.fired[#Z.fired + 1] = "spd:" .. kind
  Z.sig = nil
  if Z.visible then F.paint() end
end

function F.odo_click(long)
  F.odo_load()
  F.temp_load()
  local m = Z.odo_mode or "temp"
  if long and m == "temp" then
    F.temp_toggle_unit()
    Z.fired[#Z.fired + 1] = "temp:unit=" .. (Z.temp_unit or "F")
  elseif long and m == "trip" then
    Z.odo_trip = 0
    Z.odo_hint = mp.get_time() + 1.2
    if Z.hint_t then Z.hint_t:kill() end
    Z.hint_t = mp.add_timeout(1.25, function()
      Z.hint_t, Z.odo_hint = nil, nil
      Z.sig = nil
      if Z.active and Z.visible then F.paint() end
    end)
    Z.fired[#Z.fired + 1] = "odo:reset"
  else
    F.cycle_odo()
    Z.fired[#Z.fired + 1] = "odo:" .. (Z.odo_mode or "temp")
  end
  Z.sig = nil
  if Z.visible then F.paint() end
end

function F.mouse_kind(e)
  local n = (e and (e.key_name or e.key or e.button)) or "MBTN_LEFT"
  n = tostring(n):upper()
  if n:find("RIGHT", 1, true) then return "right" end
  if n:find("MID", 1, true) or n:find("MIDDLE", 1, true) then return "mid" end
  return "left"
end

function F.hit_click(e, ev)
  local m = mp.get_property_native("mouse-pos")
  if not m then return nil end
  local hit = F.hit_at(m.x, m.y)
  if not hit then return nil end
  if hit.id == "chrome" then return true end
  if hit.id == "vis" then
    -- 0.2.6: SOUND spectrum click cycles bars -> VU -> scope. Never seeks.
    if ev == "press" then
      if F.mouse_kind(e) == "left" then F.vis_cycle() end
    end
    return true
  end
  local kind = F.mouse_kind(e)
  if hit.id == "spd" then
    if ev == "down" then
      if kind == "mid" then F.spd_click("reset"); return true end
      if kind == "right" then F.spd_click("down"); return true end
      F.begin_hold("spd", 0.45, function() F.spd_click("reset") end)
      return true
    end
    if ev == "press" then
      if kind == "mid" then F.spd_click("reset")
      elseif kind == "right" then F.spd_click("down")
      else F.spd_click("up") end
      return true
    end
    if ev == "up" and kind == "left" then
      local did = Z.hold_did
      F.clear_hold()
      if not did then F.spd_click("up") end
      return true
    end
    return true
  end
  if hit.id == "odo" then
    if ev == "down" then
      F.begin_hold("odo", 0.45, function() F.odo_click(true) end)
      return true
    end
    if ev == "press" then F.odo_click(false); return true end
    if ev == "up" then
      local did = Z.hold_did
      F.clear_hold()
      if not did then F.odo_click(false) end
      return true
    end
    return true
  end
  if ev == "down" or ev == "press" then
    if hit.drag then
      if hit.sc and not F.drag_begin(hit, m) then return true end
      Z.drag = hit
      F.show()
      F.apply_drag(m, ev ~= "down")
      if ev == "press" then Z.drag = nil end
      Z.sig = nil
      F.paint()
      return true
    end
    F.fire(hit.id)
  end
  return true
end

function F.click(e)
  if not e or not Z.active or Z.modal then return nil end
  local ev = e.event or "press"
  if ev == "up" or ev == "move" then
    if Z.drag then
      local m = mp.get_property_native("mouse-pos") or { x = 0, y = 0 }
      F.apply_drag(m, ev == "up")
      if ev == "up" then Z.drag = nil end
      Z.sig = nil
      F.paint()
      return true
    end
    if ev == "up" and Z.hold_id then return F.hit_click(e, "up") end
    return ev == "up" and true or nil
  end
  if ev ~= "down" and ev ~= "press" then return true end
  return F.hit_click(e, ev)
end

function F.on_extra_mouse(e)
  if not Z.active or Z.modal or not Z.visible or not e then return end
  local ev = e.event or "press"
  if ev ~= "down" and ev ~= "press" and ev ~= "up" then return end
  F.click(e)
end

function F.on_mouse(_, m)
  if not Z.active or not m then return end
  if Z.drag then
    F.apply_drag(m, false)
    Z.sig = nil
    if Z.visible then F.paint() end
  end
end

function F.on_pause(_, paused)
  if not Z.active then return end
  local was = Z.paused
  Z.paused = paused and true or false
  if Z.paused then
    if Z.hide_t then Z.hide_t:kill(); Z.hide_t = nil end
    if not Z.modal and not Z.noboot then F.show() end
  elseif was and Z.visible and not Z.pinned then
    F.arm_hide(7)
  end
  Z.sig = nil
  F.retune()
  F.af_sync()
  if Z.visible and not Z.modal then F.paint() end
end

function F.on_geom()
  if not Z.active then return end
  Z.static_key = nil
  Z.sig = nil
  if Z.visible and not Z.modal and not Z.painting then F.paint() end
end

-- Live data (volume, title, lamps) only invalidates the lit overlay.
-- time-pos is not observed: the 8 Hz timer paints progress, and a property
-- observer here would rebuild the signature on every demux tick.
function F.on_live()
  if not Z.active then return end
  Z.sig = nil
  if Z.visible and not Z.modal and not Z.painting then F.paint() end
end

function F.observe()
  if Z.obs then return end
  Z.obs = true
  mp.observe_property("mouse-pos", "native", F.on_mouse)
  mp.observe_property("pause", "bool", F.on_pause)
  mp.observe_property("fullscreen", "bool", F.on_geom)
  mp.observe_property("osd-dimensions", "native", F.on_geom)
  mp.observe_property("volume", "number", F.on_live)
  mp.observe_property("mute", "bool", F.on_live)
  mp.observe_property("speed", "number", F.on_live)
  mp.observe_property("loop-file", "native", F.on_live)
  mp.observe_property("media-title", "string", F.on_live)
  mp.observe_property("playlist-pos", "number", F.on_live)
  mp.observe_property("sub-visibility", "bool", F.on_live)
end

function F.unobserve()
  if not Z.obs then return end
  Z.obs = false
  pcall(function() mp.unobserve_property(F.on_mouse) end)
  pcall(function() mp.unobserve_property(F.on_pause) end)
  pcall(function() mp.unobserve_property(F.on_geom) end)
  pcall(function() mp.unobserve_property(F.on_live) end)
end

function F.activate(c)
  local t0 = mp.get_time()
  Z.dead = false
  Z.ctx = c or {}
  Z.active = true
  Z.modal = Z.ctx.modal and true or false
  Z.pinned = Z.ctx.pin and true or false
  Z.t0 = mp.get_time()
  Z.drag = nil
  Z.static_key, Z.sig, Z.edge_sig, Z.time_sig = nil, nil, nil, nil
  Z.defer_paint = true
  Z.paused = mp.get_property_bool("pause") and true or false
  Z.noboot = os.getenv("OMARAPTOR_SANDBOX") == "1" and os.getenv("OMARAPTOR_GOLF2_NOBOOT") == "1"
  F.odo_load()
  F.temp_load()
  Z.odo_tick_t = mp.get_time()
  F.temp_fetch()
  if Z.temp_t then Z.temp_t:kill(); Z.temp_t = nil end
  if os.getenv("OMARAPTOR_SANDBOX") ~= "1" then
    Z.temp_t = mp.add_periodic_timer(900, F.temp_fetch)
  end
  if not Z.mouse_bound then
    Z.mouse_bound = true
    mp.add_key_binding("MBTN_RIGHT", "omaraptor-g2-right", F.on_extra_mouse, { complex = true })
    mp.add_key_binding("MBTN_MID", "omaraptor-g2-mid", F.on_extra_mouse, { complex = true })
  end
  pcall(function() mp.commandv("script-message", "omaraptor-boot-dismiss") end)
  F.observe()
  if Z.modal or Z.noboot then
    Z.visible = false
    Z.defer_paint = false
    F.overlays_off()
    F.mark_visible()
  else
    F.show()
    if not Z.paused and not Z.pinned then F.arm_hide(7) end
    Z.defer_paint = false
    F.paint()
  end
  Z.switch_ms = (mp.get_time() - t0) * 1000
  pcall(function()
    mp.set_property("user-data/omaraptor-golf2-switch-ms", string.format("%.2f", Z.switch_ms))
    mp.set_property("user-data/omaraptor-golf2-ready", "1")
  end)
  F.flush()
end

function F.deactivate()
  if Z.dead then return end
  pcall(F.flush)
  pcall(F.odo_save, true)
  Z.dead = true
  Z.active = false
  Z.modal = false
  Z.visible = false
  Z.drag = nil
  Z.defer_paint = false
  F.clear_hold()
  if Z.hide_t then Z.hide_t:kill(); Z.hide_t = nil end
  if Z.timer then Z.timer:kill(); Z.timer = nil end
  if Z.submit_t then Z.submit_t:kill(); Z.submit_t = nil end
  if Z.temp_t then Z.temp_t:kill(); Z.temp_t = nil end
  if Z.fade_t then Z.fade_t:kill(); Z.fade_t = nil end
  F.flush_stop()
  F.unobserve()
  F.overlays_off()
  F.af_drop()
  if Z.mouse_bound then
    pcall(mp.remove_key_binding, "omaraptor-g2-right")
    pcall(mp.remove_key_binding, "omaraptor-g2-mid")
    Z.mouse_bound = false
  end
  F.mark_visible()
end

function F.pct(arr, n, p)
  if n <= 0 then return 0 end
  local i = math.floor((n - 1) * p + 0.5) + 1
  if i < 1 then i = 1 elseif i > n then i = n end
  return arr[i]
end

function F.flush()
  local n = math.min(Z.sn or 0, 240)
  local arr, sum, maxv = {}, 0, 0
  local i = 1
  while i <= n do
    local v = Z.samples[i] or 0
    arr[i] = v
    sum = sum + v
    if v > maxv then maxv = v end
    i = i + 1
  end
  table.sort(arr)
  local body = string.format(
    '{"n":%d,"p95":%.3f,"max":%.3f,"avg":%.3f,"last":%.3f,"switch_ms":%.3f,"visible":%s,"version":"%s","own_af":%s,"phase":"%s"}',
    n, F.pct(arr, n, 0.95), maxv, n > 0 and (sum / n) or 0, Z.last_ms or 0,
    Z.switch_ms or 0, Z.visible and "true" or "false", Z.ver,
    Z.own_af and "true" or "false", F.phase())
  local path = (os.getenv("XDG_RUNTIME_DIR") or "/tmp") .. "/golf2-stats.json"
  local f = io.open(path, "w")
  if f then f:write(body); f:close() end
  pcall(function()
    mp.set_property("user-data/omaraptor-golf2-ms", string.format("%.3f", Z.last_ms or 0))
    mp.set_property("user-data/omaraptor-golf2-visible", Z.visible and "true" or "false")
  end)
end

function F.keyset(t)
  local out = {}
  for k in pairs(t or {}) do out[#out + 1] = k end
  table.sort(out)
  return table.concat(out, ",")
end

function F.edge_dump()
  local E = Z.E
  if not E then return "" end
  local parts = {}
  local function add(n, r)
    if r then parts[#parts + 1] = string.format("%s:%d,%d,%d,%d", n, r.x, r.y, r.w, r.h) end
  end
  add("help", E.help)
  return table.concat(parts, ";")
end

function F.dump(path)
  local cue, title, off = F.title_parts()
  local lamps, i = {}, 1
  while i <= #Z.lamps do
    local id = Z.lamps[i].id
    if F.lamp_on(id) then lamps[#lamps + 1] = id end
    i = i + 1
  end
  local hm, ap = F.clock_parts()
  local bz = Z.bezel or { x = 0, y = 0, w = 0, h = 0 }
  local keys, k = {}, 1
  while k <= #(Z.key_boxes or {}) do
    local kb = Z.key_boxes[k]
    keys[#keys + 1] = string.format("%s:%.1f:%.1f", kb.id, F.X(kb.x + kb.w / 2), F.Y(kb.y + kb.h / 2))
    k = k + 1
  end
  local lines = {
    "phase=" .. F.phase(),
    "legend=" .. Z.legend_text,
    "odo=" .. F.odo_text(),
    "odo_mode=" .. (Z.odo_mode or "temp"),
    "temp=" .. F.temp_display(),
    "temp_unit=" .. (Z.temp_unit or "F"),
    "temp_ice=" .. (F.temp_ice() and "1" or "0"),
    "temp_ok=" .. (F.temp_has() and "1" or "0"),
    "odo_legend=" .. F.odo_legend(),
    "odo_life=" .. string.format("%.1f", Z.odo_life or 0),
    "odo_trip=" .. string.format("%.1f", Z.odo_trip or 0),
    "elapsed=" .. F.elapsed_text(),
    "remain=" .. F.remain_text(),
    "remain_cs=" .. (F.remain_cs() or ""),
    "clock=" .. F.clock_text(),
    "colon=" .. (F.colon_on() and "1" or "0"),
    "clock_hm=" .. hm,
    "clock_ap=" .. ap,
    "vis=" .. F.vis_q(),
    "level=" .. string.format("%.4f", Z.level or 0),
    "progress=" .. string.format("%.4f", F.progress()),
    "lamps=" .. table.concat(lamps, ","),
    "vol=" .. tostring(mp.get_property_number("volume") or 0),
    "temp_cells=" .. tostring(F.temp_geom().n),
    "tick_cw=" .. tostring(Z.tick_cw),
    "tick_period=" .. tostring(F.ticker_info(mp.get_property("media-title") or mp.get_property("filename") or "").period),
    "edge=" .. F.edge_dump(),
    "speed=" .. tostring(mp.get_property_number("speed") or 1),
    "pos=" .. tostring(mp.get_property_number("time-pos") or 0),
    "dur=" .. tostring(mp.get_property_number("duration") or 0),
    "pl_pos=" .. tostring(F.track_pos()),
    "pl_count=" .. tostring(F.track_count()),
    "paused=" .. (Z.paused and "1" or "0"),
    "mute=" .. (F.muted() and "1" or "0"),
    "live=" .. (F.live_now() and "1" or "0"),
    "near=" .. (F.near_end() and "1" or "0"),
    "af=" .. (Z.own_af and "1" or "0"),
    "amber=" .. (Z.amber and "1" or "0"),
    "badge=" .. Z.badge,
    "dedication=" .. Z.dedication,
    "cue=" .. (cue or ""),
    "title=" .. title,
    "title_off=" .. tostring(off),
    "mode=" .. tostring(Z.mode),
    "loop=" .. (F.loop_on() and "1" or "0"),
    "auto=" .. (Z.auto and "1" or "0"),
    "pin=" .. (Z.pinned and "1" or "0"),
    "night=" .. tostring(F.night_level()),
    "fs=" .. (mp.get_property_bool("fullscreen") and "1" or "0"),
    "sub=" .. tostring(mp.get_property("sub-visibility")),
    "visible=" .. (Z.visible and "1" or "0"),
    "modal=" .. (Z.modal and "1" or "0"),
    "hot=" .. F.hot_key(),
    "fired=" .. table.concat(Z.fired, ","),
    "pressed=" .. F.keyset(Z.press_down),
    "released=" .. F.keyset(Z.press_up),
    "bezel=" .. string.format("%.1f,%.1f,%.1f,%.1f", F.X(bz.x), F.Y(bz.y), bz.w * Z.s, bz.h * Z.s),
    "osd=" .. string.format("%d,%d", Z.sw or 0, Z.sh or 0),
    "keys=" .. table.concat(keys, ";"),
  }
  local f = io.open(path, "w")
  if f then f:write(table.concat(lines, "\n"), "\n"); f:close() end
end

function M.activate(c)
  local ok, err = pcall(F.activate, c)
  if not ok then
    msg.error("golf2 activate: " .. tostring(err))
    pcall(F.deactivate)
  end
end

function M.deactivate()
  pcall(F.deactivate)
end

function M.render()
  if Z.modal or not Z.visible then return end
  F.paint()
end

function M.hit(x, y)
  F.geom()
  if not Z.hits then F.layout() end
  local ok, hit = pcall(F.hit_at, tonumber(x) or -1, tonumber(y) or -1)
  if not ok then return nil end
  return hit
end

function M.click(e)
  local ok, handled = pcall(F.click, e)
  if not ok then
    msg.error("golf2 click: " .. tostring(handled))
    Z.drag = nil
    return nil
  end
  return handled
end

function M.set_modal(on)
  Z.modal = on and true or false
  if not Z.active then return end
  if Z.modal then
    Z.drag = nil
    F.overlays_off()
    F.af_drop()
    if Z.timer then Z.timer:kill(); Z.timer = nil end
  else
    F.show()
    if Z.paused or Z.pinned then
      if Z.hide_t then Z.hide_t:kill(); Z.hide_t = nil end
    else
      F.arm_hide(7)
    end
    F.paint()
  end
end

function M.show() F.show() end
function M.hide() F.hide() end
function M.arm_hide(secs) F.arm_hide(secs) end

function M.arm_show(secs)
  if not Z.active or Z.modal then return end
  F.show()
  if not Z.paused and not Z.pinned then F.arm_hide(secs or 7) end
end

function M.toggle_mode()
  if not Z.active then return end
  Z.mode = (Z.mode == "CRUISE") and "FULL" or "CRUISE"
  Z.static_key, Z.hits = nil, nil
  Z.sig = nil
  if Z.visible then F.paint() end
end

function M.set_pin(on)
  Z.pinned = on and true or false
  if not Z.active then return end
  if Z.pinned then
    F.show()
    if Z.hide_t then Z.hide_t:kill(); Z.hide_t = nil end
  elseif Z.visible and not Z.paused then
    F.arm_hide(7)
  end
  Z.sig = nil
  if Z.visible then F.paint() end
end

function M.stats()
  return { last_ms = Z.last_ms or 0, visible = Z.visible, version = Z.ver, own_af = Z.own_af }
end

function M.selftest()
  local fails = {}
  local function bad(name, cond)
    if not cond then fails[#fails + 1] = name end
  end
  bad("legend", Z.legend_exact == "Bobi's Golf 2 GTi Mk2")
  bad("caps", Z.legend_caps == "BOBI'S GOLF 2 GTI MK2")
  bad("red43", F.red_zone(43))
  bad("red42", not F.red_zone(42))
  bad("b", F.segpat("b") == "cdefg")
  bad("o", F.segpat("o") == "abcdef")
  bad("i", F.segpat("i") == "bc")
  bad("8", F.segpat("8") == "abcdefg")
  bad("hms", F.clock_hms(3725) == "1:02:05" and F.clock_hms(65) == "01:05")
  local g2 = F.af_graph(2)
  bad("ns", g2:find("asetnsamples=n=2048:p=0", 1, true) ~= nil)
  bad("ov", g2:find("measure_overall=none", 1, true) ~= nil)
  bad("bands", g2:find("bandpass=f=16000", 1, true) ~= nil)
  bad("pan", g2:find("pan=stereo|c0=c0|c1=c1", 1, true) ~= nil)
  bad("mono", F.af_graph(1):find("pan=mono|c0=c0", 1, true) ~= nil)
  bad("51", F.af_graph(6):find("pan=5.1|c0=c0|c1=c1|c2=c2|c3=c3|c4=c4|c5=c5", 1, true) ~= nil)
  bad("keys", #Z.keys == 20)
  bad("lamps", #Z.lamps == 11)
  bad("toggle", type(M.toggle_mode) == "function")
  if #fails > 0 then return "fail:" .. table.concat(fails, ",") end
  return "ok"
end

function F.bind()
  if Z.bound then return end
  Z.bound = true
  mp.register_script_message("omaraptor-golf2", function(cmd, arg)
    cmd = tostring(cmd or "")
    if cmd == "hide" then M.hide()
    elseif cmd == "show" then M.arm_show(7)
    elseif cmd == "selftest" then
      local result = M.selftest()
      pcall(function() mp.set_property("user-data/omaraptor-golf2-selftest", result) end)
      local sf = io.open((os.getenv("XDG_RUNTIME_DIR") or "/tmp") .. "/golf2-selftest.txt", "w")
      if sf then sf:write(result, "\n"); sf:close() end
    elseif cmd == "dump" then
      F.dump(tostring(arg or ((os.getenv("XDG_RUNTIME_DIR") or "/tmp") .. "/golf2-dump.txt")))
    elseif cmd == "force-live" then
      if os.getenv("OMARAPTOR_SANDBOX") ~= "1" then return end
      Z.force_live = tostring(arg or "") ~= "0"
      Z.sig = nil
      if Z.visible then F.paint() end
    elseif cmd == "level" then
      if os.getenv("OMARAPTOR_SANDBOX") ~= "1" then return end
      if arg == nil or arg == "" or arg == "off" then Z.force_level = nil
      else Z.force_level = tonumber(arg) or 0 end
      Z.sig = nil
      if Z.visible then F.paint() end
    elseif cmd == "mfa" then
      Z.mfa = (tostring(arg) == "2") and 2 or 1
      Z.sig = nil
      if Z.visible then F.paint() end
    elseif cmd == "phase" then
      if os.getenv("OMARAPTOR_SANDBOX") ~= "1" then return end
      local p = tostring(arg or "")
      if p == "test" or p == "bobi" or p == "run" then Z.phase_lock = p
      elseif p == "off" or p == "" then Z.phase_lock = nil end
      Z.sig = nil
      if Z.visible then F.paint() end
    elseif cmd == "speed" then
      if os.getenv("OMARAPTOR_SANDBOX") ~= "1" then return end
      local a = tostring(arg or "up")
      if a == "down" or a == "reset" or a == "up" then F.spd_click(a) end
    elseif cmd == "colon" then
      if os.getenv("OMARAPTOR_SANDBOX") ~= "1" then return end
      if arg == "on" then Z.force_colon = true
      elseif arg == "off" then Z.force_colon = false
      else Z.force_colon = nil end
      Z.sig = nil
      if Z.visible then F.paint() end
    elseif cmd == "odo" then
      if os.getenv("OMARAPTOR_SANDBOX") ~= "1" then return end
      F.odo_load()
      F.temp_load()
      local a = tostring(arg or "")
      if a == "life" or a:sub(1, 5) == "life=" then
        Z.odo_life = tonumber(a:match("(%d+)")) or 0
        Z.odo_mode = "odo"
      elseif a == "trip" or a:sub(1, 5) == "trip=" then
        Z.odo_trip = tonumber(a:match("(%d+)")) or 0
        Z.odo_mode = "trip"
      elseif a == "trk" then Z.odo_mode = "trk"
      elseif a == "temp" then Z.odo_mode = "temp"
      elseif a == "cycle" then F.cycle_odo()
      elseif a == "reset" then F.odo_click(true)
      elseif a == "flush" then F.odo_save(true)
      end
      Z.static_key, Z.sig = nil, nil
      if Z.visible then F.paint() end
    elseif cmd == "fs" then
      if os.getenv("OMARAPTOR_SANDBOX") ~= "1" then return end
      if arg == "on" then Z.fs_force = true elseif arg == "off" then Z.fs_force = false else Z.fs_force = nil end
      Z.static_key, Z.hits, Z.sig, Z.edge_sig, Z.time_sig = nil, nil, nil, nil, nil
      if Z.visible then F.paint() end
    elseif cmd == "ticker" then
      if os.getenv("OMARAPTOR_SANDBOX") ~= "1" then return end
      if not arg or arg == "" or arg == "off" then Z.force_tick_off = nil else Z.force_tick_off = tonumber(arg) end
      Z.sig = nil
      if Z.visible then F.paint() end
    elseif cmd == "tick-metrics" then
      if os.getenv("OMARAPTOR_SANDBOX") ~= "1" then return end
      Z.tick_cw = tonumber(arg) or Z.tick_cw
      Z.sig = nil
      if Z.visible then F.paint() end
    elseif cmd == "toggle-mode" then
      if os.getenv("OMARAPTOR_SANDBOX") ~= "1" then return end
      M.toggle_mode()
    elseif cmd == "temp" then
      if os.getenv("OMARAPTOR_SANDBOX") ~= "1" then return end
      F.temp_load()
      local a = tostring(arg or "")
      Z.temp_mock = true
      Z.odo_mode = "temp"
      if a == "off" or a == "offline" or a == "stale" then
        Z.temp_c, Z.temp_fetched = nil, 0
      elseif a:sub(1, 5) == "unit=" then
        local u = a:sub(6, 6):upper()
        if u == "C" or u == "F" then Z.temp_unit = u; F.temp_save_unit() end
      elseif a == "toggle" then
        F.temp_toggle_unit()
      else
        local n, u = a:match("([%-%d.]+)%s*([FCfc]?)")
        n = tonumber(n)
        if n then
          u = (u or Z.temp_unit or "F"):upper()
          if u == "C" then Z.temp_c, Z.temp_unit = n, "C"
          else Z.temp_c, Z.temp_unit = (n - 32) * 5 / 9, "F" end
          Z.temp_fetched = os.time()
        end
      end
      Z.static_key, Z.sig = nil, nil
      if Z.visible then F.paint() end
    elseif cmd == "remain" then
      if os.getenv("OMARAPTOR_SANDBOX") ~= "1" then return end
      if not arg or arg == "" or arg == "off" then
        Z.force_remain, Z.force_remain_secs, Z.force_cs = nil, nil, nil
      elseif arg == "LIVE" then
        Z.force_remain, Z.force_remain_secs, Z.force_cs = "LIVE", nil, nil
      else
        local n = tonumber(arg) or 0
        Z.force_remain_secs = n
        Z.force_remain = F.remain_hms(n)
        Z.force_cs = string.format("%02d", math.floor(n * 100 + 1e-6) % 100)
      end
      Z.sig = nil
      if Z.visible then F.paint() end
    elseif cmd == "lamps" then
      if os.getenv("OMARAPTOR_SANDBOX") ~= "1" then return end
      if arg == "on" or arg == "off" then Z.force_lamps = arg else Z.force_lamps = nil end
      Z.sig = nil
      if Z.visible then F.paint() end
    elseif cmd == "clockap" then
      if os.getenv("OMARAPTOR_SANDBOX") ~= "1" then return end
      if arg == "AM" or arg == "PM" then Z.force_ap = arg else Z.force_ap = nil end
      Z.sig = nil
      if Z.visible then F.paint() end
    end
  end)
  mp.register_event("shutdown", function() pcall(M.deactivate) end)
end

F.boot()
F.bind()
return M
