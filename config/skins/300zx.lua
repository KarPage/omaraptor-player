-- 300ZX 1.2.1. Option A, ported from reference/optionA/render.
-- Window layout is the 1600x900 design, scaled uniformly. Fullscreen uses
-- the 1920x1080 design. HOLD and GO stay on the 1.1.1 drawing.
-- @zxband is this skin's 8-band meter. It comes off when the dash hides,
-- when the HUD is LIGHT, and when the skin deactivates. @ytfeq stays.
-- Every function closes over Z and F so the upvalue list stays tiny.
-- The file is dofile'd into omaraptor-hud. Do not register "omaraptor-hud".

local utils = require "mp.utils"
local msg = require "mp.msg"

local Z = {}
local F = {}
local M = {}
-- 1.4.0 track-change roll: digit roll, right-to-left stagger, title wipe, whole transition (s)
local ROLL_D, ROLL_S, WIPE_D, ROLL_END = 0.30, 0.045, 0.42, 0.62

function F.boot()
  Z.PH, Z.AMB, Z.RED = "52DABE", "349CEC", "2840E2"
  Z.PHD, Z.OLV, Z.LINE = "308470", "0E231E", "2C4642"
  Z.INK, Z.AMBG, Z.REDG, Z.GRD = "080E0C", "081628", "0C1034", "101A18"
  Z.PLAY = "B4FAF0"
  Z.GLASS, Z.EDGE, Z.BRK = "0B0F10", "345454", "346860"
  Z.CELL = "0A1814"
  Z.WIN, Z.GBOX, Z.FRAME = "284E48", "284C46", "1E3230"
  Z.RULE, Z.SGRID, Z.ELPB = "263C3C", "162624", "5AA096"
  Z.REMB, Z.DBL, Z.DBL2 = "40766E", "467A78", "243C3A"
  Z.DIMA, Z.TACHU, Z.TACHR = "225046", "14342C", "101646"
  Z.LAMP, Z.PEDGE, Z.PINNER = "0E123A", "2E4850", "0A121A"
  Z.ONAMB, Z.ONPH, Z.OFFR = "0E282E", "0E2C20", "1A225A"
  Z.BGRID, Z.KEYED = "1A2C28", "50A096"
  Z.ty = 0
  -- Primary bloom radius in design pixels. Lit paths and labels are drawn
  -- twice under it (wide faint, tight) and then sharp, matching the mockup's
  -- added gaussian without a full-frame compose.
  Z.bloom = 2.8
  Z.demo = os.getenv("OMARAPTOR_SANDBOX") == "1" and os.getenv("OMARAPTOR_V4DEMO") == "1" or false
  -- Libass indexes the memory font by name ID 1, not the family alone.
  Z.FONT_D, Z.FONT_M, Z.FONT_V = "DSEG7 Classic", "Chakra Petch Medium", "VT323"
  Z.FONT_SB = "Chakra Petch SemiBold"
  Z.DW, Z.DH = 1600, 900
  Z.ver = "1.4.5"
  Z.FONT_B = "Chakra Petch Bold"
  -- Option A ink as libass BGR (BBGGRR). HOLD keeps Z.PH / Z.AMB / Z.RED above.
  Z.VF, Z.VFD, Z.GH = "BEFA78", "5C7634", "1A200C"
  Z.AGL, Z.EDG, Z.AM = "080804", "6C7856", "3AACFF"
  Z.AMD, Z.RD, Z.LAB = "2876B0", "3042F4", "3C96D6"
  Z.FACE, Z.FHI, Z.INKON = "181A12", "5A6446", "0C1004"
  Z.RING, Z.CAP, Z.CAPE = "EBFFD2", "0E0F0A", "4A523A"
  Z.DIMC, Z.LAMPO = "5C6846", "242818"
  Z.FAS, Z.FASE, Z.INN = "060603", "7E8C68", "2A2E1E"
  Z.GRID, Z.TICK, Z.PEAK = "0F1008", "1A1E0E", "EBFFFF"
  Z.RGH, Z.MGH, Z.HERO = "08161E", "0A1C28", "86966E"
  Z.ZN = { { 0.70, "vf" }, { 0.88, "am" }, { 1, "rd" } }
  Z.BUFZ = { { 0.25, "rd" }, { 0.5, "am" }, { 1, "vf" } }
  Z.samples, Z.parts, Z.pstr = {}, {}, {}
  Z.screen, Z.slots, Z.b = {}, {}, {}
  Z.sa, Z.sb, Z.sc, Z.sd = {}, {}, {}, {}
  Z.bands, Z.peaks, Z.pk_t, Z.zero28 = {}, {}, {}, {}
  for i = 1, 28 do
    Z.bands[i], Z.peaks[i], Z.pk_t[i], Z.zero28[i] = 0, 0, 0, 0
  end
  Z.level, Z.lv_l, Z.lv_r, Z.lpeak = 0, 0, 0, 0
  Z.mode = "RACE"
  Z.gmode = "music"   -- 1.4.1: gauge set, "music" (L/R/BASS/LOUD) or "system" (CPU/TEMP/MEM/FAN)
  Z.auto = true
  Z.sys_vol = 50
  Z.flashes = {}
  -- 14 Hz is enough for the meters to read as live. Peak hold uses wall time.
  -- Per-segment bars stay on. A solid run plus a gap mask was measured and
  -- dropped the band score (0.905 -> 0.894), so it is sandbox-only.
  -- Sandbox overrides A/B rate, solid bars, meter blur, and the audio filter.
  Z.hz = 14
  Z.segs = true
  Z.noblur = false
  Z.noaf = false
  -- Halo radius 1.6. Alpha 0x30 (opacity ~0.81) beat 0x4C on the band
  -- score (0.9049 -> 0.9089). Wider and thinner halos both lost match.
  Z.blur = 1.6
  Z.balpha = 0x30
  Z.snap = true
  Z.lsnap = true
  -- 1.3.0 items. Each has a legacy switch (sandbox only) so the suite can prove that the
  -- rest of the dash is byte-identical to 1.2.1 and keep the old match floors.
  Z.ticker = true        -- top strip is an LED ticker (was the level sweep / title line)
  Z.tline = false        -- keep the small title line under the fullscreen ticker
  Z.sysvol_tower = true  -- fullscreen left VOL tower follows the XPS system volume
  Z.sigv = "A"           -- SIGNAL box: "A" spectrum only, "B" L/R moved out
  Z.v13 = true           -- 1.3.0 dash (ticker, hero progress, keycaps, telltales); false = 1.2.1
  Z.bufv = "F"           -- BUF readout: "F" fuel column (1.3.1), "A" ring, "B" numeric with a thin fill line
  Z.pulse = true
  Z.tk_cps = 6           -- 1.4.2 marquee: 6 dot columns/s = 1 character/s, slow steady reading pace
  Z.v131 = true          -- 1.3.1: tach progress sweep, fuel/triple gauge language, lamp tiles
  Z.bgv = "B"            -- 1.3.1 console face: "B" translucent dark charcoal (default), "A" solid, "0" off
  if os.getenv("OMARAPTOR_SANDBOX") == "1" then
    local hz = tonumber(os.getenv("OMARAPTOR_ZX_HZ") or "")
    if hz and hz >= 4 and hz <= 30 then Z.hz = hz end
    if os.getenv("OMARAPTOR_ZX_SOLID") == "1" then Z.segs = false end
    if os.getenv("OMARAPTOR_ZX_NOBLUR") == "1" then Z.noblur = true end
    if os.getenv("OMARAPTOR_ZX_NOAF") == "1" then Z.noaf = true end
    if os.getenv("OMARAPTOR_ZX_NOSNAP") == "1" then Z.snap = false end
    if os.getenv("OMARAPTOR_ZX_NOLSNAP") == "1" then Z.lsnap = false end
    if os.getenv("OMARAPTOR_ZX_TICKER") == "0" then Z.ticker = false end
    if os.getenv("OMARAPTOR_ZX_TITLELINE") == "1" then Z.tline = true end
    if os.getenv("OMARAPTOR_ZX_SYSVOL") == "0" then Z.sysvol_tower = false end
    if os.getenv("OMARAPTOR_ZX_V13") == "0" then Z.v13 = false; Z.v131 = false; Z.bgv = "0"; Z.ticker = false end
    if os.getenv("OMARAPTOR_ZX_V131") == "0" then Z.v131 = false end
    if os.getenv("OMARAPTOR_ZX_TEAL") == "1" then Z.teal = true; Z.VF, Z.VFD, Z.GH = "E8F25A", "7C8A2C", "221E0C" end
    local bgv = os.getenv("OMARAPTOR_ZX_BG")
    if bgv == "A" or bgv == "B" or bgv == "0" then Z.bgv = bgv end
    local bf = os.getenv("OMARAPTOR_ZX_BUF")
    if bf == "A" or bf == "B" then Z.bufv = bf end
    local tc = tonumber(os.getenv("OMARAPTOR_ZX_TKCPS") or "")
    if tc and tc >= 2 and tc <= 30 then Z.tk_cps = tc end
    local sg = os.getenv("OMARAPTOR_ZX_SIGNAL")
    if sg == "A" or sg == "B" or sg == "0" then Z.sigv = sg end
    local br = tonumber(os.getenv("OMARAPTOR_ZX_BLUR") or "")
    if br and br >= 0 and br <= 4 then Z.blur = br end
    local ba = tonumber(os.getenv("OMARAPTOR_ZX_BALPHA") or "")
    if ba and ba >= 0 and ba <= 255 then Z.balpha = math.floor(ba) end
  end
  -- Gauge layout. Nik picked A (gauges beside the times), so A is the only layout.
  -- The old OMARAPTOR_ZX_LAYOUT=B switch is gone; the env var is ignored.
  Z.glayout = "A"
  -- 1.3.1 console face: deep smoky charcoal glass, fine low-contrast grid,
  -- near-black display windows, soft off-white frames and legends
  Z.bg_on = Z.v131 and Z.bgv ~= "0"
  Z.win_left = Z.v131  -- WINDOW keys sit under SIGNAL
  Z.WEDGE, Z.FGRAY, Z.FGRID = "B0B4B8", "2A2622", "3E4240"
  -- Face-print. CCC8C4 was a cool gray that went thin on a small screen.
  -- A8E4FF is RGB 255, 228, 168: lighter than that gray and lighter than
  -- Z.AM, so the Bold captions keep contrast on the near-black windows.
  -- Lit bars stay Z.AM / Z.VF / Z.RD.
  if Z.bg_on then Z.LAB = "A8E4FF" end
  -- Missing-value captions. Brighter than Z.DIMC, quieter than the face-print.
  Z.DIML = Z.bg_on and "78B4D2" or Z.DIMC
  Z.speeds = { 0.5, 0.75, 1, 1.25, 1.5, 1.75, 2 }
  Z.order = {
    "play", "prev", "back", "fwd", "next",
    "vtape", "ttape", "help", "new", "helpcap", "smaller", "larger", "fs",
    "mute_lamp", "hold_lamp", "mute", "loop", "auto", "hud", "pin", "nite", "cc",
    "speed", "vol", "fsvol", "pos", "shift",
    "gauges", "signal",
    "console", "title", "band", "hold",
  }
  Z.SEG = {
    ["0"] = "abcdef", ["1"] = "bc", ["2"] = "abged", ["3"] = "abgcd",
    ["4"] = "fgbc", ["5"] = "afgcd", ["6"] = "afgedc", ["7"] = "abc",
    ["8"] = "abcdefg", ["9"] = "abcdfg", ["-"] = "g", [" "] = "",
    ["O"] = "abcdef", ["F"] = "aefg", ["P"] = "abefg", ["L"] = "def",
    ["A"] = "abcefg", ["U"] = "bcdef", ["S"] = "afgcd", ["E"] = "adefg",
    ["H"] = "bcefg", ["N"] = "abcef", ["C"] = "adef", ["R"] = "abef",
  }
end

function F.mmss(t)
  t = math.max(0, math.floor((tonumber(t) or 0) + 0.5))
  local h = math.floor(t / 3600)
  local m = math.floor(t / 60) % 60
  local s = t % 60
  if h > 0 then return string.format("%d:%02d:%02d", h, m, s) end
  return string.format("%02d:%02d", m, s)
end

function F.vol3(v)
  v = math.floor((tonumber(v) or 0) + 0.5)
  if v < 0 then v = 0 elseif v > 100 then v = 100 end
  return string.format("%03d", v)
end

function F.ghost(s)
  return (tostring(s):gsub("%d", "8"))
end

function F.esc(s)
  s = tostring(s or ""):gsub("[\r\n]", " ")
  s = s:gsub("\\", "\\\\"):gsub("{", "\\{"):gsub("}", "\\}")
  return s
end

function F.db01(db)
  db = tonumber(db)
  if not db or db ~= db or db < -90 then return 0 end
  local v = (db + 42) / 40
  if v < 0 then return 0 elseif v > 1 then return 1 end
  return v
end

function F.is_live(dur, via)
  if not via then return false end
  if dur == nil then return true end
  if dur ~= dur then return true end
  if dur > 6 * 3600 then return true end
  return false
end

function F.geom_of(w, h)
  if not w or w < 64 or not h or h < 64 then return 1, 0, 0 end
  local s = math.min(w / Z.DW, h / Z.DH)
  return s, (w - Z.DW * s) / 2, (h - Z.DH * s) / 2
end

function F.detect_fs()
  -- Cached by observers. Reading osd-width or display-width inside the paint
  -- synced with the libmpv render lock and cost a whole frame (~30 ms, and
  -- ~180 ms for display-width in this headless harness).
  return (Z.fs_flag or Z.max_flag) and true or false
end

function F.apply_geom(w, h)
  w, h = tonumber(w) or 0, tonumber(h) or 0
  if w < 64 or h < 64 then return false end
  if w == Z.sw and h == Z.sh then return false end
  Z.sw, Z.sh = w, h
  Z.chrome_key = ""
  return true
end

function F.geom()
  Z.fs = F.detect_fs()
  -- No window yet (headless idle, or the first moment of a real idle launch):
  -- osd-dimensions stays 0. Draw at 16:9 until a real size arrives. No property
  -- read here; Z.idle is cached by the observer.
  if (not Z.sw or Z.sw < 64) and Z.idle then
    Z.sw, Z.sh = 1920, 1080
  end
  if not Z.sw or Z.sw < 64 or not Z.sh or Z.sh < 64 then return end
  local dw, dh = 1600, 900
  if Z.fs then dw, dh = 1920, 1080 end
  local s = math.min(Z.sw / dw, Z.sh / dh)
  local ox = (Z.sw - dw * s) / 2
  local oy = (Z.sh - dh * s) / 2
  local port, oyT = false, nil
  if Z.fs and Z.sh > Z.sw then
    -- 1.4.4 portrait (ASUS): the 1920 design is split in two bands that share one scale. The deck spans
    -- F-22's deck width (side margin to side margin) with its bottom on F-22's deck bottom; the top bar sits
    -- on F-22's top row and runs margin to margin. The VOL / REM towers already use F-22's tape rects, so
    -- nothing jumps when the skin switches. Design y < 400 is the top band, the rest the deck band.
    local side = math.max(20, math.floor(Z.sw * 0.045))
    local bottom = math.max(20, math.floor(Z.sh * 0.055))
    local u = math.floor(math.max(38, math.min(88, Z.sh * 0.042)) + 0.5)
    s = (Z.sw - 2 * side) / 1480
    ox = Z.sw / 2 - 960 * s
    oy = (Z.sh - bottom) - (1080 - 26) * s
    oyT = bottom + math.floor(u * 0.9) / 2 - 52 * s
    port = true
    Z.pside = side
  end
  if Z.s ~= s or Z.ox ~= ox or Z.oy ~= oy or Z.ddw ~= dw or Z.port ~= port or Z.oyT ~= oyT then
    Z.s, Z.ox, Z.oy, Z.ddw, Z.ddh = s, ox, oy, dw, dh
    Z.port, Z.oyT = port, oyT
    Z.chrome_key = ""
  end
end

-- 1.4.4 portrait: screen y offset for a design y (top band or deck band); landscape is the one offset

function F.oy_at(y)
  if Z.port and y < 400 then return Z.oyT or Z.oy or 0 end
  return Z.oy or 0
end
-- top bar edges in design x: landscape 18 / F-22 help cut; portrait margin to margin like the deck
-- 1.4.6 preview portrait deck: SIGNAL (left) and STATUS (right) panels collapse; the kept middle
-- (VOL, hero, SPD, BUF) is scaled up about its centre and anchored on the deck bottom.
Z.DK = 1.5
function F.dk_push()
  if not Z.port or Z.dk_save then return false end
  local m = F.a_metrics()
  local k = Z.DK
  local s0, ox0, oy0 = Z.s, Z.ox, Z.oy
  local kc = m.bx + (302 + 1220) / 2
  local dc = m.bx + 740
  local ds = s0 * k
  Z.dk_save = { s0, ox0, oy0 }
  Z.s = ds
  Z.ox = ox0 + dc * s0 - kc * ds
  Z.oy = oy0 + (m.by + 242) * s0 - (m.by + 242) * ds
  return true
end
function F.dk_pop()
  local sv = Z.dk_save
  if not sv then return end
  Z.s, Z.ox, Z.oy = sv[1], sv[2], sv[3]
  Z.dk_save = nil
end

function F.tl()
  if Z.port then return ((Z.pside or 0) - (Z.ox or 0)) / (Z.s or 1) end
  return 18
end
function F.tr()
  return ((Z.sw or 0) - (Z.pside or 0) - (Z.ox or 0)) / (Z.s or 1)
end

function F.px(n)
  return math.max(1, math.floor(n * (Z.s or 1) + 0.5))
end

function F.sr(b)
  if b.screen then
    return math.floor(b.x + 0.5), math.floor(b.y + 0.5),
      math.max(1, math.floor(b.w + 0.5)), math.max(1, math.floor(b.h + 0.5))
  end
  local s = Z.s or 1
  local ox, oy = Z.ox or 0, Z.oy or 0
  -- HOLD stays on the 1600x900 design even when the fullscreen design is 1920.
  if b.hold1600 and Z.fs and Z.sw and Z.sw >= 64 then
    s = math.min(Z.sw / 1600, Z.sh / 900)
    ox = (Z.sw - 1600 * s) / 2
    oy = (Z.sh - 900 * s) / 2
  end
  if not b.hold1600 then oy = F.oy_at(b.y) end
  local x = math.floor(ox + b.x * s + 0.5)
  local y = math.floor(oy + b.y * s + 0.5)
  local x2 = math.floor(ox + (b.x + b.w) * s + 0.5)
  local y2 = math.floor(oy + (b.y + b.h) * s + 0.5)
  return x, y, math.max(1, x2 - x), math.max(1, y2 - y)
end

function F.P(s)
  Z.pc = (Z.pc or 0) + 1
  Z.parts[Z.pc] = s
end

function F.begin()
  Z.pc = 0
end

function F.finish(ov, z)
  if not ov then return end
  local hi = Z.pc_hi or 0
  for i = Z.pc + 1, hi do Z.parts[i] = nil end
  if Z.pc > hi then Z.pc_hi = Z.pc end
  local data = table.concat(Z.parts, "\n", 1, Z.pc)
  -- An unchanged overlay stays in libass's cache.
  if ov.id and ov.data == data and ov._zx_resx == Z.sw and ov._zx_resy == Z.sh and ov._zx_z == z then
    return
  end
  ov.data = data
  ov._zx_resx, ov._zx_resy, ov._zx_z = Z.sw, Z.sh, z
  ov.res_x, ov.res_y, ov.z = Z.sw, Z.sh, z
  -- The first update is synchronous so mpv assigns an overlay id.
  if not ov.id then
    ov:update()
    return
  end
  -- command_native_async still waits on the script thread when libass is
  -- busy. Park the submit on the next turn so that wait is outside paint.
  ov._zx_due = true
  if Z.submit_t then return end
  Z.submit_t = mp.add_timeout(0, F.submit_due)
end

function F.submit_due()
  Z.submit_t = nil
  local list, i = { Z.chrome, Z.live, Z.mask, Z.needle, Z.slow }, 1
  while i <= 5 do
    local ov = list[i]
    if ov and ov._zx_due and ov.id then
      ov._zx_due = false
      mp.command_native_async({
        name = "osd-overlay", id = ov.id, format = ov.format or "ass-events",
        data = ov.data, res_x = ov.res_x, res_y = ov.res_y, z = ov.z,
        hidden = ov.hidden and true or false,
      }, function() end)
    end
    i = i + 1
  end
end

-- 1.3.4: a hollow drawing (frame, outline, rule) rasterises to a bitmap the size of its whole
-- bounding box, and the player blends every pixel of that bitmap on every frame. The static
-- chrome carried ~5 Mpx of such empty box (two full-screen frames alone were 4 Mpx). The same
-- drawing is now emitted once per clip rectangle that actually holds ink. Clip rectangles are
-- whole pixels and never overlap, so every pixel is the one the single event drew.
local TILE = 48
function F.tile_runs(paths, n)
  local minx, miny, maxx, maxy = 1e9, 1e9, -1e9, -1e9
  local bb = {}
  for i = 1, n do
    local x0, y0, x1, y1 = 1e9, 1e9, -1e9, -1e9
    for sx, sy in string.gmatch(paths[i], "(%-?%d[%d%.]*) (%-?%d[%d%.]*)") do
      local x, y = tonumber(sx), tonumber(sy)
      if x < x0 then x0 = x end
      if x > x1 then x1 = x end
      if y < y0 then y0 = y end
      if y > y1 then y1 = y end
    end
    bb[i] = { x0, y0, x1, y1 }
    if x0 < minx then minx = x0 end
    if x1 > maxx then maxx = x1 end
    if y0 < miny then miny = y0 end
    if y1 > maxy then maxy = y1 end
  end
  if maxx < minx or (maxx - minx) * (maxy - miny) < 60000 then return nil end
  local gx0, gy0 = math.floor(minx) - 2, math.floor(miny) - 2
  local cols = math.ceil((maxx + 2 - gx0) / TILE)
  local rows = math.ceil((maxy + 2 - gy0) / TILE)
  if cols * rows > 4096 then return nil end
  local mark, marked = {}, 0
  for i = 1, n do
    local b = bb[i]
    local c0 = math.max(0, math.floor((b[1] - 2 - gx0) / TILE))
    local c1 = math.min(cols - 1, math.floor((b[3] + 2 - gx0) / TILE))
    local r0 = math.max(0, math.floor((b[2] - 2 - gy0) / TILE))
    local r1 = math.min(rows - 1, math.floor((b[4] + 2 - gy0) / TILE))
    for r = r0, r1 do
      for c = c0, c1 do
        local k = r * cols + c
        if not mark[k] then mark[k] = true; marked = marked + 1 end
      end
    end
  end
  if marked * 2 > cols * rows then return nil end
  local rects, open = {}, {}
  for r = 0, rows do
    local now, c = {}, 0
    while r < rows and c < cols do
      if mark[r * cols + c] then
        local c0 = c
        while c + 1 < cols and mark[r * cols + c + 1] do c = c + 1 end
        now[c0 .. ":" .. c] = { c0, c }
      end
      c = c + 1
    end
    for key, o in pairs(open) do
      if not now[key] then
        rects[#rects + 1] = { o.c0, o.r0, o.c1, r - 1 }
        open[key] = nil
      end
    end
    for key, run in pairs(now) do
      if not open[key] then open[key] = { c0 = run[1], c1 = run[2], r0 = r } end
    end
  end
  if #rects > 24 then return nil end
  table.sort(rects, function(a, b) if a[2] ~= b[2] then return a[2] < b[2] end return a[1] < b[1] end)
  local out = {}
  for i = 1, #rects do
    local q = rects[i]
    out[i] = { gx0 + q[1] * TILE, gy0 + q[2] * TILE, gx0 + (q[3] + 1) * TILE, gy0 + (q[4] + 1) * TILE }
  end
  return out
end

function F.emit_drawing(posx, color, alpha, extra, paths, n)
  local tail = string.format("\\bord0\\shad0\\1c&H%s&\\1a&H%02X&\\p1%s}%s{\\p0}",
    color, alpha, extra, table.concat(paths, " ", 1, n))
  local runs
  if Z.tile_ok and extra == "" and n >= 2 then runs = F.tile_runs(paths, n) end
  if not runs then
    F.P("{\\an7\\pos(" .. posx .. ",0)" .. tail)
    return
  end
  for i = 1, #runs do
    local r = runs[i]
    F.P(string.format("{\\an7\\pos(%s,0)\\clip(%d,%d,%d,%d)%s", posx, r[1], r[2], r[3], r[4], tail))
  end
end

function F.p_reset()
  Z.pn = 0
end

function F.p_add(x, y, w, h)
  if not w or not h or w < 1 or h < 1 then return end
  Z.pn = Z.pn + 1
  Z.pstr[Z.pn] = string.format("m %d %d l %d %d %d %d %d %d", x, y, x + w, y, x + w, y + h, x, y + h)
end

function F.p_emit(color, alpha)
  if Z.pn == 0 then return end
  F.emit_drawing("0", color, alpha or 0, "", Z.pstr, Z.pn)
  Z.pn = 0
end

function F.dadd(x, y, w, h)
  local sx, sy, sw, sh = F.sr({ x = x, y = y, w = w, h = h })
  F.p_add(sx, sy, sw, sh)
end

function F.fill(x, y, w, h, color, alpha)
  F.p_reset()
  F.dadd(x, y, w, h)
  F.p_emit(color, alpha or 0)
end

function F.frame(x, y, w, h, color, alpha, t)
  t = t or 1
  F.p_reset()
  F.dadd(x, y, w, t)
  F.dadd(x, y + h - t, w, t)
  F.dadd(x, y, t, h)
  F.dadd(x + w - t, y, t, h)
  F.p_emit(color, alpha or 0)
end

function F.panel(x, y, w, h, alpha)
  F.fill(x, y, w, h, Z.INK, alpha or 0x3A)
  F.frame(x, y, w, h, Z.LINE, 0, 1)
end

function F.ev_text(x, y, an, font, fs, color, text, extra)
  return string.format("{\\an%d\\pos(%d,%d)\\bord0\\shad0\\fn%s\\fs%d\\1c&H%s&\\1a&H00&%s}%s",
    an, math.floor(x + 0.5), math.floor(y + 0.5), font, fs, color, extra or "", text)
end

function F.label(x, y, an, text, color, dfs)
  local sx = Z.ox + x * Z.s
  local sy = F.oy_at(y) + y * Z.s
  F.P(F.ev_text(sx, sy, an, Z.FONT_M, math.max(8, F.px(dfs or 11)), color or Z.AMB, text, "\\fsp1"))
end

function F.vtext(x, y, an, text, color, dfs, sp)
  local sx = Z.ox + x * Z.s
  local sy = F.oy_at(y) + y * Z.s
  local extra = "\\fsp" .. tostring(sp or 1)
  F.P(F.ev_text(sx, sy, an, Z.FONT_V, math.max(8, F.px(dfs or 16)), color or Z.AMB, text, extra))
end

function F.digits(right, mid, text, dfs, color)
  local sx = Z.ox + right * Z.s
  local sy = F.oy_at(mid) + mid * Z.s
  local fs = math.max(10, F.px(dfs))
  F.P(F.ev_text(sx, sy, 6, Z.FONT_D, fs, Z.AMBG, F.ghost(text), ""))
  local glow = "\\bord1\\3c&H" .. color .. "&\\3a&HA8&"
  F.P(F.ev_text(sx, sy, 6, Z.FONT_D, fs, color, F.esc(text), glow))
end

function F.clock(right, mid, dfs)
  -- One DSEG run so the colon stays in the font's own slot. Blink recolors
  -- that glyph; splitting HH and MM by an estimated width left a gap.
  local tm = os.date("*t")
  local on = (tm.sec % 2) == 0
  local sx = Z.ox + right * Z.s
  local sy = F.oy_at(mid) + mid * Z.s
  local fs = math.max(10, F.px(dfs))
  F.P(F.ev_text(sx, sy, 6, Z.FONT_D, fs, Z.AMBG, "88:88", ""))
  local col = on and Z.AMB or Z.AMBG
  local body = string.format("{\\c&H%s&}%02d{\\c&H%s&}:{\\c&H%s&}%02d", Z.AMB, tm.hour, col, Z.AMB, tm.min)
  local glow = "\\bord1\\3c&H" .. Z.AMB .. "&\\3a&HA8&"
  F.P(F.ev_text(sx, sy, 6, Z.FONT_D, fs, Z.AMB, body, glow))
end

function F.box(x, y, w, h, id, drag)
  return { x = x, y = y, w = w, h = h, id = id, drag = drag }
end

function F.lamp_boxes(host, names, cols)
  cols = cols or 3
  local gap = 4
  local n = #names
  local rows = math.floor((n + cols - 1) / cols)
  local cw = (host.w - gap * (cols + 1)) / cols
  local ch = (host.h - 16 - gap * (rows + 1)) / rows
  if cw < 8 then cw = 8 end
  if ch < 8 then ch = 8 end
  for i = 1, n do
    local c = (i - 1) % cols
    local r = math.floor((i - 1) / cols)
    local id = names[i]
    Z.b[id] = F.box(
      host.x + gap + c * (cw + gap),
      host.y + 16 + gap + r * (ch + gap),
      cw, ch, id)
  end
  Z.b.live.id = nil
  Z.b.playlamp.id = nil
end

-- Vector drawing for the approved v4 construction (reference/v4spec/render_v4.py).
-- Design space is 1600x900. F.geom_of scales it uniformly; nothing here reflows.

function F.X(x)
  return (Z.ox or 0) + x * (Z.s or 1)
end

function F.Y(y)
  return F.oy_at(y) + y * (Z.s or 1)
end

function F.opa(a)
  local v = math.floor(255 - a + 0.5)
  if v < 0 then return 0 elseif v > 255 then return 255 end
  return v
end

function F.buf_get(i)
  Z.bufs = Z.bufs or {}
  local b = Z.bufs[i]
  if not b then b = {}; Z.bufs[i] = b end
  b.n = 0
  return b
end

-- Screen-space vertex list -> ASS path.
function F.path(xs, ys, n)
  local parts = { string.format("m %.2f %.2f", xs[1], ys[1]) }
  for i = 2, n do parts[i] = string.format("l %.2f %.2f", xs[i], ys[i]) end
  return table.concat(parts, " ")
end

function F.bpoly(b, ...)
  local narg = select("#", ...)
  if narg < 6 then return end
  local s = Z.s or 1
  local ox, oy = Z.ox or 0, Z.oy or 0
  local xs, ys, n = {}, {}, 0
  local i = 1
  while i < narg do
    n = n + 1
    xs[n] = ox + select(i, ...) * s
    local yv = select(i + 1, ...)
    ys[n] = (Z.port and F.oy_at(yv) or oy) + yv * s
    i = i + 2
  end
  b.n = (b.n or 0) + 1
  b[b.n] = F.path(xs, ys, n)
end

function F.bflat(b, poly)
  local m = #poly
  if m < 6 then return end
  local s = Z.s or 1
  local ox, oy = Z.ox or 0, Z.oy or 0
  local xs, ys, n = {}, {}, 0
  local i = 1
  while i < m do
    n = n + 1
    xs[n] = ox + poly[i] * s
    ys[n] = (Z.port and F.oy_at(poly[i + 1]) or oy) + poly[i + 1] * s
    i = i + 2
  end
  b.n = (b.n or 0) + 1
  b[b.n] = F.path(xs, ys, n)
end

function F.brect(b, x0, y0, x1, y1)
  if x1 < x0 then x0, x1 = x1, x0 end
  if y1 < y0 then y0, y1 = y1, y0 end
  F.bpoly(b, x0, y0, x1, y0, x1, y1, x0, y1)
end

function F.brect_avoid(b, x0, y0, x1, y1, hx0, hy0, hx1, hy1)
  if x1 < x0 then x0, x1 = x1, x0 end
  if y1 < y0 then y0, y1 = y1, y0 end
  if x1 <= hx0 or x0 >= hx1 or y1 <= hy0 or y0 >= hy1 then
    F.brect(b, x0, y0, x1, y1)
    return
  end
  if y0 < hy0 then F.brect(b, x0, y0, x1, math.min(y1, hy0)) end
  if y1 > hy1 then F.brect(b, x0, math.max(y0, hy1), x1, y1) end
  local iy0, iy1 = math.max(y0, hy0), math.min(y1, hy1)
  if iy1 > iy0 then
    if x0 < hx0 then F.brect(b, x0, iy0, math.min(x1, hx0), iy1) end
    if x1 > hx1 then F.brect(b, math.max(x0, hx1), iy0, x1, iy1) end
  end
end

function F.bout(b, x0, y0, x1, y1, t)
  t = t or 1
  F.brect(b, x0, y0, x1, y0 + t)
  F.brect(b, x0, y1 - t, x1, y1)
  F.brect(b, x0, y0, x0 + t, y1)
  F.brect(b, x1 - t, y0, x1, y1)
end

function F.bemit(b, color, alpha, blur, dx)
  if not b or not b.n or b.n < 1 then return end
  local extra = ""
  if blur and blur > 0 then extra = string.format("\\blur%.2f", blur * (Z.s or 1)) end
  if Z.dclip then extra = extra .. Z.dclip end
  local ox = (dx or 0) * (Z.s or 1)
  F.emit_drawing(string.format("%.2f", ox), color, alpha or 0, extra, b, b.n)
end

function F.blit(b, color, alpha)
  alpha = alpha or 0
  if (Z.bloom or 0) > 0 and alpha < 16 then
    F.bemit(b, color, 0x98, 7.5, -2)
    F.bemit(b, color, 0x58, 2.4, 0)
    F.bemit(b, color, alpha, 0.7, 0)
  else
    F.bemit(b, color, alpha, 0, 0)
  end
end

function F.clip(x0, y0, x1, y1)
  return string.format("\\clip(%.2f,%.2f,%.2f,%.2f)", F.X(x0), F.Y(y0), F.X(x1), F.Y(y1))
end

-- libass sizes by usWinAscent+usWinDescent, Pillow by the em square.
-- VT323 win/em = 1.28, Chakra Petch = 1.814. Scale \fs so the em matches.
function F.fs_px(font, fs)
  local k = (font == Z.FONT_V) and 1.28 or 1.814
  return math.max(1, fs * k * (Z.s or 1))
end

function F.txt(x, y, text, font, fs, color, an, sp, extra)
  if text == nil or text == "" then return end
  local fsp = ""
  if sp and sp ~= 0 then fsp = string.format("\\fsp%.2f", sp * (Z.s or 1)) end
  -- VT323's win metrics sit the em 0.1*fs below libass's line centre.
  local bias = (font == Z.FONT_V) and (-0.10 * fs) or 0
  local ny = ((Z.ty or 0) + bias) * (Z.s or 1)
  local function emit(blur, aa, dx)
    local btag = ""
    if blur and blur > 0 then btag = string.format("\\blur%.2f", blur * (Z.s or 1)) end
    F.P(string.format(
      "{\\an%d\\pos(%.2f,%.2f)\\bord0\\shad0%s\\fn%s\\fs%.2f\\1c&H%s&\\1a&H%02X&%s%s}%s",
      an, F.X(x) + (dx or 0) * (Z.s or 1), F.Y(y) + ny, btag, font, F.fs_px(font, fs),
      color, aa or 0, fsp, extra or "", F.esc(text)))
  end
  -- The title's lit area was wider than the mockup. Keep a faint wide halo
  -- and a sharp core so the glyph does not grow a fat mid bloom.
  if (Z.bloom or 0) > 0 then
    emit(7.5, 0x98, -2)
    emit(2.4, 0x58, 0)
    emit(0.7, 0, 0)
  else
    emit(0, 0, 0)
  end
end

function F.cham_fill(x0, y0, x1, y1, c, color, alpha)
  local b = F.buf_get(1)
  F.bpoly(b, x0 + c, y0, x1 - c, y0, x1, y0 + c, x1, y1 - c, x1 - c, y1, x0 + c, y1, x0, y1 - c, x0, y0 + c)
  F.bemit(b, color, alpha or 0, 0)
end

function F.cham_stroke(x0, y0, x1, y1, c, color, alpha)
  local b = F.buf_get(10)
  local t = 1
  F.brect(b, x0 + c, y0, x1 - c, y0 + t)
  F.brect(b, x0 + c, y1 - t, x1 - c, y1)
  F.brect(b, x0, y0 + c, x0 + t, y1 - c)
  F.brect(b, x1 - t, y0 + c, x1, y1 - c)
  local i = 0
  while i < c do
    F.brect(b, x0 + c - i - 1, y0 + i, x0 + c - i, y0 + i + 1)
    F.brect(b, x1 - c + i, y0 + i, x1 - c + i + 1, y0 + i + 1)
    F.brect(b, x0 + c - i - 1, y1 - i - 1, x0 + c - i, y1 - i)
    F.brect(b, x1 - c + i, y1 - i - 1, x1 - c + i + 1, y1 - i)
    i = i + 1
  end
  F.bemit(b, color, alpha or 0, 0)
end

function F.rect_stroke(x0, y0, x1, y1, color, t)
  local b = F.buf_get(10)
  F.bout(b, x0, y0, x1, y1, t or 1)
  F.bemit(b, color, 0, 0)
end

function F.bline_thick(b, x0, y0, x1, y1, th)
  local dx, dy = x1 - x0, y1 - y0
  local len = math.sqrt(dx * dx + dy * dy)
  if len < 0.01 then return end
  local ux, uy = dx / len, dy / len
  if Z.lsnap then
    -- Match Pillow's width-w line on the 2x canvas (w = floor(th * 2) whole pixels). An odd w sits
    -- 0.25 px past the coordinate; an even w sits 0.5 px past it when drawn left-to-right or
    -- top-to-bottom and on it when drawn the other way. The far end pixel is included (+0.5 px).
    local s = Z.s or 1
    local w2 = math.max(1, math.floor(th * 2 + 1e-6))
    th = w2 / 2
    local horiz = math.abs(dx) >= math.abs(dy)
    local fwd = horiz and dx > 0 or (not horiz and dy > 0)
    local off = (w2 % 2 == 1) and 0.25 or (fwd and 0.5 or 0)
    off = off / s
    local e = 0.5 / s
    if horiz then
      y0, y1 = y0 + off, y1 + off
      if x1 >= x0 then x1 = x1 + e else x0 = x0 + e end
    else
      x0, x1 = x0 + off, x1 + off
      if y1 >= y0 then y1 = y1 + e else y0 = y0 + e end
    end
    dx, dy = x1 - x0, y1 - y0
    len = math.sqrt(dx * dx + dy * dy)
    ux, uy = dx / len, dy / len
  end
  local nx, ny = -uy * th / 2, ux * th / 2
  F.bpoly(b, x0 + nx, y0 + ny, x1 + nx, y1 + ny, x1 - nx, y1 - ny, x0 - nx, y0 - ny)
end

function F.digits_w(s, h)
  local w = h * 0.5
  local tot = 0
  local i = 1
  while i <= #s do
    local c = s:sub(i, i)
    if c == ":" or c == "." then tot = tot + h * 0.30
    else tot = tot + w + h * 0.15 end
    i = i + 1
  end
  return tot - h * 0.15
end

function F.ghost_of(s)
  local o = {}
  local i = 1
  while i <= #s do
    local c = s:sub(i, i)
    if c == ":" or c == "." or c == "-" then o[i] = c else o[i] = "8" end
    i = i + 1
  end
  return table.concat(o)
end

function F.seg_polys(x, y, w, h, t, k)
  local g = t * 0.2
  local xl, xr = x + t / 2, x + w - t / 2
  local yt, ym, yb = y + t / 2, y + h / 2, y + h - t / 2
  local function hs(a, b, c)
    return { a, c, a + t / 2, c - t / 2, b - t / 2, c - t / 2, b, c, b - t / 2, c + t / 2, a + t / 2, c + t / 2 }
  end
  local function vs(c, a, b)
    return { c, a, c + t / 2, a + t / 2, c + t / 2, b - t / 2, c, b, c - t / 2, b - t / 2, c - t / 2, a + t / 2 }
  end
  local raw = {
    a = hs(xl + g, xr - g, yt), g = hs(xl + g, xr - g, ym), d = hs(xl + g, xr - g, yb),
    f = vs(xl, yt + g, ym - g), b = vs(xr, yt + g, ym - g),
    e = vs(xl, ym + g, yb - g), c = vs(xr, ym + g, yb - g),
  }
  local base = y + h
  local out = {}
  for n, poly in pairs(raw) do
    local leaned = {}
    local i = 1
    while i <= #poly do
      local px, py = poly[i], poly[i + 1]
      leaned[#leaned + 1] = px + (base - py) * k
      leaned[#leaned + 1] = py
      i = i + 2
    end
    out[n] = leaned
  end
  return out
end

function F.digits_hold(x, y, h, s, col, gcol, ghost)
  s = tostring(s or "")
  local w, t, k = h * 0.5, h * 0.13, 0.1
  local gs = ghost or F.ghost_of(s)
  local bg, bl = F.buf_get(2), F.buf_get(3)
  local cx = x
  local i = 1
  while i <= #s do
    local c = s:sub(i, i)
    local gch = gs:sub(i, i)
    if gch == "" then gch = "8" end
    if c == ":" or c == "." then
      local q = t * 0.9
      local xx = cx + h * 0.06
      local ys
      if c == ":" then ys = { y + h * 0.28, y + h * 0.66 } else ys = { y + h - q } end
      local j = 1
      while j <= #ys do
        local yy = ys[j]
        local function lean(px, py) return px + (y + h - py) * k, py end
        local x1, y1 = lean(xx, yy)
        local x2, y2 = lean(xx + q, yy)
        local x3, y3 = lean(xx + q, yy + q)
        local x4, y4 = lean(xx, yy + q)
        F.bpoly(bl, x1, y1, x2, y2, x3, y3, x4, y4)
        j = j + 1
      end
      cx = cx + h * 0.30
    else
      local polys = F.seg_polys(cx, y, w, h, t, k)
      local lit = Z.SEG[c] or ""
      local gst = Z.SEG[gch] or ""
      for n, poly in pairs(polys) do
        if gst:find(n, 1, true) then F.bflat(bg, poly) end
        if lit:find(n, 1, true) then F.bflat(bl, poly) end
      end
      cx = cx + w + h * 0.15
    end
    i = i + 1
  end
  F.bemit(bg, gcol, 0, 0)
  -- Same halo as other lit shapes. The sharp layer stays at blur 0.25:
  -- 0.7 pulled thin segments under the mockup core, and 0 blew past it.
  if (Z.bloom or 0) > 0 then
    F.bemit(bl, col, 0x98, 7.5, -2)
    F.bemit(bl, col, 0x58, 2.4, 0)
    F.bemit(bl, col, 0, 0.25, 0)
  else
    F.bemit(bl, col, 0, 0)
  end
end

function F.plate_box(x0, y0, x1, y1)
  F.cham_fill(x0, y0, x1, y1, 4, Z.GLASS, F.opa(245))
  local b = F.buf_get(1)
  F.brect(b, x0 + 3, y0 + 3, x1 - 3, y1 - 3)
  F.bemit(b, Z.PINNER, 0, 0)
  F.cham_stroke(x0, y0, x1, y1, 4, Z.PEDGE, 0)
end

-- Option A geometry, gauges, and the @zxband graph. Coordinates are the
-- generator's (reference/optionA/render/option_a.py and zxlib.py), not a
-- tracing of the PNG. HOLD and GO stay on the 1.1.1 digit path.

function F.atxt(x, y, text, font, fs, color, an, sp, lit)
  if text == nil or text == "" then return end
  local fsp = ""
  if sp and sp ~= 0 then fsp = string.format("\\fsp%.2f", sp * (Z.s or 1)) end
  local bias = (font == Z.FONT_V) and (-0.10 * fs) or 0
  local ny = bias * (Z.s or 1)
  local function emit(blur, aa)
    local btag = ""
    if blur and blur > 0 then btag = string.format("\\blur%.2f", blur * (Z.s or 1)) end
    F.P(string.format(
      "{\\an%d\\pos(%.2f,%.2f)\\bord0\\shad0%s\\fn%s\\fs%.2f\\1c&H%s&\\1a&H%02X&%s}%s",
      an, F.X(x), F.Y(y) + ny, btag, font, F.fs_px(font, fs),
      color, aa or 0, fsp, F.esc(text)))
  end
  if lit and (Z.blur or 0) > 0 then emit(Z.blur, Z.balpha or 0x4C) end
  emit(0, 0)
end

function F.ly_reset()
  Z.ly = {}
end

function F.ly_buf(key)
  local b = Z.ly[key]
  if not b then b = { n = 0 }; Z.ly[key] = b end
  return b
end

-- 1.2.1: the Option A art is drawn with Pillow rectangles on a 2x canvas, and Pillow truncates both
-- edges to its pixel grid. Snap meter rects the same way (floor to 0.5 screen px) so segment edges
-- and gaps land where the approved picture has them instead of drifting by a fraction per segment.
function F.qh(v)
  return math.floor(v * 2 + 1e-6) / 2
end
function F.ly_rect(key, x0, y0, x1, y1)
  if Z.snap then
    local s = Z.s or 1
    local ox, oy = Z.ox or 0, Z.oy or 0
    if x1 < x0 then x0, x1 = x1, x0 end
    if y1 < y0 then y0, y1 = y1, y0 end
    if Z.port then oy = F.oy_at(y0) end
    x0 = (F.qh(ox + x0 * s) - ox) / s
    x1 = (F.qh(ox + x1 * s) - ox) / s
    y0 = (F.qh(oy + y0 * s) - oy) / s
    y1 = (F.qh(oy + y1 * s) - oy) / s
    if x1 <= x0 or y1 <= y0 then return end
  end
  F.brect(F.ly_buf(key), x0, y0, x1, y1)
end

function F.ly_emit(key, color, alpha, lit)
  local b = Z.ly and Z.ly[key]
  if not b or not b.n or b.n < 1 then return end
  if Z.ly_dim and (alpha or 0) < Z.ly_dim then alpha = Z.ly_dim; lit = false end
  if lit and (Z.blur or 0) > 0 then
    F.bemit(b, color, Z.balpha or 0x4C, Z.blur, 0)
    F.bemit(b, color, alpha or 0, 0, 0)
  else
    F.bemit(b, color, alpha or 0, 0, 0)
  end
  b.n = 0
end

function F.ly_flush(glow)
  if glow == nil then glow = true end
  F.ly_emit("gh", Z.GH, 0, false)
  F.ly_emit("grid", Z.GRID, 0, false)
  F.ly_emit("tick", Z.TICK, 0, false)
  F.ly_emit("vf", Z.VF, 0, glow)
  F.ly_emit("am", Z.AM, 0, glow)
  F.ly_emit("rd", Z.RD, 0, glow)
  F.ly_emit("pk", Z.PEAK, 0, glow)
  F.ly_emit("lab", Z.LAB, 0, false)
end

function F.zone_name(f, zones)
  local i = 1
  while i <= #zones do
    if f <= zones[i][1] then return zones[i][2] end
    i = i + 1
  end
  return zones[#zones][2]
end

function F.pyround(x)
  local f = math.floor(x)
  local d = x - f
  if d > 0.5 then return f + 1 end
  if d < 0.5 then return f end
  if f % 2 == 0 then return f end
  return f + 1
end

function F.cham_pts(x0, y0, x1, y1, c)
  return {
    x0 + c, y0, x1 - c, y0, x1, y0 + c, x1, y1 - c,
    x1 - c, y1, x0 + c, y1, x0, y1 - c, x0, y0 + c,
  }
end

function F.stroke_closed(b, pts, th)
  local n = #pts
  local i = 1
  while i <= n do
    local j = i + 2
    if j > n then j = 1 end
    F.bline_thick(b, pts[i], pts[i + 1], pts[j], pts[j + 1], th or 1)
    i = i + 2
  end
end

-- 1.3.1: smoky-gray faceplate with a fine square grid. Drawn once into the cached chrome overlay.
function F.face(x0, y0, x1, y1, c, cell, glare)
  local fa = (Z.bgv == "B") and 170 or 255
  local b = F.buf_get(30)
  local p = F.cham_pts(x0, y0, x1, y1, c)
  F.bpoly(b, p[1], p[2], p[3], p[4], p[5], p[6], p[7], p[8], p[9], p[10], p[11], p[12], p[13], p[14], p[15], p[16])
  F.bemit(b, Z.FGRAY, F.opa(fa), 0)
  local g = { n = 0 }
  local gx = x0 + c
  while gx < x1 - c do
    F.brect(g, gx, y0 + 2, gx + 0.55, y1 - 2)
    gx = gx + cell
  end
  local gy = y0 + cell
  while gy < y1 - 2 do
    F.brect(g, x0 + 2, gy, x1 - 2, gy + 0.55)
    gy = gy + cell
  end
  F.bemit(g, Z.FGRID, F.opa(Z.bgv == "B" and 36 or 40), 0)
  if glare then
    local t = { n = 0 }
    F.brect(t, x0 + c, y0 + 1, x1 - c, y0 + 2.4)
    F.bemit(t, "D0CCC8", F.opa(22), 0)
    t = { n = 0 }
    F.brect(t, x0 + c, y0 + 2.4, x1 - c, y0 + 6)
    F.bemit(t, "D0CCC8", F.opa(8), 0)
  end
end

function F.a_plate(x0, y0, x1, y1, c, fill, fa, edge, ew)
  if Z.bg_on and (edge == Z.EDG or edge == Z.FASE or edge == Z.HERO) then
    edge = Z.WEDGE
    ew = (ew or 1.1) * 0.8
  end
  if fill and fa and fa > 0 then
    local b = F.buf_get(30)
    local p = F.cham_pts(x0, y0, x1, y1, c)
    F.bpoly(b, p[1], p[2], p[3], p[4], p[5], p[6], p[7], p[8], p[9], p[10], p[11], p[12], p[13], p[14], p[15], p[16])
    F.bemit(b, fill, F.opa(fa), 0)
  end
  if edge then
    local b = F.buf_get(31)
    F.stroke_closed(b, F.cham_pts(x0, y0, x1, y1, c), ew or 1.1)
    F.bemit(b, edge, 0, 0)
  end
end

function F.a_metrics()
  local fs = Z.fs and true or false
  local W, H, bx, by
  if fs then
    W, H = 1920, 1080
    bx = (1920 - 1480) / 2
    by = 1080 - 26 - 242
  else
    W, H = 1600, 900
    bx = (1600 - 1480) / 2
    by = 900 - 18 - 242
  end
  local hx0, hy0 = bx + 380, by + 8
  local hx1, hy1 = bx + 1076, by + 234
  local sx0, sw = hx0 + 18, 660
  local ky = hy0 + 176
  local cx = (hx0 + hx1) / 2
  local spec = {
    { id = "prev", w = 86, h = 38, kind = "prev" },
    { id = "back", w = 92, h = 38, kind = "rew", num = 10 },
    { id = "play", w = 150, h = 44, kind = "play" },
    { id = "fwd", w = 92, h = 38, kind = "ff", num = 10 },
    { id = "next", w = 86, h = 38, kind = "next" },
  }
  local tot = 86 + 92 + 150 + 92 + 86 + 40
  local kx = cx - tot / 2
  local keys = {}
  local i = 1
  while i <= 5 do
    local s = spec[i]
    local main = s.w == 150
    keys[i] = {
      id = s.id, kind = s.kind, num = s.num,
      x = kx, y = main and (ky - 3) or (ky + 3), w = s.w, h = s.h,
    }
    if Z.v13 then
      keys[i].h = main and 56 or 48
      keys[i].y = main and (ky - 11) or (ky - 6)
    end
    kx = kx + s.w + 10
    i = i + 1
  end
  return {
    fs = fs, W = W, H = H, bx = bx, by = by,
    hx0 = hx0, hy0 = hy0, hx1 = hx1, hy1 = hy1,
    sx0 = sx0, sw = sw, keys = keys, py = hy0 + 166,
    cx0 = bx + 1226, cy0 = by + 14,
  }
end

function F.a_dig_w(s, h)
  s = tostring(s or "")
  local w = h * 0.52
  local tot, i = 0, 1
  while i <= #s do
    local c = s:sub(i, i)
    if c == ":" or c == "." then tot = tot + h * 0.30
    else tot = tot + w + h * 0.16 end
    i = i + 1
  end
  if tot == 0 then return 0 end
  return tot - h * 0.16
end

function F.a_digits(x, y, h, s, col, gcol, k)
  s = tostring(s or "")
  if s == "" then return end
  k = k or 0.08
  local w, t = h * 0.52, h * 0.15
  local bg, bl = { n = 0 }, { n = 0 }
  local cx, i = x, 1
  while i <= #s do
    local c = s:sub(i, i)
    if c == ":" or c == "." then
      local q = t * 0.95
      local xx = cx + h * 0.06
      local ys = (c == ":") and { y + h * 0.28, y + h * 0.66 } or { y + h - q }
      local j = 1
      while j <= #ys do
        local yy = ys[j]
        local function lean(px, py) return px + (y + h - py) * k, py end
        local x1, y1 = lean(xx, yy)
        local x2, y2 = lean(xx + q, yy)
        local x3, y3 = lean(xx + q, yy + q)
        local x4, y4 = lean(xx, yy + q)
        F.bpoly(bl, x1, y1, x2, y2, x3, y3, x4, y4)
        j = j + 1
      end
      cx = cx + h * 0.30
    else
      local polys = F.seg_polys(cx, y, w, h, t, k)
      local on = Z.SEG[c] or ""
      for _, poly in pairs(polys) do
        if gcol and c ~= "-" then F.bflat(bg, poly) end
      end
      for n, poly in pairs(polys) do
        if on:find(n, 1, true) then F.bflat(bl, poly) end
      end
      cx = cx + w + h * 0.16
    end
    i = i + 1
  end
  if gcol then F.bemit(bg, gcol, 0, 0) end
  if bl.n and bl.n > 0 then
    if (Z.blur or 0) > 0 then F.bemit(bl, col, Z.balpha or 0x4C, Z.blur, 0) end
    F.bemit(bl, col, 0, 0, 0)
  end
end

function F.meter_glow()
  return not Z.noblur
end

function F.h_name(i, n, zones, red_at)
  local f = (i + 0.5) / n
  local name = F.zone_name(f, zones)
  if red_at and f > red_at then name = "rd" end
  return name
end

function F.hgauge(x, y, w, h, n, frac, zones, gap, red_at, ghosts)
  local sw = (w - gap * (n - 1)) / n
  local pitch = sw + gap
  if Z.segs or ghosts then
    local i = 0
    while i < n do
      local xx = x + i * pitch
      local f = (i + 0.5) / n
      if f <= frac then
        F.ly_rect(F.h_name(i, n, zones, red_at), xx, y, xx + sw, y + h)
      elseif ghosts then
        F.ly_rect("gh", xx, y, xx + sw, y + h)
      end
      i = i + 1
    end
    return
  end
  -- One rect per colour run. A static gap mask punches the segment gaps.
  local i = 0
  while i < n do
    if (i + 0.5) / n > frac then break end
    local name = F.h_name(i, n, zones, red_at)
    local j = i + 1
    while j < n and (j + 0.5) / n <= frac and F.h_name(j, n, zones, red_at) == name do
      j = j + 1
    end
    F.ly_rect(name, x + i * pitch, y, x + (j - 1) * pitch + sw, y + h)
    i = j
  end
end

function F.vol_pct(frac)
  if not frac or frac <= 0 then return 0 end
  if frac >= 1 then return 100 end
  return math.floor(frac * 100 + 0.5)
end

-- VOL only: fill is frac * n with a partial top segment, so each 1% is visible.
-- n and the 2 px gaps stay the same as the chrome ghosts (22 windowed, 48 fullscreen).
function F.vgauge_fine(x, y, w, h, n, frac, zones, gap)
  if n < 1 then return end
  if frac < 0 then frac = 0 elseif frac > 1 then frac = 1 end
  local sh = (h - gap * (n - 1)) / n
  local pitch = sh + gap
  local lit = frac * n
  local full = math.floor(lit + 1e-12)
  if full > n then full = n end
  local part = lit - full
  if full == n then part = 0 end
  -- One rect per segment so the 2 px gaps stay visible (same as F.vgauge when Z.segs).
  local i = 0
  while i < full do
    local yy = y + h - (i + 1) * sh - i * gap
    F.ly_rect(F.zone_name((i + 0.5) / n, zones), x, yy, x + w, yy + sh)
    i = i + 1
  end
  if part > 1e-9 and full < n then
    local y_bot = y + h - full * pitch
    local y_top = y_bot - sh * part
    F.ly_rect(F.zone_name((full + 0.5) / n, zones), x, y_top, x + w, y_bot)
  end
end

function F.vgauge(x, y, w, h, n, frac, zones, gap, ghosts)
  local sh = (h - gap * (n - 1)) / n
  local pitch = sh + gap
  if Z.segs or ghosts then
    local i = 0
    while i < n do
      local yy = y + h - (i + 1) * sh - i * gap
      local f = (i + 0.5) / n
      if f <= frac then F.ly_rect(F.zone_name(f, zones), x, yy, x + w, yy + sh)
      elseif ghosts then F.ly_rect("gh", x, yy, x + w, yy + sh) end
      i = i + 1
    end
    return
  end
  local i = 0
  while i < n do
    if (i + 0.5) / n > frac then break end
    local name = F.zone_name((i + 0.5) / n, zones)
    local j = i + 1
    while j < n and (j + 0.5) / n <= frac and F.zone_name((j + 0.5) / n, zones) == name do
      j = j + 1
    end
    local y_bot = y + h - i * pitch
    local y_top = y + h - (j - 1) * pitch - sh
    F.ly_rect(name, x, y_top, x + w, y_bot)
    i = j
  end
end

function F.sweep_draw(x, y, w, h, n, level, zones, tall_every, peak, ghosts)
  local pitch = w / n
  local bw = pitch * 0.62
  local i = 0
  while i < n do
    local f = (n == 1) and 0 or (i / (n - 1))
    local hh = h * (0.20 + 0.80 * f)
    if i % tall_every == 0 then hh = math.min(h, hh + h * 0.14) end
    local xx = x + i * pitch + (pitch - bw) / 2
    if level >= 0 and f <= level then F.ly_rect(F.zone_name(f, zones), xx, y + h - hh, xx + bw, y + h)
    elseif ghosts or level < 0 then F.ly_rect("gh", xx, y + h - hh, xx + bw, y + h) end
    i = i + 1
  end
  if peak == nil then return end
  local pk_i = F.pyround(peak * (n - 1))
  if pk_i < 0 then pk_i = 0 elseif pk_i > n - 1 then pk_i = n - 1 end
  local f = pk_i / (n - 1)
  local hh = h * (0.20 + 0.80 * f)
  if pk_i % tall_every == 0 then hh = hh + h * 0.16 end
  hh = math.min(h, hh)
  local xx = x + pk_i * pitch + (pitch - bw) / 2
  F.ly_rect("pk", xx, y + h - hh - 4, xx + bw, y + h - hh - 1.5)
end

function F.spectrum_draw(x, y, w, h, bands, pk, ghosts)
  local n = #bands
  if n < 1 then return end
  local pitch = w / n
  local bwid = pitch - 2.2
  local nseg = math.max(2, math.floor(h / (3.6 + 1.6)))
  local step = 3.6 + 1.6
  local zones = { { 0.62, "vf" }, { 0.82, "am" }, { 1, "rd" } }
  local i = 1
  while i <= n do
    local xx = x + (i - 1) * pitch + 1.1
    local lit_n = F.pyround((bands[i] or 0) * nseg)
    local pk_n = pk and math.min(nseg - 1, F.pyround((pk[i] or 0) * nseg)) or nil
    if Z.segs or ghosts then
      local s = 0
      while s < nseg do
        local f = (s + 0.5) / nseg
        local yy = y + h - (s + 1) * step + 1.6
        if s < lit_n then F.ly_rect(F.zone_name(f, zones), xx, yy, xx + bwid, yy + 3.6)
        elseif ghosts then F.ly_rect("gh", xx, yy, xx + bwid, yy + 3.6) end
        if pk_n and s == pk_n and pk_n >= lit_n then
          F.ly_rect("pk", xx, yy, xx + bwid, yy + 3.6)
        end
        s = s + 1
      end
    else
      local s = 0
      while s < lit_n do
        local name = F.zone_name((s + 0.5) / nseg, zones)
        local s2 = s + 1
        while s2 < lit_n and F.zone_name((s2 + 0.5) / nseg, zones) == name do
          s2 = s2 + 1
        end
        local y_top = y + h - s2 * step + 1.6
        local y_bot = y + h - s * step
        F.ly_rect(name, xx, y_top, xx + bwid, y_bot)
        s = s2
      end
      if pk_n and pk_n >= lit_n then
        local yy = y + h - (pk_n + 1) * step + 1.6
        F.ly_rect("pk", xx, yy, xx + bwid, yy + 3.6)
      end
    end
    i = i + 1
  end
end

function F.ghost_bars(which, x, y, w, h, n, gap, vertical)
  local i = 0
  if vertical then
    local sh = (h - gap * (n - 1)) / n
    while i < n do
      local yy = y + h - (i + 1) * sh - i * gap
      F.ly_rect("gh", x, yy, x + w, yy + sh)
      i = i + 1
    end
  else
    local sw = (w - gap * (n - 1)) / n
    while i < n do
      local xx = x + i * (sw + gap)
      F.ly_rect("gh", xx, y, xx + sw, y + h)
      i = i + 1
    end
  end
end

function F.glyph(kind, cx, cy, s, key, lit)
  local function P(x1, y1, x2, y2, x3, y3, x4, y4)
    if x4 then F.bpoly(F.ly_buf(key), x1, y1, x2, y2, x3, y3, x4, y4)
    else F.bpoly(F.ly_buf(key), x1, y1, x2, y2, x3, y3) end
  end
  if kind == "play" then
    P(cx - s * 0.42, cy - s * 0.5, cx + s * 0.5, cy, cx - s * 0.42, cy + s * 0.5)
  elseif kind == "pause" then
    P(cx - s * 0.42, cy - s * 0.5, cx - s * 0.12, cy - s * 0.5, cx - s * 0.12, cy + s * 0.5, cx - s * 0.42, cy + s * 0.5)
    P(cx + s * 0.12, cy - s * 0.5, cx + s * 0.42, cy - s * 0.5, cx + s * 0.42, cy + s * 0.5, cx + s * 0.12, cy + s * 0.5)
  elseif kind == "next" then
    P(cx - s * 0.5, cy - s * 0.5, cx + s * 0.22, cy, cx - s * 0.5, cy + s * 0.5)
    P(cx + s * 0.30, cy - s * 0.5, cx + s * 0.50, cy - s * 0.5, cx + s * 0.50, cy + s * 0.5, cx + s * 0.30, cy + s * 0.5)
  elseif kind == "prev" then
    P(cx + s * 0.5, cy - s * 0.5, cx - s * 0.22, cy, cx + s * 0.5, cy + s * 0.5)
    P(cx - s * 0.50, cy - s * 0.5, cx - s * 0.30, cy - s * 0.5, cx - s * 0.30, cy + s * 0.5, cx - s * 0.50, cy + s * 0.5)
  elseif kind == "ff" then
    P(cx - s * 0.55, cy - s * 0.45, cx - s * 0.05, cy, cx - s * 0.55, cy + s * 0.45)
    P(cx - s * 0.02, cy - s * 0.45, cx + s * 0.48, cy, cx - s * 0.02, cy + s * 0.45)
  elseif kind == "rew" then
    P(cx + s * 0.55, cy - s * 0.45, cx + s * 0.05, cy, cx + s * 0.55, cy + s * 0.45)
    P(cx + s * 0.02, cy - s * 0.45, cx - s * 0.48, cy, cx + s * 0.02, cy + s * 0.45)
  end
  if lit then Z.ly_lit = Z.ly_lit or {}; Z.ly_lit[key] = true end
end

function F.hot(id)
  if Z.flash_hold == "all" and (id == "play" or id == "mute" or id == "fs") then return true end
  if Z.flash_hold == id then return true end
  if Z.flash_hold == "caps" and (id == "pin" or id == "cc") then return true end
  if Z.flash_hold == "keys" and (id == "prev" or id == "back" or id == "fwd" or id == "next" or id == "play") then return true end
  local t = Z.flashes and Z.flashes[id]
  return t ~= nil and mp.get_time() < t
end

function F.a_key(k, pressed, kind)
  local x, y, w, h = k.x, k.y, k.w, k.h
  local c = 6
  if pressed then
    local b = F.buf_get(32)
    F.stroke_closed(b, F.cham_pts(x - 8, y - 8, x + w + 8, y + h + 8, c + 8), 1.5)
    F.bemit(b, Z.RING, F.opa(70), 0)
    b = F.buf_get(33)
    F.stroke_closed(b, F.cham_pts(x - 4, y - 4, x + w + 4, y + h + 4, c + 4), 1.5)
    F.bemit(b, Z.RING, F.opa(140), 0)
  end
  local body = F.ly_buf(pressed and "keyon" or "keyoff")
  local p = F.cham_pts(x, y, x + w, y + h, c)
  F.bpoly(body, p[1], p[2], p[3], p[4], p[5], p[6], p[7], p[8], p[9], p[10], p[11], p[12], p[13], p[14], p[15], p[16])
  if not pressed then
    F.ly_rect("keyhi", x + c + 1, y + 1, x + w - c - 1, y + 2)
    F.ly_rect("keylo", x + c + 1, y + h - 2, x + w - c - 1, y + h - 0.5)
  end
  local edge = F.ly_buf(pressed and "keyring" or "keyedge")
  F.stroke_closed(edge, p, pressed and 1.4 or 1.1)
  local ink = pressed and "keyink" or "vf"
  local off = pressed and 1.2 or 0
  local gs = math.min(h * 0.46, w * 0.34)
  local num
  if k.num then
    F.glyph(kind, x + w * 0.30, y + h / 2 + off, gs * 0.9, ink, not pressed)
    num = tostring(k.num)
  else
    local gx = x + w / 2 + ((kind == "play") and (gs * 0.05) or 0)
    F.glyph(kind, gx, y + h / 2 + off, gs, ink, not pressed)
  end
  F.ly_emit(pressed and "keyon" or "keyoff", pressed and Z.VF or Z.FACE, 0, pressed)
  F.ly_emit("keyhi", Z.FHI, 0, false)
  F.ly_emit("keylo", "000000", 55, false)
  F.ly_emit(pressed and "keyring" or "keyedge", pressed and Z.RING or Z.EDG, 0, pressed)
  F.ly_emit("keyink", Z.INKON, 0, false)
  F.ly_emit("vf", Z.VF, 0, true)
  if num then
    F.atxt(x + w * 0.62, y + h / 2 + off, num, Z.FONT_B, h * 0.42, pressed and Z.INKON or Z.VF, 4, 0, not pressed)
  end
end

function F.keys_flush()
end

function F.a_cap(x, y, w, h, legend, state)
  local c = 4
  local col = (state == "on" or state == "press") and Z.VF or (state == "alert" and Z.RD or (state == "warn" and Z.AM or nil))
  local p = F.cham_pts(x, y, x + w, y + h, c)
  local function poly(buf, pts)
    F.bpoly(buf, pts[1], pts[2], pts[3], pts[4], pts[5], pts[6], pts[7], pts[8], pts[9], pts[10], pts[11], pts[12], pts[13], pts[14], pts[15], pts[16])
  end
  if state == "press" and col then
    local b = F.buf_get(34)
    F.stroke_closed(b, F.cham_pts(x - 5, y - 5, x + w + 5, y + h + 5, c + 5), 1.3)
    F.bemit(b, col, F.opa(80), 0)
    b = F.buf_get(35)
    F.stroke_closed(b, F.cham_pts(x - 2.5, y - 2.5, x + w + 2.5, y + h + 2.5, c + 2.5), 1.3)
    F.bemit(b, col, F.opa(150), 0)
    poly(F.ly_buf("capon"), p)
    F.stroke_closed(F.ly_buf("capring"), p, 1.2)
    F.ly_emit("capon", col, 0, true)
    F.ly_emit("capring", Z.PEAK, 0, true)
    F.atxt(x + w / 2, y + h / 2 + 0.5, legend, Z.FONT_B, math.max(8, math.min(11.5, h * 0.30)), Z.INKON, 5, 0.8, false)
    return
  end
  poly(F.ly_buf("capbody"), p)
  local tint = nil
  if col == Z.VF then tint = "252F18"
  elseif col == Z.AM then tint = "10232D"
  elseif col == Z.RD then tint = "0E122C" end
  if tint then
    local inn = F.cham_pts(x + 2, y + 2, x + w - 2, y + h - 2, math.max(1, c - 1))
    poly(F.ly_buf("captint"), inn)
  end
  F.stroke_closed(F.ly_buf(col and "capedgeon" or "capedge"), p, col and 1.2 or 1.0)
  local lw = w - 2 * c - 4
  F.ly_rect(col and "caplamp" or "caplampoff", x + c + 2, y + 4, x + c + 2 + lw, y + 6.5)
  F.ly_emit("capbody", Z.CAP, 0, false)
  if tint then F.ly_emit("captint", tint, 0, false) end
  F.ly_emit("capedge", Z.CAPE, 0, false)
  if col then F.ly_emit("capedgeon", col, 0, true) end
  F.ly_emit("caplamp", col or Z.VF, 0, true)
  F.ly_emit("caplampoff", Z.LAMPO, 0, false)
  F.atxt(x + w / 2, y + h * 0.58, legend, Z.FONT_B, math.max(8, math.min(11.5, h * 0.30)), col or Z.DIMC, 5, 0.8, col ~= nil)
end

function F.caps_flush()
end

function F.cap_list()
  return {
    { "live", "LIVE" }, { "mute", "MUTE" }, { "loop", "RPT" }, { "auto", "AUTO" },
    { "hud", "HUD" }, { "pin", "PIN" }, { "nite", "NIGHT" }, { "cc", "CC" },
    { "smaller", "SIZE-" }, { "larger", "SIZE+" }, { "fs", "FS" }, { "helpcap", "HELP" },
  }
end

function F.night_level()
  local ud = mp.get_property_native("user-data/omaraptor-hud")
  if type(ud) == "table" then return tonumber(ud.night) or 0 end
  return 0
end

function F.cc_on()
  local sid = mp.get_property_number("sid") or 0
  if sid <= 0 then return false end
  if mp.get_property_bool("sub-visibility") == false then return false end
  return true
end

function F.loop_on()
  local v = mp.get_property("loop-file")
  if v == "inf" or v == "yes" then return true end
  return v == true
end

function F.cap_state(id)
  if F.hot(id) or (id == "helpcap" and F.hot("help")) then return "press" end
  if Z.demo then
    if id == "live" or id == "auto" or id == "hud" then return "on" end
    return "off"
  end
  if id == "live" then
    local dur = mp.get_property_number("duration")
    if Z.force_live or F.is_live(dur, mp.get_property_bool("demuxer-via-network")) then return "on" end
    return "off"
  elseif id == "mute" then
    return mp.get_property_bool("mute") and "on" or "off"
  elseif id == "loop" then
    return F.loop_on() and "on" or "off"
  elseif id == "auto" then
    return Z.auto and "on" or "off"
  elseif id == "hud" then
    return (Z.mode == "RACE") and "on" or "off"
  elseif id == "pin" then
    return Z.pinned and "on" or "off"
  elseif id == "nite" then
    return (F.night_level() > 0) and "on" or "off"
  elseif id == "cc" then
    return F.cc_on() and "on" or "off"
  elseif id == "fs" then
    return Z.fs and "on" or "off"
  end
  return "off"
end

function F.duck_copy(src, mul)
  local o = {}
  local i = 1
  while i <= #src do o[i] = (src[i] or 0) * mul; i = i + 1 end
  return o
end

function F.view()
  local pr = F.hot("play")
  local flash_mute = F.hot("mute")
  local prop_mute = (not Z.demo) and mp.get_property_bool("mute")
  local mu = flash_mute or prop_mute
  local level, l, r = Z.level or 0, Z.lv_l or 0, Z.lv_r or 0
  local bands, peaks, lpeak = Z.bands, Z.peaks, Z.lpeak
  if Z.frozen then
    level, l, r = Z.fz_level or 0, Z.fz_l or 0, Z.fz_r or 0
    bands, peaks, lpeak = Z.fz_bands, Z.fz_peaks, Z.fz_lpeak
  elseif Z.demo then
    F.demo_ensure()
    level, bands, peaks, lpeak = Z.demo_level, Z.demo_bands, Z.demo_peaks, Z.demo_lpeak
    l = math.min(1, level * 0.96)
    r = math.min(1, level * 1.04)
  end
  if not bands then bands = Z.zero28 end
  if not peaks then peaks = Z.zero28 end
  if pr then
    bands = F.duck_copy(bands, 0.1)
    peaks = F.duck_copy(peaks, 0.25)
    level, lpeak = 0.04, nil
    l, r = math.min(1, level * 0.96), math.min(1, level * 1.04)
  end
  local vol_f, vol_s, vol_col, vol_gh
  if Z.demo and not mu then
    vol_f, vol_s, vol_col, vol_gh = 0.8, "080", Z.VF, Z.GH
  elseif mu then
    vol_f, vol_s, vol_col, vol_gh = 0, "OFF", Z.AM, Z.MGH
  else
    local v = mp.get_property_number("volume") or 0
    vol_f = v / 100
    if vol_f < 0 then vol_f = 0 elseif vol_f > 1 then vol_f = 1 end
    vol_s, vol_col, vol_gh = F.vol3(v), Z.VF, Z.GH
  end
  -- The fullscreen left tower is the XPS system volume (what the volume keys change).
  -- Source is the HUD's own sysvol path (user-data/omaraptor-sysvol, rolled one step at a time
  -- like the F-22 tape); our own wpctl poll is the fallback when the HUD has not published.
  local sys_f, sys_s, sys_col, sys_gh = vol_f, vol_s, vol_col, vol_gh
  if Z.sysvol_tower then
    if Z.demo then
      sys_f, sys_s, sys_col, sys_gh = 0.8, "080", Z.VF, Z.GH
    else
      local sv, smu = F.sysvol_now()
      if smu then
        sys_f, sys_s, sys_col, sys_gh = 0, "OFF", Z.AM, Z.MGH
      else
        sys_f = sv / 100
        if sys_f < 0 then sys_f = 0 elseif sys_f > 1 then sys_f = 1 end
        sys_s, sys_col, sys_gh = F.vol3(sv), Z.VF, Z.GH
      end
    end
  end
  local spd_f, spd_s
  if Z.demo then
    spd_f, spd_s = 0.5, "1.00"
  else
    local sp = mp.get_property_number("speed") or 1
    spd_s = string.format("%.2f", sp)
    spd_f = math.log(math.max(0.5, sp) / 0.5) / math.log(2) / 2
    if spd_f < 0 then spd_f = 0 elseif spd_f > 1 then spd_f = 1 end
  end
  local buf_f, buf_s
  if Z.demo then
    buf_f, buf_s = 0.98, "98"
  else
    local cache = mp.get_property_number("demuxer-cache-duration") or 0
    buf_f = cache / 30
    if buf_f < 0 then buf_f = 0 elseif buf_f > 1 then buf_f = 1 end
    buf_s = string.format("%02d", math.floor(buf_f * 100 + 0.5))
  end
  local dur = mp.get_property_number("duration") or 0
  local pos = mp.get_property_number("time-pos") or 0
  local live = (not Z.demo) and (Z.force_live or F.is_live(dur > 0 and dur or nil, mp.get_property_bool("demuxer-via-network")))
  local prog, elp, rem, ofline
  if Z.demo then
    prog, elp, rem, ofline = 0.61, "12:47", "-08:13", "OF 21:00   CH 01"
  else
    prog = (dur > 0) and (pos / dur) or 0
    if prog < 0 then prog = 0 elseif prog > 1 then prog = 1 end
    if live then
      elp, rem, ofline = "", "", "LIVE"
    else
      elp = F.mmss(pos)
      if dur > 0 then
        rem = "-" .. F.mmss(math.max(0, dur - pos))
        ofline = "OF " .. F.mmss(dur)
      else
        rem, ofline = "", ""
      end
    end
  end
  local playing = Z.demo or not Z.paused
  local title
  if Z.demo then
    title = os.getenv("OMARAPTOR_ZX_TITLE") or "DEMO CLIP 01  //  SYNTH LOOP  //  "
  else
    title = mp.get_property("media-title") or ""
    if title == "" then title = mp.get_property("filename") or "" end
    if not Z.demo and #title > 52 then
      local shift = math.floor(mp.get_time() * 3) % (#title + 4)
      local pad = title .. "    " .. title
      title = pad:sub(shift + 1, shift + 52)
    end
  end
  return {
    pr = pr, mu = mu, level = level, l = l, r = r,
    bands = bands, peaks = peaks, lpeak = lpeak,
    vol_f = vol_f, vol_s = vol_s, vol_col = vol_col, vol_gh = vol_gh,
    sys_f = sys_f, sys_s = sys_s, sys_col = sys_col, sys_gh = sys_gh,
    spd_f = spd_f, spd_s = spd_s, buf_f = buf_f, buf_s = buf_s,
    prog = prog, elp = elp, rem = rem, ofline = ofline, live = live,
    playing = playing, title = title,
    elp_col = pr and Z.AM or Z.VF,
    rem_col = pr and Z.AMD or Z.AM,
    rem_gh = Z.RGH,
  }
end

-- 1.3.1: fuel-gauge frame. Rail on the left, ten-ish stacked bars, bracket scale with level marks,
-- amber warning lamp, pictogram and legend above a thin separator.
function F.gbox(x, y, w, h)
  if Z.v131 then return x + 12, y + 32, w - 38, h - 84 end
  return x + 9, y + 28, w - 30, h - 80
end

local function arc(b, cx, cy, r, a0, a1, th, n)
  local px, py
  for i = 0, n do
    local a = a0 + (a1 - a0) * i / n
    local x, y = cx + r * math.cos(a), cy + r * math.sin(a)
    if px then F.bline_thick(b, px, py, x, y, th) end
    px, py = x, y
  end
end

function F.pic_draw(kind, b, cx, cy, s)
  if kind == "spk" then
    F.brect(b, cx - s * 0.46, cy - s * 0.14, cx - s * 0.24, cy + s * 0.14)
    F.bpoly(b, cx - s * 0.24, cy - s * 0.14, cx + s * 0.04, cy - s * 0.40, cx + s * 0.04, cy + s * 0.40, cx - s * 0.24, cy + s * 0.14)
    arc(b, cx + s * 0.04, cy, s * 0.26, -0.9, 0.9, s * 0.07, 6)
    arc(b, cx + s * 0.04, cy, s * 0.44, -0.9, 0.9, s * 0.07, 8)
  elseif kind == "hour" then
    F.brect(b, cx - s * 0.36, cy - s * 0.46, cx + s * 0.36, cy - s * 0.38)
    F.brect(b, cx - s * 0.36, cy + s * 0.38, cx + s * 0.36, cy + s * 0.46)
    F.bpoly(b, cx - s * 0.30, cy - s * 0.36, cx + s * 0.30, cy - s * 0.36, cx + s * 0.03, cy - s * 0.02, cx - s * 0.03, cy - s * 0.02)
    F.bpoly(b, cx - s * 0.03, cy + s * 0.02, cx + s * 0.03, cy + s * 0.02, cx + s * 0.30, cy + s * 0.36, cx - s * 0.30, cy + s * 0.36)
  elseif kind == "dial" then
    arc(b, cx, cy + s * 0.18, s * 0.42, math.pi, 2 * math.pi, s * 0.09, 10)
    F.bline_thick(b, cx, cy + s * 0.18, cx + s * 0.26, cy - s * 0.12, s * 0.09)
    F.brect(b, cx - s * 0.46, cy + s * 0.14, cx + s * 0.46, cy + s * 0.22)
  elseif kind == "chip" then
    F.bout(b, cx - s * 0.30, cy - s * 0.30, cx + s * 0.30, cy + s * 0.30, s * 0.08)
    for k = -1, 1, 2 do
      F.brect(b, cx - s * 0.12, cy + k * s * 0.30 - (k > 0 and 0 or s * 0.16), cx - s * 0.04, cy + k * s * 0.30 + (k > 0 and s * 0.16 or 0))
      F.brect(b, cx + s * 0.04, cy + k * s * 0.30 - (k > 0 and 0 or s * 0.16), cx + s * 0.12, cy + k * s * 0.30 + (k > 0 and s * 0.16 or 0))
      F.brect(b, cx + k * s * 0.30 - (k > 0 and 0 or s * 0.16), cy - s * 0.04, cx + k * s * 0.30 + (k > 0 and s * 0.16 or 0), cy + s * 0.04)
    end
  elseif kind == "therm" then
    F.brect(b, cx - s * 0.07, cy - s * 0.42, cx + s * 0.07, cy + s * 0.18)
    arc(b, cx, cy + s * 0.28, s * 0.16, 0, 2 * math.pi, s * 0.12, 10)
    F.brect(b, cx + s * 0.14, cy - s * 0.30, cx + s * 0.32, cy - s * 0.24)
    F.brect(b, cx + s * 0.14, cy - s * 0.12, cx + s * 0.32, cy - s * 0.06)
  elseif kind == "fan" then
    arc(b, cx, cy, s * 0.40, 0, 2 * math.pi, s * 0.07, 14)
    F.bline_thick(b, cx - s * 0.30, cy, cx + s * 0.30, cy, s * 0.09)
    F.bline_thick(b, cx, cy - s * 0.30, cx, cy + s * 0.30, s * 0.09)
  elseif kind == "buf" then
    F.brect(b, cx - s * 0.40, cy - s * 0.40, cx + s * 0.40, cy - s * 0.20)
    F.brect(b, cx - s * 0.40, cy - s * 0.10, cx + s * 0.40, cy + s * 0.10)
    F.brect(b, cx - s * 0.40, cy + s * 0.20, cx + s * 0.40, cy + s * 0.40)
  end
end

local GPIC = { VOL = "spk", REMAIN = "hour", SPD = "dial", BUF = "buf" }
local GSCALE = { VOL = { "MIN", "1/2", "MAX" }, REMAIN = { "E", "1/2", "F" }, BUF = { "0", "15", "30" } }

function F.gauge_lamp_xy(x, y) return x + 8, y + 9 end

function F.gauge_chrome_f(x, y, w, h, title, scale, n)
  scale = GSCALE[title] or scale
  F.a_plate(x, y, x + w, y + h, 6, "090905", 236, Z.EDG, 1.1)
  local lx, ly = F.gauge_lamp_xy(x, y)
  local lamp = { n = 0 }
  F.brect(lamp, lx, ly, lx + 6, ly + 6)
  F.flat(lamp, "0C2A3C", 0)
  local lf = { n = 0 }
  F.bout(lf, lx - 0.5, ly - 0.5, lx + 6.5, ly + 6.5, 0.8)
  F.flat(lf, "1C5A80", 0)
  local pic = { n = 0 }
  F.pic_draw(GPIC[title] or "buf", pic, x + w - 15, ly + 3, 11)
  F.flat(pic, Z.bg_on and Z.LAB or Z.VFD, 0)
  -- Title sits between the lamp and the separator. 9.5 still clears both.
  F.atxt(x + w / 2, y + 22, title, Z.FONT_B, 9.5, Z.LAB, 5, 0.8, false)
  local sep = { n = 0 }
  F.brect(sep, x + 7, y + 29, x + w - 7, y + 29.9)
  F.flat(sep, Z.EDG, 0)
  local gx, gy, gw, gh = F.gbox(x, y, w, h)
  -- 1.3.3: VOL and SPD towers trade 7 design px of bar width for bigger scale
  -- labels (6.8 -> 9). The tower plate keeps its size, so the dash does not grow.
  local big = Z.v131 and (title == "VOL" or title == "SPD")
  if big then gw = gw - 7 end
  local rail = { n = 0 }
  F.brect(rail, gx - 6, gy, gx - 4.8, gy + gh)
  F.flat(rail, Z.EDG, 0)
  F.ghost_bars("v", gx, gy, gw, gh, n, 2, true)
  local bx = gx + gw + 4
  F.ly_rect("lab", bx, gy, bx + 0.9, gy + gh)
  local i = 0
  while i < #scale do
    local yy = gy + gh - gh * i / (#scale - 1)
    local top = (i == 0 or i == #scale - 1)
    F.ly_rect("lab", bx, yy - 0.5, bx + (top and 4 or 3), yy + 0.5)
    i = i + 1
  end
  F.ly_flush()
  i = 0
  while i < #scale do
    local yy = gy + gh - gh * i / (#scale - 1)
    F.atxt(bx + 7, yy, scale[i + 1], Z.FONT_B, big and 9 or 6.8, Z.LAB, 4, 0, false)
    i = i + 1
  end
end

function F.gauge_chrome(x, y, w, h, title, scale, n)
  if Z.v131 and GPIC[title] then return F.gauge_chrome_f(x, y, w, h, title, scale, n or 22) end
  n = n or 22
  F.a_plate(x, y, x + w, y + h, 6, "090905", 236, Z.EDG, 1.1)
  F.atxt(x + w / 2, y + 14, title, Z.FONT_B, 9, Z.LAB, 5, 1.6, false)
  local gx, gy, gw, gh = x + 9, y + 28, w - 30, h - 80
  F.ghost_bars("v", gx, gy, gw, gh, n, 2, true)
  local i = 0
  while i < #scale do
    local yy = gy + gh - gh * i / (#scale - 1)
    F.ly_rect("lab", gx + gw + 3, yy, gx + gw + 9, yy + 1)
    i = i + 1
  end
  F.ly_flush()
  i = 0
  while i < #scale do
    local yy = gy + gh - gh * i / (#scale - 1)
    F.atxt(gx + gw + 12, yy, scale[i + 1], Z.FONT_B, 7, Z.LAB, 4, 0, false)
    i = i + 1
  end
end

-- 1.3.3: match the narrowed ghost column in the VOL / SPD tower chrome.
function F.tower_narrow(gw)
  if Z.v131 then return gw - 7 end
  return gw
end

function F.gauge_bars(x, y, w, h, n, frac, zones, narrow)
  local gx, gy, gw, ghgt = F.gbox(x, y, w, h)
  if narrow then gw = F.tower_narrow(gw) end
  F.vgauge(gx, gy, gw, ghgt, n, frac, zones, 2, false)
  F.ly_flush(F.meter_glow())
end

function F.gauge_vol_bars(x, y, w, h, n, frac, zones, narrow)
  local gx, gy, gw, ghgt = F.gbox(x, y, w, h)
  if narrow then gw = F.tower_narrow(gw) end
  F.vgauge_fine(gx, gy, gw, ghgt, n, frac, zones, 2)
  F.ly_flush(F.meter_glow())
end

function F.gauge_readout(x, y, w, h, readout, col, gh)
  local dw = F.a_dig_w(readout, 20)
  F.a_digits(x + w / 2 - dw / 2, y + h - 38, 20, readout, col, gh, 0.08)
end

function F.gauge_live(x, y, w, h, n, frac, zones, readout, col, gh)
  F.gauge_bars(x, y, w, h, n, frac, zones)
  F.gauge_readout(x, y, w, h, readout, col, gh)
end

function F.gaps_h(key, x, y, w, h, n, gap)
  local sw = (w - gap * (n - 1)) / n
  local pitch = sw + gap
  local i = 0
  while i < n - 1 do
    local gx = x + i * pitch + sw
    F.ly_rect(key, gx, y, gx + gap, y + h)
    i = i + 1
  end
end

function F.gaps_v(key, x, y, w, h, n, gap)
  local sh = (h - gap * (n - 1)) / n
  local pitch = sh + gap
  local i = 0
  while i < n - 1 do
    local gy = y + h - (i + 1) * pitch
    F.ly_rect(key, x, gy, x + w, gy + gap)
    i = i + 1
  end
end

function F.gaps_spec(key, x, y, w, h)
  local nseg = math.max(2, math.floor(h / 5.2))
  local step = 5.2
  local s = 0
  while s < nseg - 1 do
    local gy = y + h - (s + 1) * step
    F.ly_rect(key, x, gy, x + w, gy + 1.6)
    s = s + 1
  end
end

function F.gap_box(x, y, w, h)
  return x + 9, y + 28, w - 30, h - 80
end

function F.gap_mask()
  if Z.segs then return end
  local m = F.a_metrics()
  F.ly_reset()
  local sx, sy, sw = m.bx + 16, m.by + 14, 284
  F.gaps_spec("gap", sx + 10, sy + 28, sw - 20, 132)
  F.gaps_h("gap", sx + 26, sy + 176, sw - 40, 7, 44, 1.6)
  F.gaps_h("gap", sx + 26, sy + 192, sw - 40, 7, 44, 1.6)
  local bars = {
    { m.bx + 310, m.by + 14, 60, 214, 22 },
    { m.bx + 1088, m.by + 14, 60, 214, 22 },
    { m.bx + 1154, m.by + 14, 60, 214, 22 },
  }
  -- v13 fullscreen tapes are not these towers. The 1.2.1 mask stays.
  if m.fs and not Z.v13 then
    bars[#bars + 1] = { 20, 150, 66, 640, 48 }
    bars[#bars + 1] = { m.W - 86, 150, 66, 640, 48 }
  end
  local i = 1
  while i <= #bars do
    local b = bars[i]
    local gx, gy, gw, gh = F.gap_box(b[1], b[2], b[3], b[4])
    F.gaps_v("gap", gx, gy, gw, gh, b[5], 2)
    i = i + 1
  end
  local ly = m.cy0 + 28 + 3 * 55 + 6
  F.gaps_h("gap", m.cx0 + 38, ly, 238 - 50, 12, 14, 2.5)
  F.gaps_h("gapH", m.sx0, m.py, m.sw, 7, 110, 1.3)
  F.ly_emit("gap", "090905", 0, false)
  F.ly_emit("gapH", "060603", 0, false)
end

function F.brackets(x0, y0, x1, y1)
  local inset, ln = 10, 22
  local b = F.buf_get(36)
  local corners = {
    { x0 + inset, y0 + inset, 1, 1 },
    { x1 - inset, y0 + inset, -1, 1 },
    { x0 + inset, y1 - inset, 1, -1 },
    { x1 - inset, y1 - inset, -1, -1 },
  }
  local i = 1
  while i <= 4 do
    local cx, cy, sx, sy = corners[i][1], corners[i][2], corners[i][3], corners[i][4]
    F.bline_thick(b, cx, cy + sy * ln, cx, cy, 1.2)
    F.bline_thick(b, cx, cy, cx + sx * ln, cy, 1.2)
    i = i + 1
  end
  F.bemit(b, Z.EDG, 0, 0)
end

function F.chrome_a()
  local m = F.a_metrics()
  F.ly_reset()
  if not m.fs then
    local b = F.buf_get(37)
    F.bout(b, 0, 0, 1600, 900, 1)
    F.bemit(b, "000000", 0, 0)
    F.a_plate(24, 22, 1376, 62, 8, Z.AGL, 245, Z.EDG, 1.1)
    F.a_plate(1390, 22, 1480, 62, 8, Z.AGL, 245, Z.EDG, 1.1)
    F.a_plate(1490, 22, 1576, 62, 8, Z.AGL, 245, Z.EDG, 1.1)
    local xx = 40
    while xx < 1360 do
      F.ly_rect("tick", xx, 30, xx + 1, 54)
      xx = xx + 12
    end
    F.brackets(0, 0, 1600, 900)
    F.atxt(1435, 42, "+ NEW", Z.FONT_B, 13, Z.AM, 5, 1.5, true)
    F.atxt(1533, 42, "? HELP", Z.FONT_B, 13, Z.AM, 5, 1.5, true)
  else
    F.a_plate(18, 12, m.W - 18, 92, 10, Z.FAS, 236, Z.FASE, 1.3)
    F.ghost_sweep_fs(m)
    F.gauge_chrome(20, 150, 66, 640, "VOL", { "0", "50", "100" }, 48)
    F.gauge_chrome(m.W - 86, 150, 66, 640, "POS", { "0", "50", "100" }, 48)
  end
  F.a_plate(m.bx, m.by, m.bx + 1480, m.by + 242, 12, Z.FAS, 232, Z.FASE, 1.3)
  F.a_plate(m.bx + 4, m.by + 4, m.bx + 1476, m.by + 238, 9, nil, 0, Z.INN, 1)
  local sx, sy, sw, sh = m.bx + 16, m.by + 14, 284, 214
  F.a_plate(sx, sy, sx + sw, sy + sh, 6, "090905", 236, Z.EDG, 1.1)
  F.atxt(sx + 12, sy + 14, "SIGNAL", Z.FONT_B, 9, Z.LAB, 4, 1.6, false)
  F.atxt(sx + sw - 12, sy + 14, "SPECTRUM 28 BAND", Z.FONT_M, 7.5, Z.VFD, 6, 1, false)
  F.spectrum_draw(sx + 10, sy + 28, sw - 20, 132, Z.zero28, nil, true)
  F.atxt(sx + 12, sy + 176 + 3.5, "L", Z.FONT_B, 9, Z.LAB, 4, 0, false)
  F.atxt(sx + 12, sy + 192 + 3.5, "R", Z.FONT_B, 9, Z.LAB, 4, 0, false)
  F.ghost_bars("h", sx + 26, sy + 176, sw - 40, 7, 44, 1.6, false)
  F.ghost_bars("h", sx + 26, sy + 192, sw - 40, 7, 44, 1.6, false)
  F.ly_flush()
  F.gauge_chrome(m.bx + 310, m.by + 14, 60, 214, "VOL", { "0", "50", "100" })
  F.a_plate(m.hx0, m.hy0, m.hx1, m.hy1, 10, Z.FAS, 255, Z.HERO, 1.4)
  local xx = m.hx0 + 14
  while xx < m.hx1 - 14 do
    F.ly_rect("grid", xx, m.hy0 + 82, xx + 1, m.hy1 - 56)
    xx = xx + 14
  end
  F.sweep_draw(m.sx0, m.hy0 + 14, m.sw, 44, 48, -1, Z.ZN, 5, nil, true)
  local i = 0
  while i < 6 do
    local tx = m.sx0 + m.sw * (i / 5) * 0.985 + 4
    F.ly_rect("lab", tx, m.hy0 + 62, tx + 1, m.hy0 + 66)
    i = i + 1
  end
  F.ly_flush()
  i = 0
  while i < 5 do
    local tx = m.sx0 + m.sw * (i / 5) * 0.985 + 4
    F.atxt(tx, m.hy0 + 73, tostring(i * 2), Z.FONT_B, 8, Z.LAB, 5, 0, false)
    i = i + 1
  end
  F.atxt(m.sx0 + m.sw, m.hy0 + 73, "LEVEL", Z.FONT_B, 8, Z.VFD, 6, 1.5, false)
  F.atxt(m.hx0 + 20, m.hy0 + 88, "ELAPSED", Z.FONT_B, 8.5, Z.LAB, 4, 1.6, false)
  F.atxt(m.hx0 + 396, m.hy0 + 90, "REMAIN", Z.FONT_B, 8.5, Z.LAB, 4, 1.6, false)
  F.ghost_bars("h", m.sx0, m.py, m.sw, 7, 110, 1.3, false)
  F.ly_flush()
  F.atxt(m.sx0, m.py + 18, "00:00", Z.FONT_M, 7.5, Z.VFD, 4, 0, false)
  F.atxt(m.sx0 + m.sw, m.py + 18, "21:00", Z.FONT_M, 7.5, Z.VFD, 6, 0, false)
  F.gauge_chrome(m.bx + 1088, m.by + 14, 60, 214, "SPD", { "0.5", "1", "2" })
  F.gauge_chrome(m.bx + 1154, m.by + 14, 60, 214, "BUF", { "0", "50", "100" })
  F.a_plate(m.cx0, m.cy0, m.cx0 + 238, m.cy0 + 214, 6, "090905", 236, Z.EDG, 1.1)
  F.atxt(m.cx0 + 12, m.cy0 + 14, "STATUS", Z.FONT_B, 9, Z.LAB, 4, 1.6, false)
  F.atxt(m.cx0 + 238 - 12, m.cy0 + 14, "SW / TELLTALE", Z.FONT_M, 7.5, Z.VFD, 6, 1, false)
  F.atxt(m.cx0 + 12, m.cy0 + 28 + 3 * 55 + 6 + 6, "LVL", Z.FONT_B, 8, Z.LAB, 4, 1, false)
  F.ghost_bars("h", m.cx0 + 38, m.cy0 + 28 + 3 * 55 + 6, 238 - 50, 12, 14, 2.5, false)
  F.ly_flush()
end

function F.ghost_sweep_fs(m)
  F.sweep_draw(40, 22, m.W - 80, 48, 120, -1, Z.ZN, 6, nil, true)
  local i = 0
  while i < 11 do
    local tx = 40 + (m.W - 80) * i / 10 * 0.995 + 4
    F.ly_rect("lab", tx, 74, tx + 1, 78)
    i = i + 1
  end
  F.ly_flush()
  i = 0
  while i < 11 do
    local tx = 40 + (m.W - 80) * i / 10 * 0.995 + 4
    F.atxt(tx, 85, tostring(i), Z.FONT_B, 8, Z.LAB, 5, 0, false)
    i = i + 1
  end
end

function F.bar_count(frac, n)
  if not frac or frac < 0 or n < 1 then return 0 end
  local c, i = 0, 0
  while i < n do
    if (i + 0.5) / n <= frac then c = c + 1 else break end
    i = i + 1
  end
  return c
end

function F.sweep_count(level, n)
  if not level or level < 0 or n < 1 then return 0 end
  local den = n - 1
  local c, i = 0, 0
  while i < n do
    if den == 0 or i / den <= level then c = c + 1 else break end
    i = i + 1
  end
  return c
end

function F.meter_sig(v, m)
  local nseg = math.max(2, math.floor(132 / 5.2))
  local t, i = {}, 1
  local bands, peaks = v.bands or Z.zero28, v.peaks
  while i <= #bands do
    t[#t + 1] = F.pyround((bands[i] or 0) * nseg)
    t[#t + 1] = peaks and F.pyround((peaks[i] or 0) * nseg) or 0
    i = i + 1
  end
  local sn = m.fs and 120 or 48
  t[#t + 1] = F.sweep_count(v.level, sn)
  t[#t + 1] = v.lpeak and F.pyround(v.lpeak * (sn - 1)) or -1
  t[#t + 1] = F.sweep_count(v.level, 48)
  t[#t + 1] = v.lpeak and F.pyround(v.lpeak * 47) or -1
  t[#t + 1] = F.bar_count(v.l, 44)
  t[#t + 1] = F.bar_count(v.r, 44)
  t[#t + 1] = F.vol_pct(v.vol_f)
  t[#t + 1] = F.vol_pct(v.sys_f)
  t[#t + 1] = F.bar_count(v.spd_f, 22)
  t[#t + 1] = F.bar_count(v.buf_f, 22)
  t[#t + 1] = F.bar_count(v.prog, 110)
  t[#t + 1] = F.bar_count(v.prog, 48)
  t[#t + 1] = F.bar_count(v.level, 14)
  t[#t + 1] = m.fs and 1 or 0
  t[#t + 1] = Z.sw or 0
  t[#t + 1] = Z.sh or 0
  return table.concat(t, ",")
end

function F.needle_sig(m, v)
  local xh = m.sx0 + m.sw * (v.prog or 0)
  return string.format("%d:%d:%d", math.floor(xh * 2 + 0.5), Z.sw or 0, m.fs and 1 or 0)
end

function F.slow_sig(v)
  local bits = {
    v.title or "", v.elp or "", v.rem or "", v.ofline or "",
    v.vol_s or "", v.sys_s or "", v.spd_s or "", v.buf_s or "",
    v.playing and "1" or "0", v.pr and "1" or "0", v.mu and "1" or "0",
    v.live and "1" or "0", v.elp_col or "", v.rem_col or "",
    Z.paused and "p" or "g", Z.fs and "f" or "w",
    Z.flash_hold or "",
    (Z.go_until and mp.get_time() < Z.go_until) and "go" or "",
    tostring(Z.sw or 0), tostring(Z.sh or 0), Z.mode or "",
  }
  local caps = F.cap_list()
  local i = 1
  while i <= #caps do
    bits[#bits + 1] = caps[i][1] .. "=" .. F.cap_state(caps[i][1])
    i = i + 1
  end
  local ids = { "play", "mute", "fs", "prev", "back", "fwd", "next" }
  i = 1
  while i <= #ids do
    bits[#bits + 1] = ids[i] .. (F.hot(ids[i]) and "1" or "0")
    i = i + 1
  end
  bits[#bits + 1] = (Z.glayout or "A") .. (Z.fs_flag and "F" or "f")
  local prog_pct = math.floor((v.prog or 0) * 100 + 0.5)
  bits[#bits + 1] = "pos" .. prog_pct
  return table.concat(bits, "|")
end

function F.meters_draw(m, v)
  local zn = Z.ZN
  local glow = F.meter_glow()
  F.ly_reset()
  if m.fs then
    F.sweep_draw(40, 22, m.W - 80, 48, 120, v.level, zn, 6, v.lpeak, false)
    F.ly_flush(glow)
    F.gauge_vol_bars(20, 150, 66, 640, 48, v.sys_f, zn)
    F.gauge_bars(m.W - 86, 150, 66, 640, 48, v.prog, { { 1, "vf" } })
  end
  local sx, sy, sw = m.bx + 16, m.by + 14, 284
  F.spectrum_draw(sx + 10, sy + 28, sw - 20, 132, v.bands, v.peaks, false)
  F.hgauge(sx + 26, sy + 176, sw - 40, 7, 44, v.l, zn, 1.6, nil, false)
  F.hgauge(sx + 26, sy + 192, sw - 40, 7, 44, v.r, zn, 1.6, nil, false)
  F.ly_flush(glow)
  F.gauge_vol_bars(m.bx + 310, m.by + 14, 60, 214, 22, v.vol_f, zn, true)
  F.sweep_draw(m.sx0, m.hy0 + 14, m.sw, 44, 48, v.level, zn, 5, v.lpeak, false)
  F.ly_flush(glow)
  F.hgauge(m.sx0, m.py, m.sw, 7, 110, v.prog, { { 1, "vf" } }, 1.3, 0.84, false)
  F.ly_flush(glow)
  F.gauge_bars(m.bx + 1088, m.by + 14, 60, 214, 22, v.spd_f, { { 1, "vf" } }, true)
  F.gauge_bars(m.bx + 1154, m.by + 14, 60, 214, 22, v.buf_f, Z.BUFZ)
  local ly = m.cy0 + 28 + 3 * 55 + 6
  F.hgauge(m.cx0 + 38, ly, 238 - 50, 12, 14, v.level, zn, 2.5, nil, false)
  F.ly_flush(glow)
end

function F.needle(m, v)
  local xh = m.sx0 + m.sw * (v.prog or 0)
  F.ly_reset()
  F.ly_rect("pk", xh - 1.5, m.py - 4, xh + 1.5, m.py + 11)
  F.ly_flush(F.meter_glow())
end

function F.slow_draw(m, v)
  if m.fs then
    F.atxt(40, 112, v.title, Z.FONT_V, 26, Z.VF, 4, 1, true)
    F.gauge_readout(20, 150, 66, 640, v.sys_s, v.sys_col, v.sys_gh)
    local pos_s = string.format("%02d", math.floor(v.prog * 100 + 0.5))
    F.gauge_readout(m.W - 86, 150, 66, 640, pos_s, Z.VF, Z.GH)
  else
    F.atxt(40, 42, v.title, Z.FONT_V, 30, Z.VF, 4, 1, true)
  end
  F.gauge_readout(m.bx + 310, m.by + 14, 60, 214, v.vol_s, v.vol_col, v.vol_gh)
  if v.mu then F.atxt(m.bx + 340, m.by + 86, "MUTE", Z.FONT_B, 9, Z.AM, 5, 1, true) end
  if v.elp ~= "" then
    F.a_digits(m.hx0 + 20, m.hy0 + 98, 58, v.elp, v.elp_col, Z.GH, 0.09)
  elseif v.live then
    F.atxt(m.hx0 + 20, m.hy0 + 120, "LIVE", Z.FONT_B, 28, Z.VF, 4, 1.2, true)
  end
  if v.rem ~= "" then
    F.a_digits(m.hx0 + 396, m.hy0 + 104, 34, v.rem, v.rem_col, v.rem_gh, 0.09)
  end
  if v.ofline ~= "" then
    F.atxt(m.hx0 + 396, m.hy0 + 148, v.ofline, Z.FONT_M, 8.5, Z.VFD, 4, 1.2, false)
  end
  local play_on, pause_on = "on", "off"
  if v.pr then play_on, pause_on = "off", "warn"
  elseif not v.playing then play_on, pause_on = "off", "on" end
  F.ly_reset()
  F.a_cap(m.hx0 + 560, m.hy0 + 92, 118, 24, "PLAY", play_on)
  F.a_cap(m.hx0 + 560, m.hy0 + 120, 118, 24, "PAUSE", pause_on)
  F.caps_flush()
  local kind = (v.playing and not v.pr) and "pause" or "play"
  F.ly_reset()
  local i = 1
  while i <= #m.keys do
    local k = m.keys[i]
    local pressed = (k.id == "play" and v.pr) or (k.id ~= "play" and F.hot(k.id))
    local kk = (k.id == "play") and kind or k.kind
    F.a_key(k, pressed, kk)
    i = i + 1
  end
  F.keys_flush()
  F.ly_flush()
  F.gauge_readout(m.bx + 1088, m.by + 14, 60, 214, v.spd_s, Z.VF, Z.GH)
  F.gauge_readout(m.bx + 1154, m.by + 14, 60, 214, v.buf_s, Z.VF, Z.GH)
  F.ly_reset()
  local caps = F.cap_list()
  local cw, ch, gp = 51, 50, 5
  i = 1
  while i <= #caps do
    local id, lab = caps[i][1], caps[i][2]
    local col = (i - 1) % 4
    local row = math.floor((i - 1) / 4)
    F.a_cap(m.cx0 + 11 + col * (cw + gp), m.cy0 + 28 + row * (ch + gp), cw, ch, lab, F.cap_state(id))
    i = i + 1
  end
  F.caps_flush()
  if Z.paused and not Z.demo and Z.b and Z.b.hold then
    F.with_hold(function() F.hold_panel(Z.b.hold) end)
  end
  F.with_hold(function() F.go_flash() end)
end

-- ===================================================================================
-- 1.3.0. LED ticker, telltale bank, retro keycaps, SIGNAL / BUF / hero / status / POS.
-- ===================================================================================
local function nb() return { n = 0 } end

-- lit buffer: halo copy under a sharp copy (same recipe as ly_emit)
function F.lit(b, col)
  if not b or (b.n or 0) < 1 then return end
  if (Z.blur or 0) > 0 and not Z.noblur then F.bemit(b, col, Z.balpha or 0x30, Z.blur, 0) end
  F.bemit(b, col, 0, 0, 0)
end
function F.flat(b, col, alpha)
  if not b or (b.n or 0) < 1 then return end
  F.bemit(b, col, alpha or 0, 0, 0)
end

-- ---- 5x7 dot-matrix font (original, hand-drawn on the grid) ---------------------
local GLY = {
  ["A"] = ".###.#...##...#######...##...##...#", ["B"] = "####.#...##...#####.#...##...#####.",
  ["C"] = ".###.#...##....#....#....#...#.###.", ["D"] = "####.#...##...##...##...##...#####.",
  ["E"] = "######....#....####.#....#....#####", ["F"] = "######....#....####.#....#....#....",
  ["G"] = ".###.#...##....#.####...##...#.####", ["H"] = "#...##...##...#######...##...##...#",
  ["I"] = ".###...#....#....#....#....#...###.", ["J"] = "..###...#....#....#....##...#..##..",
  ["K"] = "#...##..#.#.#..##...#.#..#..#.#...#", ["L"] = "#....#....#....#....#....#....#####",
  ["M"] = "#...###.###.#.##.#.##...##...##...#", ["N"] = "#...###..##.#.##..###...##...##...#",
  ["O"] = ".###.#...##...##...##...##...#.###.", ["P"] = "####.#...##...#####.#....#....#....",
  ["Q"] = ".###.#...##...##...##.#.##..#..##.#", ["R"] = "####.#...##...#####.#.#..#..#.#...#",
  ["S"] = ".#####....#.....###.....#....#####.", ["T"] = "#####..#....#....#....#....#....#..",
  ["U"] = "#...##...##...##...##...##...#.###.", ["V"] = "#...##...##...##...##...#.#.#...#..",
  ["W"] = "#...##...##...##.#.##.#.###.###...#", ["X"] = "#...##...#.#.#...#...#.#.#...##...#",
  ["Y"] = "#...##...#.#.#...#....#....#....#..", ["Z"] = "#####....#...#...#...#...#....#####",
  ["0"] = ".###.#...##..###.#.###..##...#.###.", ["1"] = "..#...##....#....#....#....#...###.",
  ["2"] = ".###.#...#....#...#...#...#...#####", ["3"] = ".###.#...#....#..##.....##...#.###.",
  ["4"] = "...#...##..#.#.#..#.#####...#....#.", ["5"] = "######....####.....#....##...#.###.",
  ["6"] = "..##..#...#....####.#...##...#.###.", ["7"] = "#####....#...#...#...#...#...#...#.",
  ["8"] = ".###.#...##...#.###.#...##...#.###.", ["9"] = ".###.#...##...#.####....#...#..##..",
  [" "] = "...................................", ["."] = "..........................##...##..",
  [","] = "................##....#...#........", [":"] = "......##...##........##...##.......",
  [";"] = ".....##...##..........##....#...#..", ["-"] = "...............#####...............",
  ["_"] = "..............................#####", ["/"] = "....#....#...#...#...#...#....#....",
  ["|"] = "..#....#....#....#....#....#....#..", ["("] = "...#...#...#....#....#.....#.....#.",
  [")"] = ".#.....#.....#.....#....#...#...#..", ["'"] = "..#....#...#.......................",
  ["\""] = ".#.#..#.#..#.#.....................", ["!"] = "..#....#....#....#....#.........#..",
  ["?"] = ".###.#...#....#...#...#.........#..", ["&"] = ".##..#..#.#.#...#...#.#.##..#..##.#",
  ["+"] = "......#....#..#####..#....#........", ["="] = "..............#####.....#####......",
  ["#"] = ".#.#..#.#.#####.#.#.#####.#.#..#.#.", ["@"] = ".###.#...##.####.#.##.###.#....###.",
  ["*"] = ".....#.#.#.###.#####.###.#.#.#.....", ["["] = ".###..#....#....#....#....#....###.",
  ["]"] = ".###....#....#....#....#....#..###.", ["<"] = "...#...#...#...#.....#.....#.....#.",
  [">"] = ".#.....#.....#.....#...#...#...#...", ["%"] = "##..###..#...#...#...#...#..###..##",
  ["~"] = "...............#...#.#.#...#.......",
}
local GCOL = {}
local function tk_build()
  for ch, s in pairs(GLY) do
    local cols = {}
    for c = 1, 5 do
      local m = 0
      for r = 1, 7 do
        local idx = (r - 1) * 5 + c
        if s:sub(idx, idx) == "#" then m = m + 2 ^ (r - 1) end
      end
      cols[c] = m
    end
    GCOL[ch] = cols
  end
end
tk_build()

local ACC = {}
do
  local function put(chars, base) for _, cp in ipairs(chars) do ACC[cp] = base end end
  put({ 0xC0, 0xC1, 0xC2, 0xC3, 0xC4, 0xC5, 0xE0, 0xE1, 0xE2, 0xE3, 0xE4, 0xE5 }, "A")
  put({ 0xC7, 0xE7 }, "C"); put({ 0xC8, 0xC9, 0xCA, 0xCB, 0xE8, 0xE9, 0xEA, 0xEB }, "E")
  put({ 0xCC, 0xCD, 0xCE, 0xCF, 0xEC, 0xED, 0xEE, 0xEF }, "I"); put({ 0xD1, 0xF1 }, "N")
  put({ 0xD2, 0xD3, 0xD4, 0xD5, 0xD6, 0xD8, 0xF2, 0xF3, 0xF4, 0xF5, 0xF6, 0xF8 }, "O")
  put({ 0xD9, 0xDA, 0xDB, 0xDC, 0xF9, 0xFA, 0xFB, 0xFC }, "U"); put({ 0xDD, 0xFD, 0xFF }, "Y")
  ACC[0x2013], ACC[0x2014], ACC[0x2212] = "-", "-", "-"
  ACC[0x2018], ACC[0x2019] = "'", "'"; ACC[0x201C], ACC[0x201D] = "\"", "\""
  ACC[0x2022], ACC[0x00B7] = "*", "."; ACC[0xDF] = "S"; ACC[0xA0] = " "
end

-- ASCII-only upper-case text for the matrix. Other scripts and emoji become one "?" per run.
function F.tk_norm(s)
  s = tostring(s or "")
  local out, i, n, junk = {}, 1, #s, false
  while i <= n do
    local b = s:byte(i)
    local cp, len = b, 1
    if b >= 0xF0 then cp = (b % 8) * 262144; len = 4
    elseif b >= 0xE0 then cp = (b % 16) * 4096; len = 3
    elseif b >= 0xC0 then cp = (b % 32) * 64; len = 2 end
    for k = 1, len - 1 do
      local c2 = s:byte(i + k) or 128
      cp = cp + (c2 % 64) * (64 ^ (len - 1 - k))
    end
    i = i + len
    local ch
    if cp < 128 then ch = string.char(cp):upper() else ch = ACC[cp] end
    if ch and GCOL[ch] then out[#out + 1] = ch; junk = false
    elseif ch == nil and cp >= 0x2E80 or (ch == nil and cp >= 0x1F000) then
      if not junk then out[#out + 1] = "?"; junk = true end
    elseif ch == nil then
      -- unknown Latin-range mark: drop it
    else out[#out + 1] = " " end
  end
  local r = table.concat(out)
  r = r:gsub("%s+", " ")
  return (r:gsub("^ ", ""):gsub(" $", ""))
end

-- ---- geometry ---------------------------------------------------------------------
-- 1.3.4: four equal button cells inside the title bar. Nik picked 1+3:
-- TRK, ON AIR, [title], MUTE, HOLD, HELP.
function F.bank_geom(m)
  local big = m.fs and true or false
  local cw, ch, gap, y = 44, 32, 5, 26
  local lx, rx, lens_gap = 58, 1370, 8
  if big then
    cw, ch, gap, y = 72, 60, 6, 22
    lx, rx, lens_gap = 70, m.W - 18 - 10, 10
    if Z.port then lx, rx = F.tl() + 52, F.tr() - 10 end   -- 1.4.4 portrait: margin to margin
    -- The bar keeps its old right edge (cut just short of F-22's corner help square).
    if Z.v13 and Z.sw and Z.sw >= 64 and not Z.port then
      local g = F.f22_geom(Z.sw, Z.sh or 0, Z.fs_flag and true or false)
      if g and g.help then
        local s, ox = Z.s or 1, Z.ox or 0
        local hx = (g.help.x - ox) / s
        if rx > hx - 14 then rx = hx - 14 end
      end
    end
  end
  local left, right = { "live" }, { "mute", "hold", "help" }
  local cells = {}
  local function put(id, x) cells[#cells + 1] = { id = id, x = x }; cells[id] = x end
  for i = 1, #left do put(left[i], lx + (i - 1) * (cw + gap)) end
  local lend = lx + #left * cw + (#left - 1) * gap
  local rstart = rx - (#right * cw + (#right - 1) * gap)
  for i = 1, #right do put(right[i], rstart + (i - 1) * (cw + gap)) end
  return { cells = cells, y = y, cw = cw, ch = ch, gap = gap, big = big,
    lend = lend, rstart = rstart, lens_gap = lens_gap }
end

function F.bank_box(bk, id)
  local x = bk.cells[id]
  if not x then return nil end
  return { x = x, y = bk.y, w = bk.cw, h = bk.ch }
end

function F.tk_geom(m)
  local bk = F.bank_geom(m)
  if m.fs then
    -- 1.3.2: dot pitch 7 -> 5 (text 49 -> 35 px high in the 64 px lens), centred in the lens
    return { x0 = bk.lend + bk.lens_gap + 4, x1 = bk.rstart - bk.lens_gap - 4, y0 = 20, y1 = 84, p = 5, d = 3.85, ty = 34, tag = 30 }
  end
  -- 1.3.2: dot pitch 4 -> 3 (text 28 -> 21 px high in the 30 px lens), centred in the lens
  return { x0 = bk.lend + bk.lens_gap + 4, x1 = bk.rstart - bk.lens_gap - 4, y0 = 27, y1 = 57, p = 3, d = 2.25, ty = 31, tag = 32 }
end

-- ---- 1.4.2 top bar clock ------------------------------------------------------------------
function F.now_epoch()
  if os.getenv("OMARAPTOR_SANDBOX") == "1" then
    local n = tonumber(os.getenv("OMARAPTOR_ZX_NOW") or "")
    if n then return n end
  end
  return os.time()
end

-- ---- ticker: static chrome (lens + unlit dots), dynamic scrolling drawing ----------
function F.tk_chrome(m)
  local g = F.tk_geom(m)
  local b = nb()
  F.brect(b, g.x0 - 4, g.y0, g.x1 + 4, g.y1)
  F.flat(b, "020302", 0)
  local e = nb()
  F.bout(e, g.x0 - 4, g.y0, g.x1 + 4, g.y1, 1)
  F.flat(e, Z.INN, 0)
  local sheen = nb()
  F.brect(sheen, g.x0 - 3, g.y0 + 1, g.x1 + 3, g.y0 + 2)
  F.flat(sheen, "10140C", 0)
  local cols = math.floor((g.x1 - g.x0) / g.p)
  local c = 0
  while c < cols do
    local r = 0
    while r < 7 do
      F.ly_rect("gh", g.x0 + c * g.p, g.ty + r * g.p, g.x0 + c * g.p + g.d, g.ty + r * g.p + g.d)
      r = r + 1
    end
    c = c + 1
  end
  F.ly_flush(false)
  F.atxt(g.tag, g.y0 + (g.y1 - g.y0) / 2 - (m.fs and 6 or 4), "TRK", Z.FONT_B, m.fs and 12 or 8, Z.AM, 4, 1.6, true)
  F.atxt(g.tag, g.y0 + (g.y1 - g.y0) / 2 + (m.fs and 9 or 6), "TITLE", Z.FONT_M, m.fs and 8 or 5.5, Z.VFD, 4, 1, false)
end

function F.tk_drawing(m, title)
  local g = F.tk_geom(m)
  local key = table.concat({ title, g.x0, g.x1, g.p, Z.sw or 0, Z.sh or 0 }, "|")
  if Z.tk_key == key then return Z.tk_cache end
  local txt = F.tk_norm(title)
  local cols = math.floor((g.x1 - g.x0) / g.p)
  local mask = {}
  local function put(s)
    for i = 1, #s do
      local cc = GCOL[s:sub(i, i)] or GCOL["?"]
      for c = 1, 5 do mask[#mask + 1] = cc[c] end
      mask[#mask + 1] = 0
    end
  end
  put(txt)
  local len = #mask
  local fits = (len + 1 <= cols) and not Z.tk_mq
  local period, copies = len, 1
  if not fits then
    -- marquee: the loop joins with the same " // " separator (3 blanks + 4 x 6 columns), so the wrap has no gap
    local gap = Z.tk_mq and 0 or math.max(12, math.floor(cols * 0.18))
    if Z.tk_mq then put(" // ") end   -- marquee: the wrap repeats the same " // " separator
    for _ = 1, gap do mask[#mask + 1] = 0 end
    period = #mask
    local base = {}
    for i = 1, period do base[i] = mask[i] end
    copies = math.ceil(cols / period) + 1
    for k = 2, copies do for i = 1, period do mask[#mask + 1] = base[i] end end
  end
  local s = Z.s or 1
  local parts = {}
  local d, p = g.d * s, g.p * s
  local X0, Y0 = F.X(g.x0), F.Y(g.ty)
  local start = fits and 1 or 0
  for ci = 1, #mask do
    local mk = mask[ci]
    if mk ~= 0 then
      local x = X0 + (ci - 1 + (fits and 1 or 0)) * p
      for r = 0, 6 do
        if math.floor(mk / 2 ^ r) % 2 == 1 then
          local y = Y0 + r * p
          parts[#parts + 1] = string.format("m %.1f %.1f l %.1f %.1f %.1f %.1f %.1f %.1f",
            x, y, x + d, y, x + d, y + d, x, y + d)
        end
      end
    end
  end
  Z.tk_key = key
  Z.tk_cache = { path = table.concat(parts, " "), period = period, fits = fits, cols = cols }
  local base = Z.tk_base or title
  if Z.tk_bseen ~= base then Z.tk_pos = 0; Z.tk_bseen = base end
  return Z.tk_cache
end

function F.tk_title()
  local v = Z.view_title
  if v and v ~= "" then return v end
  return ""
end

-- @@ZONES@@
-- 1.4.2 top bar: fixed clock (left), scrolling title (middle), fixed date (right).
-- The middle loop is TITLE, music-note icon, TITLE, music-note icon, ... seamless, always scrolling.
local MQ_NOTE = { "..##...", "..#.#..", "..#..#.", "..#....", "###....", "###....", ".......", w = 7 }
-- calm green for the fixed clock and date: cooler and a little dimmer than the title green Z.VF (BGR)
local CALM = "A8D68E"

function F.mq_segments(v)
  local title = v.title_raw or v.title or ""
  return F.tk_norm(title):gsub("^%s+", ""):gsub("%s+$", "")
end

function F.mq_drawing(m, v)
  local g = F.tk_geom(m)
  local t = F.mq_segments(v)
  local z = F.zone_cols(m)
  local key = table.concat({ t, z.mx0, z.mx1, g.p, Z.sw or 0, Z.sh or 0 }, "|")
  if Z.mq_key == key then return Z.mq_cache end
  local cols = math.floor((z.mx1 - z.mx0) / g.p)
  local s = Z.s or 1
  local d, p = g.d * s, g.p * s
  local X0, Y0 = F.X(z.mx0), F.Y(g.ty)
  local ops = {}
  local cx = 0
  -- title
  local dd = d
  local top = Y0 + (p - dd) / 2
  for i = 1, #t do
    local cc = GCOL[t:sub(i, i)] or GCOL["?"]
    for c = 1, 5 do
      local mk = cc[c]
      if mk ~= 0 then
        for r = 0, 6 do
          if math.floor(mk / 2 ^ r) % 2 == 1 then
            ops[#ops + 1] = { cx + (c - 1), top + r * p, dd }
          end
        end
      end
    end
    cx = cx + 6
  end
  -- separator: music note, dimmer than the title, with even space on both sides
  cx = cx + 4
  local nd = d * 0.8
  for r = 1, 7 do
    local row = MQ_NOTE[r]
    for c = 1, 7 do
      if row:sub(c, c) == "#" then
        ops[#ops + 1] = { cx + (c - 1), Y0 + (p - nd) / 2 + (r - 1) * p, nd, true }
      end
    end
  end
  cx = cx + 7 + 4
  local period = math.max(cx, 1)
  local copies = math.ceil(cols / period) + 2
  Z.mq_key = key
  -- ops are kept in dot columns; mq_emit places them each frame and cuts every dot at the
  -- middle-zone edges, so no scroll dot is ever emitted outside the middle zone.
  Z.mq_cache = { ops = ops, X0 = X0, p = p, L = X0, R = F.X(z.mx1), period = period, copies = copies, cols = cols }
  if Z.tk_bseen ~= t then Z.tk_pos = 0; Z.tk_bseen = t end
  return Z.mq_cache
end

-- Fixed zones, in dot columns of the lens. Widths are constant, so nothing reflows.
function F.zone_cols(m)
  local g = F.tk_geom(m)
  if Z.zc and Z.zc.g == g.x0 .. ":" .. g.x1 .. ":" .. g.p then return Z.zc end
  -- 1.4.3 clock: pad 4 + HH MM (4 digits x 6 x 0.92) + 1 colon (2.4) + gap 1.6
  --        + AM/PM (2 x 6 x 0.56, space reserved in 24 h) + pad 4
  local clock_cols = 4 + 4 * 6 * 0.92 + 2.4 + 1.6 + 2 * 6 * 0.56 + 4
  -- 1.4.4 date: "SAT 12 DEC" = 10 chars x 6 x 0.6, plus 3 columns of padding on each side
  local date_cols = 10 * 6 * 0.6 + 6
  local z = { mx0 = g.x0 + clock_cols * g.p, mx1 = g.x1 - date_cols * g.p,
    g = g.x0 .. ":" .. g.x1 .. ":" .. g.p }
  Z.zc = z
  return z
end


-- @@FIXED@@
-- Fixed clock (left) and date (right), calm green LED dot-matrix. Redrawn only when the second changes.
local function fx_rect(t, x, y, w, h)
  t[#t + 1] = string.format("m %.1f %.1f l %.1f %.1f %.1f %.1f %.1f %.1f", x, y, x + w, y, x + w, y + h, x, y + h)
end

-- draw text at column cx (design px), scale k; returns advance in design px
local function fx_text(t, str, x, k, g, s, y0, dotk)
  local p, d = g.p * s, g.d * s
  local dd = d * k * (dotk or 1)
  local top = y0 + (7 * p - 7 * p * k) / 2 + (p * k - dd) / 2
  for i = 1, #str do
    local cc = GCOL[str:sub(i, i)] or GCOL["?"]
    for c = 1, 5 do
      local mk = cc[c]
      if mk ~= 0 then
        for r = 0, 6 do
          if math.floor(mk / 2 ^ r) % 2 == 1 then
            fx_rect(t, x + (c - 1) * k * p, top + r * k * p, dd, dd)
          end
        end
      end
    end
    x = x + 6 * k * p
  end
  return x
end

function F.fixed_emit(m)
  local g = F.tk_geom(m)
  local z = F.zone_cols(m)
  local s = Z.s or 1
  local p, d = g.p * s, g.d * s
  local Y0 = F.Y(g.ty)
  local sec = math.floor(F.now_epoch())
  local c24 = Z.clk24
  local lit, dim, colon = {}, {}, {}
  local k = 0.92
  -- 1.4.4: the HH:MM block is centred in the lens on both axes (lit dots, not glyph cells); AM/PM shares its baseline
  local ddL = d * k * 0.96
  local blockH = 6 * k * p + ddL
  local ymid = (F.Y(g.y0) + F.Y(g.y1)) / 2
  local btop = ymid - blockH / 2
  local base = btop + blockH
  -- text whose dots end on the baseline (smaller text sits on the same line as HH:MM)
  local function btext(t, str, x, kk, dotk)
    local dd = d * kk * dotk
    local top = base - 6 * kk * p - dd
    for i = 1, #str do
      local cc = GCOL[str:sub(i, i)] or GCOL["?"]
      for c = 1, 5 do
        local mk = cc[c]
        if mk ~= 0 then
          for r = 0, 6 do
            if math.floor(mk / 2 ^ r) % 2 == 1 then
              fx_rect(t, x + (c - 1) * kk * p, top + r * kk * p, dd, dd)
            end
          end
        end
      end
      x = x + 6 * kk * p
    end
    return x
  end
  local hh = c24 and os.date("%H", sec) or os.date("%I", sec)
  if not c24 then hh = hh:gsub("^0", "") end           -- 12 h: no blank leading slot pushing the clock right
  local slot, ak = 6 * k * p, 0.56
  local vis = #hh * slot + 2.4 * p + 2 * slot           -- HH, colon, MM (each glyph ends in one blank column)
  if c24 then vis = vis - k * p else vis = vis + 1.6 * p + 2 * 6 * ak * p - ak * p end
  local bl, br = F.X(g.x0 - 4), F.X(z.mx0 - 2.5 * g.p)  -- lens edge to the divider
  local x = bl + (br - bl - vis) / 2
  btext(lit, hh, x, k, 0.96); x = x + #hh * slot
  local colon_on = (sec % 2 == 0)
  local csz = d * 0.8
  local function draw_colon(xx)
    fx_rect(colon, xx + 0.6 * p, btop + blockH * 0.32 - csz / 2, csz, csz)
    fx_rect(colon, xx + 0.6 * p, btop + blockH * 0.70 - csz / 2, csz, csz)
  end
  draw_colon(x); x = x + 2.4 * p
  btext(lit, os.date("%M", sec), x, k, 0.96); x = x + 2 * slot
  if not c24 then
    btext(dim, os.date("%p", sec), x + 1.6 * p, ak, 0.9)
  end
  -- date: centred in its own zone (divider to lens edge) and on the lens centre line, square dot pitch
  local dt = os.date("%a %d %b", sec):upper()
  local dk, dko = 0.6, 0.92
  local dH = 6 * dk * p + d * dk * dko
  local dw = #dt * 6 * dk * p - dk * p
  local dl, dr = F.X(z.mx1 + 2.5 * g.p), F.X(g.x1 + 4)
  local dx = dl + (dr - dl - dw) / 2
  local white = {}
  base = ymid + dH / 2
  btext(white, dt:sub(1, 3), dx, dk, dko)
  btext(lit, dt:sub(4), dx + 3 * 6 * dk * p, dk, dko)
  local c2, c4 = math.floor(F.Y(g.y0) + 1.5), math.floor(F.Y(g.y1) - 0.5)
  local function emit(t, alpha)
    if #t == 0 then return end
    F.P(string.format("{\\an7\\pos(0,0)\\clip(%d,%d,%d,%d)\\bord0\\shad0\\1c&H%s&\\1a&H%02X&\\p1}%s{\\p0}",
      math.floor(F.X(g.x0) - 2), c2, math.floor(F.X(g.x1) + 2), c4, CALM, alpha, table.concat(t, " ")))
  end
  emit(lit, 0x10)
  emit(dim, 0x30)
  if colon_on then emit(colon, 0x10) end
  if #white > 0 then
    local wp = table.concat(white, " ")
    F.P(string.format("{\\an7\\pos(0,0)\\bord0\\shad0\\1c&HF2F2F2&\\1a&H70&\\blur%.2f\\p1}%s{\\p0}", 1.2 * s, wp))
    F.P(string.format("{\\an7\\pos(0,0)\\bord0\\shad0\\1c&HF2F2F2&\\1a&H08&\\p1}%s{\\p0}", wp))
  end
  -- thin zone dividers, centred in the gap between each fixed zone and the scroll
  local dv = {}
  local function divider(xd)
    fx_rect(dv, F.X(xd), Y0 - 0.5 * p, math.max(1, s), 8 * p)
  end
  divider(z.mx0 - 2.5 * g.p)
  divider(z.mx1 + 2.5 * g.p)
  F.P(string.format("{\\an7\\pos(0,0)\\bord0\\shad0\\1c&H%s&\\1a&H88&\\p1}%s{\\p0}", CALM, table.concat(dv, " ")))
end

function F.fixed_sig()
  return string.format("%d:%d", math.floor(F.now_epoch()), Z.clk24 and 1 or 0)
end

-- middle marquee emit: clipped to the middle zone, per-style colours, sub-dot glide
function F.mq_emit(m, v)
  local d = F.mq_drawing(m, v)
  local s = Z.s or 1
  local off = (Z.tk_pos or 0) % d.period
  local p, L, R = d.p, d.L, d.R
  local main, note, gm, gn = {}, {}, {}, {}
  local function put(dst, x0, x1, y, h)
    dst[#dst + 1] = string.format("m %.1f %.1f l %.1f %.1f %.1f %.1f %.1f %.1f", x0, y, x1, y, x1, y + h, x0, y + h)
  end
  for n = 0, d.copies - 1 do
    local ox = n * d.period - off
    for _, o in ipairs(d.ops) do
      local x = d.X0 + (o[1] + ox) * p
      local w = o[3]
      if x + w > L and x < R then
        local x0, x1 = math.max(x, L), math.min(x + w, R)
        if o[4] then put(note, x0, x1, o[2], w) else put(main, x0, x1, o[2], w) end
      end
    end
  end
  -- glow: only dots that sit fully inside the zone, pulled in by the blur radius, so the blur
  -- never spills past the zone edges
  local glow = (Z.blur or 0) > 0 and not Z.noblur
  local br = (Z.blur or 1.6) * s
  if glow then
    for n = 0, d.copies - 1 do
      local ox = n * d.period - off
      for _, o in ipairs(d.ops) do
        local x = d.X0 + (o[1] + ox) * p
        if x >= L + br and x + o[3] <= R - br then
          if o[4] then put(gn, x, x + o[3], o[2], o[3]) else put(gm, x, x + o[3], o[2], o[3]) end
        end
      end
    end
  end
  if glow and #gm > 0 then
    F.P(string.format("{\\an7\\pos(0,0)\\bord0\\shad0\\1c&H%s&\\1a&H60&\\blur%.2f\\p1}%s{\\p0}", Z.VF, br, table.concat(gm, " ")))
  end
  if #main > 0 then
    F.P(string.format("{\\an7\\pos(0,0)\\bord0\\shad0\\1c&H%s&\\1a&H00&\\p1}%s{\\p0}", Z.VF, table.concat(main, " ")))
  end
  if #note > 0 then
    F.P(string.format("{\\an7\\pos(0,0)\\bord0\\shad0\\1c&H%s&\\1a&H48&\\p1}%s{\\p0}", Z.VF, table.concat(note, " ")))
  end
end

-- libass ignores \clip on these overlay events, so the side zones are covered with the lens colour
-- after the marquee is drawn: the scroll disappears cleanly under the fixed clock and date.
function F.zone_mask(m)
  local g = F.tk_geom(m)
  local z = F.zone_cols(m)
  local y0, y1 = F.Y(g.y0) + 1, F.Y(g.y1) - 1
  local t = {}
  local function r(xa, xb)
    local a1, b1 = F.X(xa), F.X(xb)
    t[#t + 1] = string.format("m %.1f %.1f l %.1f %.1f %.1f %.1f %.1f %.1f", a1, y0, b1, y0, b1, y1, a1, y1)
  end
  r(g.x0 - 3, z.mx0 - 1 * g.p)
  r(z.mx1 + 1 * g.p, g.x1 + 3)
  F.P(string.format("{\\an7\\pos(0,0)\\bord0\\shad0\\1c&H020302&\\1a&H00&\\p1}%s{\\p0}", table.concat(t, " ")))
end

function F.tk_emit(m, v)
  if not Z.ticker then return end
  Z.tk_mq = true
  F.mq_emit(m, v)
  F.zone_mask(m)
  F.fixed_emit(m)
end

function F.tk_emit_title(m, v)
  local g = F.tk_geom(m)
  local held, rl = Z.roll_from, Z.roll
  local d = F.tk_drawing(m, v.title_raw or v.title or "")
  local s = Z.s or 1
  local c1, c2 = math.floor(F.X(g.x0) + 0.5), math.floor(F.Y(g.y0) + 1.5)
  local c3, c4 = math.floor(F.X(g.x1) + 0.5), math.floor(F.Y(g.y1) - 0.5)
  local function ev(path, dx, x0, x1, color, alpha, blur)
    local bl = ""
    if blur > 0 then bl = string.format("\\blur%.2f", blur * s) end
    F.P(string.format("{\\an7\\pos(%s,0)\\clip(%d,%d,%d,%d)\\bord0\\shad0\\1c&H%s&\\1a&H%02X&%s\\p1}%s{\\p0}",
      type(dx) == "string" and dx or tostring(dx), x0, c2, x1, c4, color, alpha, bl, path))
  end
  local function draw(dd, pos, x0, x1)
    if not dd or not dd.path or dd.path == "" or x1 <= x0 then return end
    local dx
    if Z.tk_mq and not dd.fits then
      -- smooth marquee: slide by fractions of a dot (screen-pixel steps), never whole-column hops
      local off = (pos or 0) % dd.period
      dx = string.format("%.2f", -off * g.p * s)
    else
      local off = dd.fits and 0 or (math.floor(pos or 0) % dd.period)
      dx = -math.floor(off * g.p * s + 0.5)
    end
    if (Z.blur or 0) > 0 and not Z.noblur then ev(dd.path, dx, x0, x1, Z.VF, Z.balpha or 0x30, Z.blur) end
    ev(dd.path, dx, x0, x1, Z.VF, 0, 0)
  end
  if held and held.tk then
    draw(held.tk, held.tkpos, c1, c3)   -- old title waits for the new file
    return
  end
  local p = (rl and rl.tk and rl.tk ~= d) and F.roll_p(0, WIPE_D) or 1
  if p >= 1 then
    draw(d, Z.tk_pos, c1, c3)
    return
  end
  -- 1.4.0: the new title wipes in from the left behind a one-dot bright edge
  local wx = math.floor(c1 + (c3 - c1) * p + 0.5)
  draw(d, Z.tk_pos, c1, wx)
  draw(rl.tk, rl.tkpos, wx, c3)
  local e0, e1 = wx - math.max(1, math.floor(g.d * s + 0.5)), wx
  F.P(string.format("{\\an7\\pos(0,0)\\bord0\\shad0\\1c&H%s&\\1a&H00&\\p1}m %d %d l %d %d %d %d %d %d{\\p0}",
    Z.VF, e0, c2, e1, c2, e1, c4, e0, c4))
end

function F.tk_sig(m, v)
  if not Z.ticker then return "off" end
  Z.tk_mq = true
  local d = F.mq_drawing(m, v)
  local off = (Z.tk_pos or 0) % d.period
  return string.format("%s:%.2f:%d:%d:%s:%s", Z.mq_key or "", off, Z.sw or 0, Z.fs and 1 or 0, F.fixed_sig(), (Z.roll or Z.roll_from) and "R" or "-")
end

function F.tk_advance()
  if not Z.ticker or Z.paused then Z.tk_last = nil; return end
  local now = mp.get_time()
  if Z.tk_last then
    Z.tk_pos = (Z.tk_pos or 0) + math.min(now - Z.tk_last, 0.25) * (Z.tk_cps or 14)
    Z.ik_pos = (Z.ik_pos or 0) + math.min(now - Z.tk_last, 0.25) * 10
  end
  Z.tk_last = now
end

-- ---- telltale bank (HOLD / MUTE / LIVE), lamp layer ------------------------------
local function ring(b, cx, cy, r0, r1, n)
  for i = 0, n - 1 do
    local a0, a1 = i / n * 2 * math.pi, (i + 1) / n * 2 * math.pi
    F.bpoly(b, cx + r0 * math.cos(a0), cy + r0 * math.sin(a0), cx + r1 * math.cos(a0), cy + r1 * math.sin(a0),
      cx + r1 * math.cos(a1), cy + r1 * math.sin(a1), cx + r0 * math.cos(a1), cy + r0 * math.sin(a1))
  end
end
local function disc(b, cx, cy, r, n)
  local pts = {}
  for i = 0, n - 1 do
    local a = i / n * 2 * math.pi
    pts[#pts + 1] = cx + r * math.cos(a); pts[#pts + 1] = cy + r * math.sin(a)
  end
  F.bflat(b, pts)
end

function F.icon_hold(b, cx, cy, s)   -- ISO parking-brake: circle, !, two side arcs
  ring(b, cx, cy, s * 0.34, s * 0.48, 18)
  F.brect(b, cx - s * 0.045, cy - s * 0.22, cx + s * 0.045, cy + s * 0.05)
  disc(b, cx, cy + s * 0.16, s * 0.05, 8)
  arc(b, cx, cy, s * 0.66, math.pi * 0.65, math.pi * 1.35, s * 0.08, 7)
  arc(b, cx, cy, s * 0.66, -math.pi * 0.35, math.pi * 0.35, s * 0.08, 7)
end
function F.icon_mute(b, cx, cy, s)   -- speaker with slash
  F.brect(b, cx - s * 0.42, cy - s * 0.13, cx - s * 0.22, cy + s * 0.13)
  F.bpoly(b, cx - s * 0.22, cy - s * 0.13, cx + s * 0.02, cy - s * 0.36, cx + s * 0.02, cy + s * 0.36, cx - s * 0.22, cy + s * 0.13)
  F.bline_thick(b, cx + s * 0.16, cy - s * 0.12, cx + s * 0.34, cy + s * 0.12, s * 0.07)
  F.bline_thick(b, cx + s * 0.34, cy - s * 0.12, cx + s * 0.16, cy + s * 0.12, s * 0.07)
  F.bline_thick(b, cx - s * 0.46, cy + s * 0.40, cx + s * 0.42, cy - s * 0.40, s * 0.08)
end
function F.icon_live(b, cx, cy, s)   -- broadcast dot with ring (on air)
  disc(b, cx, cy, s * 0.17, 12)
  ring(b, cx, cy, s * 0.30, s * 0.37, 16)
  ring(b, cx, cy, s * 0.46, s * 0.52, 20)
end

function F.icon_help(b, cx, cy, s)   -- ring with a question mark (HELP)
  ring(b, cx, cy, s * 0.37, s * 0.50, 20)
  arc(b, cx, cy - s * 0.09, s * 0.15, math.pi * 1.05, math.pi * 2.45, s * 0.095, 10)
  F.bline_thick(b, cx + s * 0.1, cy + s * 0.02, cx, cy + s * 0.10, s * 0.095)
  F.brect(b, cx - s * 0.047, cy + s * 0.08, cx + s * 0.047, cy + s * 0.14)
  disc(b, cx, cy + s * 0.24, s * 0.058, 8)
end

function F.bank_state()
  local hold = Z.paused and not Z.demo
  local mute = Z.demo_mute or (not Z.demo and mp.get_property_bool("mute") and true or false)
  local live = Z.demo_live or (not Z.demo and Z.is_live_now and true or false)
  return hold, mute, live
end

function F.lamp_draw(m, v)
  local hold, mute, live = v.hold, v.mu, v.live and true or false
  local bk = F.bank_geom(m)
  local items = {
    hold = { "hold", "HOLD", hold, Z.RD, F.icon_hold, Z.pulse },
    mute = { "mute", "MUTE", mute, Z.AM, F.icon_mute, true },
    live = { "live", "ON AIR", live, Z.RD, F.icon_live, Z.pulse },
    help = { "help", "HELP", false, Z.AM, F.icon_help, false },
  }
  for i = 1, #bk.cells do
    local it = items[bk.cells[i].id]
    local x = bk.cells[i].x
    local y = bk.y
    local on = it[3]
    local bright = on and it[6]
    -- 1.4.2: MUTE, HOLD and HELP are buttons. Idle = lit amber outline + ink (not dead grey); hover = full amber with
    -- a bloom; active = the existing solid lamp (HELP is active while the help panel is open). ON AIR is not a button.
    local btn = it[1] ~= "live"
    if it[1] == "help" and Z.help_open then on = true; bright = true end
    local hot = btn and not on and Z.bank_hot == it[1]
    if Z.v131 then
      -- lit lamp tile: solid face, dark pictogram cut into it (Z31 warning lamp)
      local cc = bk.big and 6 or 4
      local plate = nb()
      F.bflat(plate, F.cham_pts(x, y, x + bk.cw, y + bk.ch, cc))
      if on then
        if bright then F.lit(plate, it[4]) else F.flat(plate, it[4], 0x70) end
      else
        F.flat(plate, hot and "10232D" or (btn and "070F15" or "050605"), 0)
      end
      local frame = nb()
      F.stroke_closed(frame, F.cham_pts(x, y, x + bk.cw, y + bk.ch, cc), hot and 1.4 or 1)
      -- 1.4.4: idle buttons sit well below a lit lamp (dim amber outline + icon); HELP idles a touch brighter
      local idle = it[1] == "help" and "22689A" or "15405F"
      local fcol = on and it[4] or (hot and Z.AM) or (btn and idle) or Z.CAPE
      if hot then F.lit(frame, fcol) else F.flat(frame, fcol, 0) end
      local ic = nb()
      local isz = bk.big and 30 or 15
      it[5](ic, x + bk.cw / 2, y + (bk.big and 24 or 12.5), isz)
      local icol = on and "0A0A06" or (hot and Z.AM) or (btn and idle) or "1E2418"
      F.flat(ic, icol, 0)
      F.atxt(x + bk.cw / 2, y + bk.ch - (bk.big and 11 or 5.5), it[2], Z.FONT_B, bk.big and 10 or 6, icol == "1E2418" and "22281A" or icol, 5, 0.6, false)
    else
      local frame = nb()
      F.stroke_closed(frame, F.cham_pts(x, y, x + bk.cw, y + bk.ch, bk.big and 5 or 3), 1)
      F.flat(frame, on and it[4] or Z.CAPE, 0)
      local plate = nb()
      F.bflat(plate, F.cham_pts(x + 1, y + 1, x + bk.cw - 1, y + bk.ch - 1, bk.big and 4 or 2))
      F.flat(plate, on and (it[4] == Z.RD and "0E122C" or "10232D") or "050605", 0)
      local ic = nb()
      local isz = bk.big and 30 or 15
      it[5](ic, x + bk.cw / 2, y + (bk.big and 24 or 12.5), isz)
      if bright then F.lit(ic, it[4]) elseif on then F.flat(ic, it[4], 0x60) else F.flat(ic, "1E2418", 0) end
      local lab = it[2]
      F.atxt(x + bk.cw / 2, y + bk.ch - (bk.big and 11 or 5.5), lab, Z.FONT_B, bk.big and 10 or 6, on and it[4] or "22281A", 5, 0.6, bright)
  end
    end
  if live and not Z.pulse then
    -- LIVE key pilot lamp blinks with the ON AIR telltale
    local sg = F.st_geom(m)
    local kx, ky = sg.gx, sg.rows[1] + sg.ky
    local cv = nb()
    F.brect(cv, kx + sg.kw / 2 - 12, ky + 3, kx + sg.kw / 2 + 12, ky + 9.5)
    F.flat(cv, "0E122C", 0)
  end
end

-- ---- retro keycap (shared by transport + status keys) ---------------------------
local TINT = {}
local function tint_of(col)
  if col == Z.VF then return "252F18" elseif col == Z.AM then return "10232D" elseif col == Z.RD then return "0E122C" end
  return Z.FACE
end

function F.rk(x, y, w, h, st, legend, sub, opt)
  opt = opt or {}
  local c = opt.c or 4
  local pressed = (st == "press")
  local col
  if st == "on" or st == "press" then col = Z.VF
  elseif st == "warn" or st == "call" then col = Z.AM
  elseif st == "alert" then col = Z.RD end
  local oy = pressed and 1.5 or 0
  if pressed then
    local b = nb()
    F.stroke_closed(b, F.cham_pts(x - 5, y - 5, x + w + 5, y + h + 5, c + 5), 1.3)
    F.flat(b, col, F.opa(80))
    b = nb()
    F.stroke_closed(b, F.cham_pts(x - 2.5, y - 2.5, x + w + 2.5, y + h + 2.5, c + 2.5), 1.3)
    F.flat(b, col, F.opa(150))
  end
  local well = nb()
  F.bflat(well, F.cham_pts(x - 2.5, y - 2.5, x + w + 2.5, y + h + 2.5, c + 2))
  F.flat(well, "020302", 0)
  local body = nb()
  F.bflat(body, F.cham_pts(x, y + oy, x + w, y + h, c))
  if pressed then
    F.lit(body, col)
  else
    F.flat(body, "2A3220", 0)       -- bevel ring
    local hi = nb()
    F.brect(hi, x + c, y, x + w - c, y + 1.5)
    F.brect(hi, x, y + c, x + 1.5, y + h - c)
    F.flat(hi, Z.FHI, 0)
    local lo = nb()
    F.brect(lo, x + c, y + h - 1.5, x + w - c, y + h)
    F.brect(lo, x + w - 1.5, y + c, x + w, y + h - c)
    F.flat(lo, "0A0C06", 0)
    local face = nb()
    F.bflat(face, F.cham_pts(x + 3, y + 3, x + w - 3, y + h - 3, math.max(1, c - 2)))
    F.flat(face, col and tint_of(col) or Z.FACE, 0)
  end
  local edge = nb()
  F.stroke_closed(edge, F.cham_pts(x, y + oy, x + w, y + h, c), pressed and 1.4 or 1.1)
  if pressed then F.lit(edge, Z.RING) elseif col then F.lit(edge, col) else F.flat(edge, Z.CAPE, 0) end
  if opt.lamp and not pressed then
    local lw = w * 0.40
    local lamp = nb()
    F.brect(lamp, x + w / 2 - lw / 2, y + 5, x + w / 2 + lw / 2, y + 7.5)
    if col then F.lit(lamp, col) else F.flat(lamp, Z.LAMPO, 0) end
  end
  local ink = pressed and Z.INKON or (col or (st == "rest" and Z.VF) or Z.DIMC)
  local lit = (not pressed) and (col ~= nil or st == "rest")
  if opt.glyph then
    local k = opt.glyph
    F.ly_reset()
    local gs = math.min(h * 0.46, w * 0.34)
    local cy = y + h / 2 + oy * 0.8
    if opt.num then
      F.glyph(k, x + w * 0.30, cy, gs * 0.9, "rkg", lit)
    else
      F.glyph(k, x + w / 2 + ((k == "play") and gs * 0.05 or 0), cy, gs, "rkg", lit)
    end
    local gb = Z.ly["rkg"]
    if gb and gb.n > 0 then
      if lit then F.lit(gb, ink) else F.flat(gb, ink, 0) end
      gb.n = 0
    end
    if opt.num then
      F.atxt(x + w * 0.62, cy, tostring(opt.num), Z.FONT_B, h * 0.40, ink, 4, 0, lit)
    end
  elseif legend then
    local ly = opt.ly or (sub and (y + h * 0.46 + oy) or (y + h * 0.58 + oy))
    F.atxt(x + w / 2, ly, legend, Z.FONT_B, opt.fs or math.max(8, math.min(11, h * 0.26)), ink, 5, 0.7, lit)
    if sub then
      F.atxt(x + w / 2, y + h - 6.5 + oy, sub, Z.FONT_M, 5.6, pressed and Z.INKON or (col and col or Z.VFD), 5, 0.4, false)
    end
  end
end

-- ---- model additions -------------------------------------------------------------
local view_a = F.view
function F.view()
  local v = view_a()
  if not Z.v13 then return v end
  local dur = mp.get_property_number("duration") or 0
  -- title for the ticker
  local raw
  if os.getenv("OMARAPTOR_SANDBOX") == "1" and os.getenv("OMARAPTOR_ZX_TITLE") then
    raw = os.getenv("OMARAPTOR_ZX_TITLE")
  elseif Z.demo then
    raw = "DEMO CLIP 01  //  SYNTH LOOP"
  else
    raw = mp.get_property("media-title") or ""
    if raw == "" then raw = mp.get_property("filename") or "" end
  end
  v.title_raw = raw
  v.title = Z.tline and raw:sub(1, 60) or ""
  -- muted: ghost the meters at a faint level and keep the real volume visible in amber
  if v.mu then
    v.bands = F.duck_copy(Z.frozen and Z.fz_bands or (Z.demo and Z.demo_bands or Z.bands) or Z.zero28, 0.16)
    v.peaks = F.duck_copy(v.peaks or Z.zero28, 0.16)
    v.level, v.lpeak, v.l, v.r = 0.06, nil, 0.06, 0.06
    local pv = Z.demo and 80 or (mp.get_property_number("volume") or 0)
    v.vol_f = math.max(0, math.min(1, pv / 100))
    v.vol_s, v.vol_col, v.vol_gh = F.vol3(pv), Z.AM, Z.MGH
    if Z.sysvol_tower and not Z.demo then
      local sv, smu = F.sysvol_now()
      if smu then
        v.sys_f = math.max(0, math.min(1, sv / 100))
        v.sys_s, v.sys_col, v.sys_gh = F.vol3(sv), Z.AM, Z.MGH
      end
    end
  end
  -- never jump: keep the last good position while mpv has no time-pos (seeking, buffering)
  if not Z.demo then
    local path = mp.get_property("path") or ""
    if Z.pos_path ~= path then Z.pos_path = path; Z.pos_last = 0 end
    local pos = mp.get_property_number("time-pos")
    if pos then Z.pos_last = pos else pos = Z.pos_last or 0 end
    local prog = (dur > 0) and math.max(0, math.min(1, pos / dur)) or 0
    local drag = Z.drag and (Z.drag.drag == "seek" or Z.drag.drag == "rem")
    if (drag or (Z.seek_hold and mp.get_time() < Z.seek_hold)) and Z.seek_disp then
      prog = Z.seek_disp
      pos = prog * dur
    end
    v.prog = prog
    if not v.live and dur > 0 then
      v.elp = F.mmss(pos)
      v.rem = "-" .. F.mmss(math.max(0, dur - pos))
      v.ofline = "OF " .. F.mmss(dur)
    end
  end
  v.dur = dur
  v.rem_f = v.live and 0 or (1 - v.prog)
  if Z.v131 then
    -- lamp conditions for the fuel-style gauges (all cheap property reads, only used on repaint)
    local sp = Z.demo and 1 or (mp.get_property_number("speed") or 1)
    v.spd_on = math.abs(sp - 1) > 0.01
    v.buf_low = (not Z.demo) and (not v.live) and v.playing and (v.buf_f or 1) < 0.07
      and mp.get_property_bool("demuxer-via-network") == true
    v.rem_low = (not v.live) and dur > 0 and (v.rem_f or 1) < 0.10
  end
  v.hold = Z.paused and not Z.demo
  if Z.gmode ~= "system" then v.mus, v.mpk, v.mrd = F.mus_view(v) end
  return v
end

-- ---- geometry for the 1.3.0 regions ----------------------------------------------
function F.prog_geom(m)
  if Z.v131 then
    -- slim flat digital meter: 96 uniform segments, last ~8% is the red zone
    return { x = m.sx0, y = m.hy0 + 12, w = m.sw, h = 14, n = 96, gap = 1.2, rz = 88 }
  end
  return { x = m.sx0, y = m.hy0 + 14, w = m.sw, h = 40, n = 60, gap = 3 }
end
-- ---- 1.3.1 tach sweep (Z31 tach: ~40 thin bars rising along a curve, red zone at the end) ---
function F.tach_geom(m)
  local p = F.prog_geom(m)
  local n = 40
  local pitch = p.w / n
  return { x = p.x, w = p.w, n = n, pitch = pitch, bw = 12, base = m.hy0 + 60, hmin = 10, hmax = 51,
    rz = 34, nums = 8 }
end
function F.tach_h(g, i)
  -- Z31 S-curve: low and gentle through the first 25%, steep 25-70%, nearly level after
  local t = i / (g.n - 1)
  local s
  if t < 0.25 then
    local u = t / 0.25
    s = 0.12 * (u * u * (3 - 2 * u))
  elseif t < 0.70 then
    local u = (t - 0.25) / 0.45
    local e = u * u * u * (u * (u * 6 - 15) + 10)
    s = 0.12 + 0.82 * e
  else
    local u = (t - 0.70) / 0.30
    s = 0.94 + 0.06 * (u * u * (3 - 2 * u))
  end
  return g.hmin + (g.hmax - g.hmin) * s
end
function F.tach_rect(key, g, i)
  local xc = g.x + (i + 0.5) * g.pitch
  local h = F.tach_h(g, i)
  F.ly_rect(key, xc - g.bw / 2, g.base - h, xc + g.bw / 2, g.base)
end

function F.tach_chrome(m)
  local g = F.tach_geom(m)
  for i = 0, g.n - 1 do
    F.tach_rect(i >= g.rz and "rgh" or "gh", g, i)
  end
  -- baseline rule and ticks: a long tick at each numeral, short every fifth bar
  F.ly_rect("lab", g.x, g.base + 3, g.x + g.w, g.base + 3.8)
  for k = 0, g.nums - 1 do
    local tx = g.x + g.w * k / (g.nums - 1)
    if k == g.nums - 1 then tx = g.x + g.w - 0.9 end
    F.ly_rect(k >= 6 and "rd" or "lab", tx, g.base + 3, tx + 1.1, g.base + 9)
  end
  for i = 5, g.n - 1, 5 do
    local tx = g.x + i * g.pitch
    F.ly_rect("lab", tx, g.base + 3, tx + 0.8, g.base + 6)
  end
  F.ly_flush(false)
  F.ly_emit("rgh", "12123A", 0, false)
  -- thin red-orange envelope curve over the bar tops, red angled hash marks in the redline zone
  local env = nb()
  local px, py
  for i = 0, g.n - 1 do
    local xc = g.x + (i + 0.5) * g.pitch
    local y = g.base - F.tach_h(g, i) - 3
    if px and i < g.rz then F.bline_thick(env, px, py, xc, y, 1.2) end
    px, py = xc, y
  end
  F.flat(env, "B4DC6A", 0x20)
  local red = nb()
  px, py = nil, nil
  for i = g.rz - 1, g.n - 1 do
    local xc = g.x + (i + 0.5) * g.pitch
    local y = g.base - F.tach_h(g, i) - 3
    if px then F.bline_thick(red, px, py, xc, y, 1.4) end
    px, py = xc, y
    if i >= g.rz then F.bline_thick(red, xc - 3, y - 0.5, xc + 2, y - 4, 1.4) end
  end
  F.flat(red, Z.RD, 0x10)
end

function F.tach_live(m, v)
  local g = F.tach_geom(m)
  if v.live then
    for i = g.rz, g.n - 1 do F.tach_rect("rd", g, i) end
    return
  end
  local lit = F.bar_count(v.prog, g.n)
  for i = 0, g.n - 1 do
    if i < lit - 1 then F.tach_rect(i >= g.rz and "rd" or "vf", g, i)
    elseif i == lit - 1 then F.tach_rect("pk", g, i) end
  end
  -- slightly whiter core down each lit bar
  F.ly_flush(F.meter_glow())
  for i = 0, lit - 2 do
    local xc = g.x + (i + 0.5) * g.pitch
    F.ly_rect("core", xc - 1.5, g.base - F.tach_h(g, i) + 1, xc + 1.5, g.base - 0.5)
  end
  F.ly_emit("core", "E6FFD0", 0x38, false)
end

function F.tach_labels(m, v)
  local g = F.tach_geom(m)
  local y = g.base + 16
  if v.live then
    F.atxt(g.x + g.w / 2, y, "ON AIR  //  LIVE STREAM  //  NO END", Z.FONT_B, 8.5, Z.RD, 5, 2, true)
    return
  end
  for k = 0, g.nums - 1 do
    local t = (v.dur or 0) > 0 and F.mmss((v.dur or 0) * k / (g.nums - 1)) or (k == 0 and "00:00" or "--:--")
    local tx = g.x + g.w * k / (g.nums - 1)
    local an = (k == 0) and 4 or ((k == g.nums - 1) and 6 or 5)
    F.atxt(tx, y, t, Z.FONT_M, 8.2, k >= 6 and Z.RD or "C8CCC8", an, 0, false)
  end
end

function F.prog_chrome_f(m)
  local p = F.prog_geom(m)
  F.a_plate(p.x - 8, p.y - 7, p.x + p.w + 8, p.y + p.h + 7, 3, "050604", 255, Z.bg_on and Z.WEDGE or Z.EDG, 0.9)
  local pitch = (p.w - p.gap * (p.n - 1)) / p.n + p.gap
  local sw = pitch - p.gap
  F.ly_reset()
  for i = 0, p.n - 1 do
    local xx = p.x + i * pitch
    F.ly_rect(i >= p.rz and "rgh" or "gh", xx, p.y, xx + sw, p.y + p.h)
  end
  F.ly_flush(false)
  F.ly_emit("rgh", "12123A", 0, false)
  -- jade speed-dots under the window at the time marks
  local dots = { n = 0 }
  for k = 0, 4 do
    local tx = p.x + p.w * k / 4
    F.brect(dots, tx - 1.3, p.y + p.h + 11, tx + 1.3, p.y + p.h + 13.6)
  end
  F.flat(dots, Z.VF, 0)
end

function F.prog_live_f(m, v)
  local p = F.prog_geom(m)
  local pitch = (p.w - p.gap * (p.n - 1)) / p.n + p.gap
  local sw = pitch - p.gap
  if v.live then
    for i = p.rz, p.n - 1 do
      local xx = p.x + i * pitch
      F.ly_rect("rd", xx, p.y, xx + sw, p.y + p.h)
    end
    F.ly_flush(F.meter_glow())
    return
  end
  local lit = F.bar_count(v.prog, p.n)
  for i = 0, p.n - 1 do
    local xx = p.x + i * pitch
    if i < lit - 1 then
      F.ly_rect(i >= p.rz and "rd" or "vf", xx, p.y, xx + sw, p.y + p.h)
    elseif i == lit - 1 then
      F.ly_rect("pk", xx, p.y, xx + sw, p.y + p.h)
    end
  end
  F.ly_flush(F.meter_glow())
end

function F.prog_labels_f(m, v)
  local p = F.prog_geom(m)
  if v.live then
    F.atxt(p.x + p.w / 2, p.y + p.h + 20, "ON AIR  //  LIVE STREAM  //  NO END", Z.FONT_B, 9, Z.RD, 5, 1.6, true)
    return
  end
  for k = 0, 4 do
    local tm = (v.dur or 0) > 0 and F.mmss((v.dur or 0) * k / 4) or (k == 0 and "00:00" or "--:--")
    local tx = p.x + p.w * k / 4
    local an = (k == 0) and 4 or ((k == 4) and 6 or 5)
    F.atxt(tx, p.y + p.h + 22, tm, Z.FONT_B, 9.5, (k >= 4) and Z.RD or (Z.bg_on and Z.LAB or "C8CCC8"), an, 0.2, false)
  end
end

function F.sig_geom(m)
  local sx, sy, sw, sh = m.bx + 16, m.by + 14, 284, 214
  return { sx = sx, sy = sy, sw = sw, sh = sh, x = sx + 12, y = sy + 30, w = sw - 24, h = 150 }
end
function F.st_geom(m)
  if Z.win_left then
    return { gx = m.cx0 + 11, rows = { m.cy0 + 36, m.cy0 + 122 }, kw = 51, kh = 48, gp = 5, ky = 14 }
  end
  return { gx = m.cx0 + 11, rows = { m.cy0 + 24, m.cy0 + 80, m.cy0 + 136 }, kw = 51, kh = 42, gp = 5, ky = 10 }
end

function F.win_keys_geom(m)
  local s = F.sig_geom(m)
  local kh, gp, pad = 34, 4, 8
  local kw = (s.sw - pad * 2 - gp * 3) / 4
  return { x0 = s.sx + pad, y = s.sy + s.sh - pad - kh, kw = kw, kh = kh, gp = gp }
end
function F.buf_geom(m)
  local x, y = m.bx + 1154, m.by + 14
  return { x = x, y = y, w = 60, h = 214, cx = x + 30, cy = y + 100, r = 23 }
end

local function ring_ticks(b, cx, cy, r, n, count, rl, tw)
  for i = 0, n - 1 do
    if count == nil or i < count then
      local a = (i / n) * 2 * math.pi - math.pi / 2
      local ca, sa = math.cos(a), math.sin(a)
      local x0, y0 = cx + (r - rl) * ca, cy + (r - rl) * sa
      local x1, y1 = cx + r * ca, cy + r * sa
      local nx, ny = -sa * tw / 2, ca * tw / 2
      F.bpoly(b, x0 + nx, y0 + ny, x1 + nx, y1 + ny, x1 - nx, y1 - ny, x0 - nx, y0 - ny)
    end
  end
end

function F.spec_b(x, y, w, h, bands, pk, ghosts)
  local n = #bands
  local pitch = w / n
  local bw = pitch - 1.3
  local seg, gap = 2.9, 1.1
  local step = seg + gap
  local nseg = math.max(2, math.floor(h / step))
  local zones = { { 0.62, "vf" }, { 0.82, "am" }, { 1, "rd" } }
  for i = 1, n do
    local xx = x + (i - 1) * pitch + 0.65
    local lit_n = F.pyround((bands[i] or 0) * nseg)
    local pk_n = pk and math.min(nseg - 1, F.pyround((pk[i] or 0) * nseg)) or nil
    for s = 0, nseg - 1 do
      local yy = y + h - (s + 1) * step + gap
      if s < lit_n then F.ly_rect(F.zone_name((s + 0.5) / nseg, zones), xx, yy, xx + bw, yy + seg)
      elseif ghosts then F.ly_rect("gh", xx, yy, xx + bw, yy + seg) end
      if pk_n and s == pk_n and pk_n >= lit_n then
        F.ly_rect("pk", xx, yy + seg * 0.45, xx + bw, yy + seg)
      end
    end
  end
  return nseg
end

local FREQ = { { 1, "40" }, { 6, "120" }, { 11, "400" }, { 16, "1K" }, { 21, "4K" }, { 27, "12K" } }


local SIGMARK = { { 1, "40" }, { 6, "120" }, { 11, "400" }, { 16, "1K" }, { 21, "4K" }, { 27, "12K" } }

function F.sig_rebin(bands, n)
  local src = bands or Z.zero28
  local sn = #src
  if sn == n then return src end
  local out = {}
  if sn < 1 then
    for i = 1, n do out[i] = 0 end
    return out
  end
  if n < 2 then
    out[1] = src[1] or 0
    return out
  end
  for i = 0, n - 1 do
    local pos = i / (n - 1) * (sn - 1)
    local j = math.floor(pos)
    local f = pos - j
    local a = src[j + 1] or 0
    local b = src[math.min(j + 2, sn)] or a
    out[i + 1] = a + (b - a) * f
  end
  return out
end

function F.sig_tach_geom(m)
  local s = F.sig_geom(m)
  local left, top = 20, 8
  local botm = Z.win_left and 70 or 26
  local wx, wy = s.sx + 6 + left, s.sy + top
  local ww, wh = s.sw - 12 - left, s.sh - top - botm
  local n = 40
  local pad = 8
  local x, w = wx + pad, ww - pad * 2
  local base = wy + wh - 6
  local harea = base - (wy + 6)
  return {
    sx = s.sx, sy = s.sy, sw = s.sw, sh = s.sh,
    wx = wx, wy = wy, ww = ww, wh = wh, labx = s.sx + 12,
    x = x, w = w, base = base, n = n,
    pitch = w / n, bw = (w / n) * 0.62,
    hmin = harea * 0.18, hmax = harea * 0.91,
    rz = 34, nseg = 18,
  }
end

function F.sig_tach_rect(key, g, i, h)
  h = h or F.tach_h(g, i)
  if h <= 0.5 then return end
  local xc = g.x + (i + 0.5) * g.pitch
  F.ly_rect(key, xc - g.bw / 2, g.base - h, xc + g.bw / 2, g.base)
end

function F.sig_tach_chrome(m)
  local g = F.sig_tach_geom(m)
  F.a_plate(g.wx, g.wy, g.wx + g.ww, g.wy + g.wh, 4, "050604", 255, Z.bg_on and Z.WEDGE or Z.EDG, 0.9)
  F.ly_reset()
  for i = 0, g.n - 1 do
    F.sig_tach_rect(i >= g.rz and "rgh" or "gh", g, i)
  end
  F.ly_rect("lab", g.x, g.base + 2, g.x + g.w, g.base + 2.8)
  for i = 1, #SIGMARK do
    local px = g.x + (SIGMARK[i][1] - 0.5) / 28 * g.w
    F.ly_rect(i >= 5 and "rd" or "lab", px, g.base + 2, px + 0.9, g.base + 6)
  end
  F.ly_flush(false)
  F.ly_emit("rgh", "12123A", 0, false)
  local env = { n = 0 }
  local px, py
  for i = 0, g.n - 1 do
    local xc = g.x + (i + 0.5) * g.pitch
    local y = g.base - F.tach_h(g, i) - 3
    if px and i < g.rz then F.bline_thick(env, px, py, xc, y, 1.2) end
    px, py = xc, y
  end
  F.flat(env, "B4DC6A", 0x20)
  local red = { n = 0 }
  px, py = nil, nil
  for i = g.rz - 1, g.n - 1 do
    local xc = g.x + (i + 0.5) * g.pitch
    local y = g.base - F.tach_h(g, i) - 3
    if px then F.bline_thick(red, px, py, xc, y, 1.4) end
    px, py = xc, y
  end
  F.flat(red, Z.RD, 0x10)
  -- SIGNAL face-print, stacked to the left of the window like the Z31 TACH label
  local lab, lh = "SIGNAL", 13
  local ty = g.wy + g.wh / 2 - (#lab * lh) / 2 + 5
  for i = 1, #lab do
    F.atxt(g.labx, ty + (i - 1) * lh, lab:sub(i, i), Z.FONT_B, 9.5, Z.LAB, 5, 0.4, false)
  end
  for i = 1, #SIGMARK do
    local mx = g.x + (SIGMARK[i][1] - 0.5) / 28 * g.w
    local col = (i >= 5) and Z.RD or (Z.bg_on and Z.LAB or "C8CCC8")
    F.atxt(mx, g.wy + g.wh + 16, SIGMARK[i][2], Z.FONT_B, 8.5, col, 5, 0.2, false)
  end
  F.atxt(g.wx + g.ww - 6, g.wy + 10, "x Hz", Z.FONT_B, 8, Z.LAB, 6, 0.4, false)
end

function F.sig_tach_live(m, v)
  local g = F.sig_tach_geom(m)
  local bands = F.sig_rebin(v.bands or Z.zero28, g.n)
  for i = 0, g.n - 1 do
    local lit = F.pyround((bands[i + 1] or 0) * g.nseg)
    if lit > 0 then
      F.sig_tach_rect(i >= g.rz and "rd" or "vf", g, i, F.tach_h(g, i) * lit / g.nseg)
    end
  end
  F.ly_flush(F.meter_glow() and not v.mu)
  for i = 0, g.n - 1 do
    local lit = F.pyround((bands[i + 1] or 0) * g.nseg)
    if lit > 1 then
      local h = F.tach_h(g, i) * lit / g.nseg
      local xc = g.x + (i + 0.5) * g.pitch
      F.ly_rect("core", xc - 1.0, g.base - h + 1, xc + 1.0, g.base - 0.5)
    end
  end
  F.ly_emit("core", "E6FFD0", 0x38, false)
end


function F.status_groups()
  local g = {
    { "PLAYBACK", { "live", "mute", "loop", "auto" } },
    { "VIEW", { "hud", "pin", "nite", "cc" } },
  }
  if not Z.win_left then
    g[#g + 1] = { "WINDOW", { "smaller", "larger", "fs", "helpcap" } }
  end
  return g
end

function F.window_ids()
  return { "smaller", "larger", "fs", "helpcap" }
end
local SUBL = { live = "STREAM", mute = "SOUND", loop = "REPEAT", auto = "AUTO-HIDE", hud = "DASH", pin = "STAY ON",
  nite = "DIM", cc = "SUBS", smaller = "SMALLER", larger = "BIGGER", fs = "FULL", helpcap = "KEYS" }
local LEGL = { live = "LIVE", mute = "MUTE", loop = "RPT", auto = "AUTO", hud = "HUD", pin = "PIN", nite = "NIGHT",
  cc = "CC", smaller = "SIZE-", larger = "SIZE+", fs = "FS", helpcap = "HELP" }

-- F-22 fullscreen instruments, in screen pixels. Same arithmetic as omaraptor-hud.lua
-- layout() for style f22, size 1, eq on, light off. Tapes exist only while fullscreen.
function F.f22_geom(w, h, fs)
  w, h = math.floor(tonumber(w) or 0), math.floor(tonumber(h) or 0)
  if w < 64 or h < 64 then return nil end
  local size = 1
  local u = math.floor(math.max(20, math.min(38, h * 0.075)) * size + 0.5)
  if fs then u = math.floor(math.max(38, math.min(88, h * 0.042)) * size + 0.5) end
  local fsz = math.max(10, math.floor(u * 0.48 + 0.5))
  local bottom = math.max(20, math.floor(h * (fs and 0.055 or 0.04)))
  local side = math.max(20, math.floor(w * (fs and 0.045 or 0.03)))
  local cs_row = math.floor(u * 0.9)
  local cs = cs_row
  if fs then cs = math.max(22, math.floor(u * 0.72)) end
  local cy_off = fs and math.floor((cs_row - cs) / 2) or 0
  local out = {
    help = { x = w - side - cs, y = bottom + cy_off, w = cs, h = cs },
    u = u, fs = fsz,
  }
  if not fs then return out end
  local P = math.floor(u * 1.75)
  local pad = math.floor(u * 0.45)
  local by = h - bottom - pad - P
  local sy = by - math.floor(u * 0.55) - math.floor(fsz * 1.2)
  local top = sy - pad - math.floor(u * 0.15) - math.floor(fsz * 2.0)
  local nav_dy = bottom + cs_row + math.floor(fsz * 0.85)
  local tw = math.floor(math.min(w * 0.42, u * 16))
  local hy = nav_dy + math.floor(fsz * 0.9)
  local htape = { x = math.floor((w - tw) / 2), y = hy, w = tw, h = math.floor(u * 1.25) }
  local ty0 = htape.y + htape.h + u
  local ty1 = top - u
  local tw2 = math.floor(u * 0.9)
  out.htape = htape
  if ty1 - ty0 > u * 4 then
    out.vtape = { x = side + math.floor(u * 0.2), y = ty0, w = tw2, h = ty1 - ty0 }
    out.ttape = { x = w - side - math.floor(u * 0.2) - tw2, y = ty0, w = tw2, h = ty1 - ty0 }
  end
  return out
end

function F.at_screen(fn)
  local s, ox, oy, pt = Z.s, Z.ox, Z.oy, Z.port
  Z.s, Z.ox, Z.oy, Z.port = 1, 0, 0, false
  fn()
  Z.s, Z.ox, Z.oy, Z.port = s, ox, oy, pt
end

function F.screen_box(r, id, drag)
  local b = F.box(r.x, r.y, r.w, r.h, id, drag)
  b.screen = true
  return b
end

-- Fixed boxes inside the hero, above the transport keys. Ghost widths, so the
-- chrome cache does not move when the time string gains an hour digit.
function F.cluster_geom(m)
  local x0, x1 = m.hx0 + 14, m.hx1 - 14
  local y0, y1 = m.hy0 + 58, m.hy0 + 162
  local span, tall = x1 - x0, y1 - y0
  if (Z.glayout or "A") == "B" then
    local dh, gap = 42, 6
    local half = (span - gap) / 2
    return {
      kind = "B",
      el = { x = x0, y = y0, w = half, h = dh },
      rm = { x = x0 + half + gap, y = y0, w = half, h = dh },
      gx = x0, gy = y0 + dh + 4, gw = span, gh = y1 - (y0 + dh + 4),
    }
  end
  local pair, gap = math.floor(span * 0.42), 8
  local dw = (pair - gap) / 2
  return {
    kind = "A",
    el = { x = x0, y = y0, w = dw, h = tall },
    rm = { x = x0 + dw + gap, y = y0, w = dw, h = tall },
    gx = x0 + pair + 10, gy = y0, gw = x1 - (x0 + pair + 10), gh = tall,
  }
end

-- 1.4.0: on a track change each changed digit rolls up like an odometer, right to left.
function F.box_digits(box, text, col, gcol, from)
  if not text or text == "" or not box then return end
  local pad, lab = 8, 16
  local x, y = box.x + pad, box.y + lab
  local w, h = box.w - pad * 2, box.h - lab - 8
  if h < 12 then y, h = box.y + 4, box.h - 8 end
  if w < 8 then return end
  local ghost = F.ghost(text)
  if text:sub(1, 1) == "-" and ghost:sub(1, 1) ~= "-" then ghost = "-" .. ghost end
  local hh = math.floor(h)
  while hh > 11 and F.a_dig_w(ghost, hh) > w do hh = hh - 1 end
  local dw = F.a_dig_w(text, hh)
  local x0, y0 = x + (w - dw) / 2, y + (h - hh) / 2
  if not from or from == "" or from == text or not Z.roll then
    F.a_digits(x0, y0, hh, text, col, gcol, 0.08)
    return
  end
  local n = #text
  local a = from
  if #a < n then a = string.rep(" ", n - #a) .. a elseif #a > n then a = a:sub(#a - n + 1) end
  local static, rolls = {}, {}
  for i = 1, n do
    local ch, ca = text:sub(i, i), a:sub(i, i)
    if ch ~= ca and ch:match("%d") and (ca:match("%d") or ca == " ") then
      static[i] = " "
      rolls[#rolls + 1] = i
    else
      static[i] = ch
    end
  end
  -- unlit ghosts and unchanged digits stay put; rolling slots are blank here
  F.a_digits(x0, y0, hh, table.concat(static), col, gcol, 0.08)
  local cw, xs, cx = hh * 0.52, {}, x0
  for i = 1, n do
    xs[i] = cx
    local ch = text:sub(i, i)
    cx = cx + ((ch == ":" or ch == ".") and hh * 0.30 or (cw + hh * 0.16))
  end
  local lift = hh * 1.12
  for _, i in ipairs(rolls) do
    local p = F.roll_p((n - i) * ROLL_S, ROLL_D)
    local px = xs[i]
    Z.dclip = F.clip(px - 1, y0, px + cw + hh * 0.08 + 1, y0 + hh)
    if p < 1 then F.a_digits(px, y0 - p * lift, hh, a:sub(i, i), col, nil, 0.08) end
    if p > 0 then F.a_digits(px, y0 + (1 - p) * lift, hh, text:sub(i, i), col, nil, 0.08) end
    Z.dclip = nil
  end
end

function F.roll_p(delay, dur)
  local r = Z.roll
  if not r then return 1 end
  local x = (mp.get_time() - r.t0 - delay) / dur
  if x <= 0 then return 0 elseif x >= 1 then return 1 end
  return x * x * (3 - 2 * x)
end

-- Signature piece for the slow and ticker layers; ends a finished transition.
function F.roll_sig()
  local now = mp.get_time()
  if Z.roll_from and now - Z.roll_from.t > 6 then Z.roll_from = nil end
  local r = Z.roll
  if r and now - r.t0 > ROLL_END then
    Z.roll = nil
    Z.roll_end = true
    r = nil
  end
  if r then return "r" .. math.floor((now - r.t0) * 60) end
  return Z.roll_from and "h" or ""
end

-- end-file / start-file: hold the old track's time and title. Times are only recorded while a
-- duration is known, so the unload gap (no duration, 00:00) is never what rolls away.
function F.on_start()
  if not Z.active or Z.roll_from then return end
  if not Z.last_elp or Z.last_elp == "" then return end
  Z.roll = nil
  Z.roll_from = { elp = Z.last_elp, rem = Z.last_rem or "", tk = Z.tk_cache, tkpos = Z.tk_pos or 0, t = mp.get_time() }
end

function F.on_loaded()
  local f = Z.roll_from
  if not f or not Z.active then return end
  Z.roll_from = nil
  f.t0 = mp.get_time()
  Z.roll = f
  F.retune()
  if Z.visible and not Z.painting then F.paint() end
end

function F.cluster_chrome(m)
  local c = F.cluster_geom(m)
  Z.cluster = c
  F.readout_box(c.el.x, c.el.y, c.el.x + c.el.w, c.el.y + c.el.h, "", 6, nil, "ELAPSED")
  F.readout_box(c.rm.x, c.rm.y, c.rm.x + c.rm.w, c.rm.y + c.rm.h, "", 6, nil, "REMAIN")
  if not Z.bg_on then
    F.atxt(c.el.x + 8, c.el.y + 9, "ELAPSED", Z.FONT_B, 8.5, Z.AM, 4, 1.4, false)
    F.atxt(c.rm.x + 8, c.rm.y + 9, "REMAIN", Z.FONT_B, 8.5, Z.AM, 4, 1.4, false)
  end
  F.host_group_f(m, nil, c.gx, c.gy, c.gw, c.gh, false)
end

-- Edge tapes keep F-22's rects. The drawing is the dash: chamfered plate,
-- lit/unlit segment blocks, Chakra Petch labels. No ruler ticks, no pointer flag.
function F.tape_plate(r, c)
  if not r then return end
  F.a_plate(r.x, r.y, r.x + r.w, r.y + r.h, c or 4, "090905", 236, Z.EDG, 1.1)
end

function F.tape_chrome()
  local g = Z.f22
  F.at_screen(function()
    if not (Z.fs_flag and g and g.vtape) then return end
    F.tape_plate(g.vtape, 4)
    F.tape_plate(g.ttape, 4)
    -- Screen pixels (Z.s is 1 inside at_screen). The F-22 unit already
    -- tracks screen height, so the captions stay in proportion at 1280 and 1920.
    local u = g.u or 45
    local name_fs = math.max(13, math.min(16, u * 0.34))
    if g.tape_k then name_fs = math.max(10, math.floor(name_fs * 0.8 + 0.5)) end
    local ink = Z.bg_on and Z.LAB or Z.AM
    F.atxt(g.vtape.x + g.vtape.w / 2, g.vtape.y - (name_fs * 0.55 + 6), "VOL", Z.FONT_B, name_fs, ink, 5, 0.8, false)
    F.atxt(g.ttape.x + g.ttape.w / 2, g.ttape.y - (name_fs * 0.55 + 6), "REM", Z.FONT_B, name_fs, ink, 5, 0.8, false)
    F.ly_reset()
    local px = g.tape_k and 4 or 6
    F.ghost_bars("v", g.vtape.x + px, g.vtape.y + 8, g.vtape.w - 2 * px, g.vtape.h - 16, 48, 2, true)
    F.ghost_bars("v", g.ttape.x + px, g.ttape.y + 8, g.ttape.w - 2 * px, g.ttape.h - 16, 48, 2, true)
    F.ly_flush(false)
  end)
end

function F.tape_meters(v)
  local g = Z.f22
  if not (Z.fs_flag and g and g.vtape) then return end
  F.at_screen(function()
    F.ly_reset()
    local vr = g.vtape
    local px = g.tape_k and 4 or 6
    F.vgauge_fine(vr.x + px, vr.y + 8, vr.w - 2 * px, vr.h - 16, 48, v.sys_f or 0, Z.ZN, 2)
    F.ly_flush(false)
  end)
end

-- REMAIN tape lives on the mask overlay (z=23). A sixth overlay never reached
-- the screen, and the mask is free while segments are on. One small redraw
-- per existing tick: fractional top segment, a flat chase, hundredths.
-- No new timer. VOL stays on the meter overlay and only moves with volume.
local REMDIM, CHASE, AMDIM = "94C35E", "D2FCA1", "2D86C7"
local REM_ZONE, REM_ZONE_DIM = { { 1, "vf" } }, { { 1, "remdim" } }

function F.rem_text(rem)
  rem = math.max(0, tonumber(rem) or 0)
  local i = math.floor(rem)
  local ms = math.floor((rem - i) * 1000 + 1e-4)
  if ms > 999 then ms = 999 end
  local main
  if i >= 3600 then
    main = string.format("%d:%02d:%02d", math.floor(i / 3600), math.floor(i / 60) % 60, i % 60)
  else
    main = string.format("%02d:%02d", math.floor(i / 60) % 60, i % 60)
  end
  return main .. string.format(".%03d", ms)
end

function F.rem_phase(rem)
  rem = tonumber(rem) or 0
  local f = rem - math.floor(rem)
  if f < 1e-6 then return 0 end
  return 1 - f
end

function F.rem_chase_index(slots, phase)
  if not slots or slots < 1 then return nil end
  if phase < 0 then phase = 0 end
  if phase >= 1 then phase = 0 end
  local k = math.floor(phase * slots + 1e-9)
  if k < 0 then k = 0 end
  if k >= slots then k = slots - 1 end
  return slots - 1 - k
end

function F.rem_seconds()
  if Z.demo then
    return (21 * 60) - (12 * 60 + 47), true, 21 * 60, 12 * 60 + 47
  end
  local dur = mp.get_property_number("duration") or 0
  local paused = (Z.paused or mp.get_property_bool("pause")) and true or false
  local pos = mp.get_property_number("time-pos")
  local now = mp.get_time()
  if pos then
    if Z.rem_pos ~= pos then
      Z.rem_pos = pos
      Z.rem_at = now
    end
  end
  local cur = Z.rem_pos or pos or 0
  if not paused and Z.rem_at then
    local fps = mp.get_property_number("container-fps") or 30
    local spd = mp.get_property_number("speed") or 1
    if spd < 0 then spd = 0 end
    local dt = now - Z.rem_at
    if dt < 0 then dt = 0 end
    local cap = 1 / math.max(1, fps)
    if cap < 0.20 then cap = 0.20 end
    if dt > cap then dt = cap end
    cur = cur + dt * spd
  end
  if cur < 0 then cur = 0 end
  if dur > 0 and cur > dur then cur = dur end
  local rem = (dur > 0) and (dur - cur) or 0
  if rem < 0 then rem = 0 end
  return rem, paused, dur, cur
end

function F.rem_tape_draw(v)
  local tr = Z.f22 and Z.f22.ttape
  if not tr then return end
  local rem, paused, dur = F.rem_seconds()
  local frac = (dur > 0) and (rem / dur) or 0
  if frac < 0 then frac = 0 elseif frac > 1 then frac = 1 end
  F.at_screen(function()
    F.ly_reset()
    local ipx = (Z.f22 and Z.f22.tape_k) and 4 or 6
    local x, y, w, h = tr.x + ipx, tr.y + 8, tr.w - 2 * ipx, tr.h - 16
    local n, gap = 48, 2
    F.vgauge_fine(x, y, w, h, n, frac, paused and REM_ZONE_DIM or REM_ZONE, gap)
    if not paused then
      local lit = frac * n
      local full = math.floor(lit + 1e-12)
      if full > n then full = n end
      local part = lit - full
      if full == n then part = 0 end
      local slots = full
      if part > 1e-9 and full < n then slots = full + 1 end
      local idx = F.rem_chase_index(slots, F.rem_phase(rem))
      if idx then
        local sh = (h - gap * (n - 1)) / n
        local pitch = sh + gap
        if idx < full then
          local yy = y + h - (idx + 1) * sh - idx * gap
          F.ly_rect("chase", x, yy, x + w, yy + sh)
        elseif part > 1e-9 then
          local y_bot = y + h - full * pitch
          local y_top = y_bot - sh * part
          F.ly_rect("chase", x, y_top, x + w, y_bot)
        end
      end
    end
    F.ly_flush(false)
    if paused then F.ly_emit("remdim", REMDIM, 0, false) end
    F.ly_emit("chase", CHASE, 0, false)
    if v and v.rem_low then
      local p = nb()
      F.brect(p, tr.x + tr.w / 2 - 3, tr.y + 4, tr.x + tr.w / 2 + 3, tr.y + 10)
      F.flat(p, Z.RD, 0)
    end
    local text = F.rem_text(rem)
    local ghost = (dur >= 3600) and "8:88:88.888" or "88:88.888"
    local u = (Z.f22 and Z.f22.u) or 45
    local hh = math.floor(math.max(14, math.min(16, u * 0.36)) + 0.5)
    if Z.f22 and Z.f22.tape_k then hh = math.floor(hh * 0.8 + 0.5) end
    local function slot_w(hgt)
      return hgt * 1.35 + 4 + F.a_dig_w(ghost, hgt)
    end
    local maxw = math.min((Z.sw or 1920) - 8, tr.w + 96)
    while hh > 9 and slot_w(hh) > maxw do hh = hh - 1 end
    local pw = hh * 1.35
    local dw = F.a_dig_w(text, hh)
    local gw = F.a_dig_w(ghost, hh)
    local total = pw + 4 + gw
    local x0 = tr.x + tr.w / 2 - total / 2
    if x0 < 4 then x0 = 4 end
    local sw = Z.sw or 1920
    if x0 + total > sw - 4 then x0 = sw - 4 - total end
    local y0 = tr.y + tr.h + 3
    F.a_plate(x0 - 4, y0 - 2, x0 + total + 4, y0 + hh + 3, 3, "050604", 255, Z.EDG, 1)
    local col = paused and AMDIM or Z.AM
    F.atxt(x0 + pw / 2, y0 + hh * 0.5, "T-", Z.FONT_B, hh * 0.9, col, 5, 0, false)
    F.a_digits(x0 + pw + 4 + (gw - dw) / 2, y0, hh, text, col, Z.GH, 0)
  end)
end

function F.rem_layer(v)
  if not Z.v13 then return end
  local g = Z.f22
  local show = Z.fs_flag and g and g.ttape and v and not v.live
  local sig
  if not show then
    sig = Z.segs and "off" or "gaps"
  else
    local rem, paused, dur = F.rem_seconds()
    sig = string.format("%s:%d:%d:%d:%d%s", paused and "p" or "g",
      math.floor(rem * 1000 + 0.5), math.floor(dur or 0), Z.sw or 0, Z.sh or 0,
      (v.rem_low and "L" or ""))
  end
  if sig == Z.rem_sig then return end
  F.begin()
  if not Z.segs then F.gap_mask() end
  if show then F.rem_tape_draw(v) end
  F.finish(Z.mask, 23)
  Z.rem_sig = sig
end

function F.tape_readout(v)
  local g = Z.f22
  if not (Z.fs_flag and g and g.vtape) then return end
  F.at_screen(function()
    local vr, tr = g.vtape, g.ttape
    local vs = v.mu and "MUTE" or (v.sys_s or "000")
    local u = g.u or 45
    local hh = math.floor(math.max(15, math.min(18, u * 0.40)) + 0.5)
    if g.tape_k then hh = math.floor(hh * 0.8 + 0.5) end
    while hh > 10 and F.a_dig_w(vs, hh) > vr.w + (g.tape_k and 16 or 28) do hh = hh - 1 end
    local dw = F.a_dig_w(vs, hh)
    local x0 = vr.x + vr.w / 2 - dw / 2
    F.a_plate(x0 - 4, vr.y + vr.h + 2, x0 + dw + 4, vr.y + vr.h + 6 + hh, 3, "050604", 255, Z.EDG, 1)
    F.a_digits(x0, vr.y + vr.h + 4, hh, vs, v.mu and Z.AM or Z.VF, Z.GH, 0.08)
    if v.live then
      F.atxt(tr.x + tr.w / 2, tr.y + tr.h + 18, "LIVE", Z.FONT_B, 14, Z.RD, 5, 0.8, false)
    end
  end)
end

function F.hold_plate()
  local b = Z.b and Z.b.hold
  if not b then return end
  F.at_screen(function()
    local x, y, w, h = b.x, b.y, b.w, b.h
    local plate = nb()
    F.brect(plate, x, y, x + w, y + h)
    F.flat(plate, "070806", 0)
    local fr = nb()
    F.bout(fr, x, y, x + w, y + h, 1)
    F.flat(fr, Z.RD, 0)
    local cx, cy, s = x + 54, y + h / 2, 44
    local body = nb()
    disc(body, cx, cy, s * 0.42, 18)
    F.flat(body, Z.RD, 0)
    local knock = nb()
    F.brect(knock, cx - s * 0.05, cy - s * 0.20, cx + s * 0.05, cy + s * 0.04)
    disc(knock, cx, cy + s * 0.15, s * 0.048, 8)
    F.flat(knock, "070806", 0)
    local arcs = nb()
    arc(arcs, cx, cy, s * 0.64, math.pi * 0.62, math.pi * 1.38, s * 0.08, 7)
    arc(arcs, cx, cy, s * 0.64, -math.pi * 0.38, math.pi * 0.38, s * 0.08, 7)
    F.flat(arcs, Z.RD, 0)
    local tx = x + 100
    F.atxt(tx, y + h * 0.32, "HOLD", Z.FONT_V, 30, Z.RD, 4, 2, false)
    F.atxt(tx, y + h * 0.58, "PRESS PLAY", Z.FONT_B, 13, Z.AM, 4, 1.2, false)
    F.atxt(tx, y + h * 0.78, "TO RELEASE", Z.FONT_B, 13, Z.AM, 4, 1.2, false)
  end)
end

function F.layout_shared()
  local w, h = Z.sw or 0, Z.sh or 0
  local fsm = Z.fs_flag and true or false
  local g = F.f22_geom(w, h, fsm)
  if Z.port and g and g.vtape then
    -- 1.4.6 preview: portrait VOL / REM meters slimmer (62% width), centre kept, vertical span unchanged
    for _, t in ipairs({ g.vtape, g.ttape }) do
      local nw = math.floor(t.w * 0.62 + 0.5)
      t.x = t.x + (t.w - nw) / 2
      t.w = nw
    end
    g.tape_k = 0.62
  elseif g then g.tape_k = nil end
  Z.f22 = g
  local m = F.a_metrics()
  Z.cluster = F.cluster_geom(m)
  local b = Z.b
  b.gauges = F.box(Z.cluster.gx, Z.cluster.gy, Z.cluster.gw, Z.cluster.gh, "gauges")
  if fsm and g and g.vtape then
    b.vtape = F.screen_box(g.vtape, "vol", "sysvol")
    b.ttape = F.screen_box(g.ttape, "seek", "rem")
    b.fsvol = F.screen_box(g.vtape, "vol", "sysvol")
    b.pos = F.screen_box(g.ttape, "seek", "rem")
  else
    b.vtape, b.ttape = nil, nil
    if m.fs then b.fsvol, b.pos = nil, nil end
  end
  if Z.paused and not Z.demo and w >= 64 then
    local pw = math.max(300, math.floor(w * 0.22))
    local ph = math.max(108, math.floor(h * 0.12))
    if pw > math.floor(w * 0.40) then pw = math.floor(w * 0.40) end
    local dash = (Z.oy or 0) + m.by * (Z.s or 1)
    local x = math.floor((w - pw) / 2)
    local y = math.floor(dash * 0.42 - ph / 2)
    if y < 72 then y = 72 end
    if y + ph > dash - 12 then y = math.floor(dash - 12 - ph) end
    if y < 72 then y = 72 end
    b.hold = F.screen_box({ x = x, y = y, w = pw, h = ph }, "play")
  end
end

function F.chrome_b()
  local m = F.a_metrics()
  F.ly_reset()
  if not m.fs then
    local b = F.buf_get(37)
    F.bout(b, 0, 0, 1600, 900, 1)
    F.bemit(b, "000000", 0, 0)
    if Z.bg_on then
      F.face(24, 22, 1376, 62, 8, 6, true)
      F.a_plate(24, 22, 1376, 62, 8, nil, 0, Z.EDG, 1.1)
    else
      F.a_plate(24, 22, 1376, 62, 8, Z.AGL, 245, Z.EDG, 1.1)
    end
    F.a_plate(1390, 22, 1480, 62, 8, Z.AGL, 245, Z.EDG, 1.1)
    F.brackets(0, 0, 1600, 900)
    F.atxt(1435, 42, "+ NEW", Z.FONT_B, 13, Z.AM, 5, 1.5, true)
  else
    local right = m.W - 18
    local tl = F.tl()
    if Z.port then right = F.tr()
    elseif Z.sw and Z.sw >= 64 then
      local g = Z.f22 or F.f22_geom(Z.sw, Z.sh or 0, Z.fs_flag and true or false)
      if g and g.help then
        local hx = (g.help.x - (Z.ox or 0)) / (Z.s or 1)
        local cut = math.floor(hx - 8)
        if cut < right and cut > 400 then right = cut end
      end
    end
    if Z.bg_on then
      F.face(tl, 12, right, 92, 10, 7, true)
      F.a_plate(tl, 12, right, 92, 10, nil, 0, Z.FASE, 1.3)
    else
      F.a_plate(tl, 12, right, 92, 10, Z.FAS, 236, Z.FASE, 1.3)
    end
    if Z.port then   -- 1.4.4 portrait: full-height frame, machined corner brackets from the top bar to the deck
      local x0, x1 = math.floor(Z.pside * 0.4), Z.sw - math.floor(Z.pside * 0.4)
      local y0 = math.floor((Z.oyT or 0) + 12 * Z.s - Z.pside * 0.45)
      local y1 = math.floor(Z.oy + 1054 * Z.s + Z.pside * 0.45)
      local ln, th = math.floor(Z.pside * 1.1), math.max(1.2, Z.s * 1.8)
      F.at_screen(function()
        local b = F.buf_get(36)
        for _, c in ipairs({ { x0, y0, 1, 1 }, { x1, y0, -1, 1 }, { x0, y1, 1, -1 }, { x1, y1, -1, -1 } }) do
          F.bline_thick(b, c[1], c[2] + c[4] * ln, c[1], c[2], th)
          F.bline_thick(b, c[1], c[2], c[1] + c[3] * ln, c[2], th)
        end
        F.bemit(b, Z.EDG, 0, 0)
      end)
    end
  end
  if Z.ticker then F.tk_chrome(m) end
  local dk = F.dk_push()
  local px0, px1 = m.bx, m.bx + 1480
  if dk then px0, px1 = m.bx + 294, m.bx + 1228 end
  if Z.bg_on then
    F.face(px0, m.by, px1, m.by + 242, 12, 7, true)
    F.a_plate(px0, m.by, px1, m.by + 242, 12, nil, 0, Z.FASE, 1.3)
  else
    F.a_plate(px0, m.by, px1, m.by + 242, 12, Z.FAS, 232, Z.FASE, 1.3)
  end
  F.a_plate(px0 + 4, m.by + 4, px1 - 4, m.by + 238, 9, nil, 0, Z.INN, 1)
  -- SIGNAL
  local g = F.sig_geom(m)
  if not dk then
  F.a_plate(g.sx, g.sy, g.sx + g.sw, g.sy + g.sh, 6, "090905", 236, Z.EDG, 1.1)
  if Z.v131 then
    F.sig_tach_chrome(m)
  else
  F.atxt(g.sx + 12, g.sy + 14, "SIGNAL", Z.FONT_B, 9, Z.LAB, 4, 1.6, false)
  F.atxt(g.sx + g.sw - 12, g.sy + 14, "28 BAND", Z.FONT_M, 7.5, Z.VFD, 6, 1.2, false)
  F.ly_rect("lab", g.sx + 10, g.sy + 23, g.sx + g.sw - 10, g.sy + 23.8)
  local ns = F.spec_b(g.x, g.y, g.w, g.h, Z.zero28, nil, true)
  -- unlit reference grid: three rules through the segment gaps
  local step = 4.0
  for k = 1, 3 do
    local yy = g.y + g.h - math.floor(ns * k / 4) * step + 0.2
    F.ly_rect("grid", g.x, yy, g.x + g.w, yy + 0.8)
  end
  F.ly_rect("lab", g.x, g.y + g.h + 3, g.x + g.w, g.y + g.h + 3.8)
  for i = 1, #FREQ do
    local px = g.x + (FREQ[i][1] - 0.5) * g.w / 28
    F.ly_rect("lab", px, g.y + g.h + 3, px + 0.9, g.y + g.h + 7)
  end
  F.ly_flush()
  for i = 1, #FREQ do
    local px = g.x + (FREQ[i][1] - 0.5) * g.w / 28
    F.atxt(px, g.y + g.h + 14, FREQ[i][2], Z.FONT_M, 6.5, Z.VFD, 5, 0, false)
  end
  F.atxt(g.sx + g.sw - 12, g.y + g.h + 14, "HZ", Z.FONT_B, 6.5, Z.LAB, 6, 0.5, false)
  end
  end
  F.gauge_chrome(m.bx + 310, m.by + 14, 60, 214, "VOL", { "0", "50", "100" })
  -- hero
  if Z.bg_on then
    F.a_plate(m.hx0, m.hy0, m.hx1, m.hy1, 10, nil, 0, Z.HERO, 1.4)
  else
  F.a_plate(m.hx0, m.hy0, m.hx1, m.hy1, 10, Z.FAS, 255, Z.HERO, 1.4)
  local xx = m.hx0 + 14
  while xx < m.hx1 - 14 do
    F.ly_rect("grid", xx, m.hy0 + 82, xx + 1, m.hy1 - 56)
    xx = xx + 14
  end
  end
  local p = F.prog_geom(m)
  if Z.v131 then
    F.prog_chrome_f(m)
  else
  F.a_plate(p.x - 6, p.y - 6, p.x + p.w + 6, p.y + p.h + 6, 4, "060704", 255, Z.EDG, 1)
  F.ghost_bars("h", p.x, p.y, p.w, p.h, p.n, p.gap, false)
  local pitch = (p.w - p.gap * (p.n - 1)) / p.n + p.gap
  for i = 0, p.n, 5 do
    local tx = p.x + i * pitch - (i == p.n and p.gap or 0)
    F.ly_rect("lab", tx, p.y + p.h + 8, tx + 1.2, p.y + p.h + (i % 15 == 0 and 14 or 11))
  end
  F.ly_flush()
  end
  F.cluster_chrome(m)
  F.gauge_chrome(m.bx + 1088, m.by + 14, 60, 214, "SPD", { "0.5", "1", "2" })
  F.buf_chrome(m)
  -- STATUS
  if not dk then
  F.a_plate(m.cx0, m.cy0, m.cx0 + 238, m.cy0 + 214, 6, "090905", 236, Z.EDG, 1.1)
  F.atxt(m.cx0 + 12, m.cy0 + 14, "STATUS", Z.FONT_B, 11, Z.LAB, 4, 0.8, false)
  F.atxt(m.cx0 + 238 - 12, m.cy0 + 14, "LAMP LIT = ON", Z.FONT_B, 9, Z.bg_on and Z.LAB or Z.VFD, 6, 0.4, false)
  local sg = F.st_geom(m)
  local groups = F.status_groups()
  for r = 1, #groups do
    local ry = sg.rows[r]
    F.atxt(m.cx0 + 12, ry + 3, groups[r][1], Z.FONT_B, 8, Z.bg_on and Z.LAB or Z.VFD, 4, 0.5, false)
    local lx0 = m.cx0 + 12 + #groups[r][1] * 5.3 + 6
    F.ly_rect("lab", lx0, ry + 3, m.cx0 + 238 - 12, ry + 3.8)
  end
  if Z.sigv == "B" then
    F.atxt(m.cx0 + 12, m.cy0 + 196 + 3, "L", Z.FONT_B, 8, Z.LAB, 4, 0, false)
    F.atxt(m.cx0 + 12, m.cy0 + 205 + 3, "R", Z.FONT_B, 8, Z.LAB, 4, 0, false)
    F.ghost_bars("h", m.cx0 + 26, m.cy0 + 196, 238 - 38, 5, 44, 1.4, false)
    F.ghost_bars("h", m.cx0 + 26, m.cy0 + 205, 238 - 38, 5, 44, 1.4, false)
  end
  end
  F.ly_flush()
  if dk then F.dk_pop() end
  F.tape_chrome()
end

local function buf_fuel() return Z.v131 and Z.bufv == "F" end

function F.buf_chrome(m)
  local g = F.buf_geom(m)
  if buf_fuel() then
    F.gauge_chrome_f(g.x, g.y, g.w, g.h, "BUF", nil, 10)
    F.atxt(g.x + g.w / 2, g.y + g.h - 18, "SEC", Z.FONT_B, 8.5, Z.LAB, 5, 0.6, false)
    F.atxt(g.x + g.w / 2, g.y + g.h - 7, "AHEAD", Z.FONT_B, 6.8, Z.bg_on and Z.LAB or Z.VFD, 5, 0.3, false)
    return
  end
  F.a_plate(g.x, g.y, g.x + g.w, g.y + g.h, 6, "090905", 236, Z.EDG, 1.1)
  F.atxt(g.x + g.w / 2, g.y + 14, "BUFFER", Z.FONT_B, 8.5, Z.LAB, 5, 1.2, false)
  if Z.bufv == "B" then
    -- thin unlit line under the number
    F.ly_rect("gh", g.x + 9, g.cy + 28, g.x + g.w - 9, g.cy + 29.6)
  else
    local b = F.ly_buf("gh")
    ring_ticks(b, g.cx, g.cy, g.r, 24, nil, 4.6, 3.0)
  end
  F.atxt(g.x + g.w / 2, g.y + g.h - 22, "SEC", Z.FONT_B, 8.5, Z.LAB, 5, 0.6, false)
  F.atxt(g.x + g.w / 2, g.y + g.h - 10, "AHEAD", Z.FONT_B, 6.8, Z.bg_on and Z.LAB or Z.VFD, 5, 0.3, false)
end

function F.buf_live(m, v)
  local g = F.buf_geom(m)
  if buf_fuel() then
    local gx, gy, gw, gh = F.gbox(g.x, g.y, g.w, g.h)
    F.vgauge(gx, gy, gw, gh, 10, v.buf_f, { { 1, "vf" } }, 2, false)
    return
  end
  if Z.bufv == "B" then
    local wfull = g.w - 18
    local fw = wfull * math.max(0, math.min(1, v.buf_f))
    if fw >= 1 then
      local rb = nb()
      F.brect(rb, g.x + 9, g.cy + 28, g.x + 9 + fw, g.cy + 29.6)
      F.flat(rb, "6EB05A", 0)
    end
  else
    local cnt = F.bar_count(v.buf_f, 24)
    local rb = nb()
    ring_ticks(rb, g.cx, g.cy, g.r, 24, cnt, 4.6, 3.0)
    F.flat(rb, "6EB05A", 0)
  end
end

function F.buf_text(m, v)
  local g = F.buf_geom(m)
  local sec = Z.demo and 29 or math.min(99, math.floor((v.buf_f or 0) * 30 + 0.5))
  local s = string.format("%02d", sec)
  if buf_fuel() then
    local dw = F.a_dig_w(s, 16)
    F.a_digits(g.cx - dw / 2, g.y + g.h - 45, 16, s, Z.VF, Z.GH, 0.08)
    return
  end
  local h = (Z.bufv == "B") and 30 or 18
  local dw = F.a_dig_w(s, h)
  local ty = (Z.bufv == "B") and (g.cy - 12) or (g.cy - h / 2)
  F.a_digits(g.cx - dw / 2, ty, h, s, Z.VF, Z.GH, 0.08)
end

function F.gauge_lamps(m, v)
  local function on(x, y)
    local lx, ly = F.gauge_lamp_xy(x, y)
    F.ly_rect("am", lx, ly, lx + 6, ly + 6)
  end
  if v.mu then on(m.bx + 310, m.by + 14) end
  if v.spd_on then on(m.bx + 1088, m.by + 14) end
  if v.buf_low then on(m.bx + 1154, m.by + 14) end
  F.ly_flush(true)
end

function F.meters_draw_b(m, v)
  local dk = F.dk_push()
  local zn = Z.ZN
  local glow = F.meter_glow() and not v.mu
  F.ly_reset()
  Z.ly_dim = v.mu and 0x80 or nil
  if dk then
  elseif Z.v131 then
    F.sig_tach_live(m, v)
  else
    local g = F.sig_geom(m)
    F.spec_b(g.x, g.y, g.w, g.h, v.bands, v.peaks, false)
    F.ly_flush(glow)
  end
  F.gauge_vol_bars(m.bx + 310, m.by + 14, 60, 214, 22, v.vol_f, zn, true)
  F.ly_flush(glow)
  Z.ly_dim = nil
  -- hero progress
  local p = F.prog_geom(m)
  local pitch = (p.w - p.gap * (p.n - 1)) / p.n + p.gap
  local sw = pitch - p.gap
  local lit = v.live and 0 or F.bar_count(v.prog, p.n)
  if Z.v131 then F.prog_live_f(m, v); p.n = 0 end
  for i = 0, p.n - 1 do
    local xx = p.x + i * pitch
    if v.live then
      if i >= p.n - 6 then F.ly_rect("rd", xx, p.y, xx + sw, p.y + p.h) end
    elseif i < lit - 1 then F.ly_rect("vf", xx, p.y, xx + sw, p.y + p.h)
    elseif i == lit - 1 then F.ly_rect("pk", xx, p.y, xx + sw, p.y + p.h) end
  end
  F.ly_flush(F.meter_glow())
  F.gauge_bars(m.bx + 1088, m.by + 14, 60, 214, 22, v.spd_f, { { 1, "vf" } }, true)
  F.buf_live(m, v)
  F.ly_flush(F.meter_glow())
  if Z.v131 then F.gauge_lamps(m, v) end
  if Z.sigv == "B" and not dk then
    Z.ly_dim = v.mu and 0x80 or nil
    F.hgauge(m.cx0 + 26, m.cy0 + 196, 238 - 38, 5, 44, v.l, zn, 1.4, nil, false)
    F.hgauge(m.cx0 + 26, m.cy0 + 205, 238 - 38, 5, 44, v.r, zn, 1.4, nil, false)
    F.ly_flush(glow)
    Z.ly_dim = nil
  end
  -- 1.4.0: music towers move with the audio, so they live in this layer, not the slow one.
  local cg = Z.cluster or F.cluster_geom(m)
  F.host_group_f(m, v, cg.gx, cg.gy, cg.gw, cg.gh, true)
  if dk then F.dk_pop() end
  if m.fs and Z.fs_flag then F.tape_meters(v) end
end

-- ---- slow layer ------------------------------------------------------------------
function F.pos_readout(m, v)
  local x, y, w, h = m.W - 86, 150, 66, 640
  local cx = x + w / 2
  if v.live then
    F.atxt(cx, y + h - 30, "LIVE", Z.FONT_B, 12, Z.RD, 5, 1.2, true)
    F.atxt(cx, y + h / 2, "ON AIR", Z.FONT_B, 8, Z.RD, 5, 1.4, false)
    return
  end
  local sec = math.floor((v.dur or 0) * (v.rem_f or 0) + 0.5)
  local s
  if (v.dur or 0) <= 0 then s = "--:--"
  elseif sec >= 3600 then s = string.format("%d:%02d:%02d", math.floor(sec / 3600), math.floor((sec % 3600) / 60), sec % 60)
  else s = string.format("%02d:%02d", math.floor(sec / 60), sec % 60) end
  local hs = { 20, 16, 13 }
  for _, hh in ipairs(hs) do
    local dw = F.a_dig_w(s, hh)
    if dw <= w - 8 then
      F.a_digits(cx - dw / 2, y + h - 18 - hh / 2 - 10, hh, s, Z.VF, Z.GH, 0.08)
      return
    end
  end
  local pct = string.format("%02d", math.floor((v.rem_f or 0) * 100 + 0.5))
  local dw = F.a_dig_w(pct, 20)
  F.a_digits(cx - dw / 2, y + h - 38, 20, pct, Z.VF, Z.GH, 0.08)
  F.atxt(cx, y + h - 10, "% LEFT", Z.FONT_B, 6.5, Z.LAB, 5, 0.6, false)
end

-- 1.4.0: the four 300ZX segmented towers are music gauges (L / R / BASS / LOUD).
-- Same 1.3.4 tower language: line-art icon + plain word on top, a thin rule, a framed box of
-- vertical segments, a 0 / 50 / 99 scale rail and a 0-99 readout underneath. A brighter
-- segment and a rail tick hold the recent peak for a moment, like the old level marker.
-- The data is the meter graph the SIGNAL panel already runs (@zxband astats), so the
-- gauges add no audio filter.
local HKEYS = { "l", "r", "bass", "loud" }
local HWORD = { "L", "R", "BASS", "LOUD" }
-- 1.4.1: the 1.3.6 system set comes back as the second gauge set (click or A flips between them).
local SKEYS = { "cpu", "temp", "mem", "fan" }
local SWORD = { "CPU", "TEMP", "MEM", "FAN" }
local SUNIT = { "%", "\194\176C", "%", "%" }
local HSCALE3 = { "0", "50", "99" }
local TW_N = 10   -- segments per tower

local function hline(b, x0, y0, x1, y1, th) F.bline_thick(b, x0, y0, x1, y1, th) end

-- Speaker facing right (dir 1) or left (dir -1): magnet, cone, two square sound bars.
local function spk(b, cx, cy, s, t, dir)
  local function X(u) return cx + dir * s * u end
  local x0, x1 = X(-0.42), X(-0.22)
  F.brect(b, math.min(x0, x1), cy - s * 0.13, math.max(x0, x1), cy + s * 0.13)
  F.bpoly(b, X(-0.22), cy - s * 0.13, X(0.02), cy - s * 0.36, X(0.02), cy + s * 0.36, X(-0.22), cy + s * 0.13)
  for _, q in ipairs({ { 0.16, 0.16 }, { 0.32, 0.30 } }) do
    local xa, xb = X(q[1]), X(q[1]) + dir * t
    F.brect(b, math.min(xa, xb), cy - s * q[2], math.max(xa, xb), cy + s * q[2])
  end
end

function F.tpic(kind, b, cx, cy, s)
  local t = math.max(1.3, s * 0.115)
  if kind == "cpu" then
    F.bout(b, cx - s * 0.27, cy - s * 0.27, cx + s * 0.27, cy + s * 0.27, t)
    F.brect(b, cx - s * 0.10, cy - s * 0.10, cx + s * 0.10, cy + s * 0.10)
    for _, k in ipairs({ -0.14, 0.14 }) do
      F.brect(b, cx + s * k - t / 2, cy - s * 0.46, cx + s * k + t / 2, cy - s * 0.27)
      F.brect(b, cx + s * k - t / 2, cy + s * 0.27, cx + s * k + t / 2, cy + s * 0.46)
      F.brect(b, cx - s * 0.46, cy + s * k - t / 2, cx - s * 0.27, cy + s * k + t / 2)
      F.brect(b, cx + s * 0.27, cy + s * k - t / 2, cx + s * 0.46, cy + s * k + t / 2)
    end
  elseif kind == "temp" then
    local tx = cx - s * 0.16
    F.brect(b, tx - s * 0.075, cy - s * 0.46, tx + s * 0.075, cy + s * 0.20)
    disc(b, tx, cy + s * 0.30, s * 0.20, 14)
    for _, dy in ipairs({ 0.02, 0.26 }) do   -- heat waves
      local px, py
      for i = 0, 8 do
        local x = cx + s * (0.08 + 0.38 * i / 8)
        local y = cy + s * dy + math.sin(i / 8 * 2 * math.pi) * s * 0.075
        if px then hline(b, px, py, x, y, t * 0.9) end
        px, py = x, y
      end
    end
  elseif kind == "mem" then
    F.bout(b, cx - s * 0.46, cy - s * 0.22, cx + s * 0.46, cy + s * 0.14, t)
    for k = 0, 2 do
      local x = cx - s * 0.31 + k * s * 0.25
      F.brect(b, x, cy - s * 0.12, x + s * 0.17, cy + s * 0.04)
    end
    for k = 0, 6 do
      local x = cx - s * 0.42 + k * s * 0.14
      F.brect(b, x, cy + s * 0.20, x + s * 0.07, cy + s * 0.34)
    end
  elseif kind == "fan" then
    ring(b, cx, cy, s * 0.44 - t, s * 0.44, 20)
    for i = 0, 3 do
      local a = i * math.pi / 2 + 0.35
      F.bpoly(b, cx + s * 0.05 * math.cos(a), cy + s * 0.05 * math.sin(a),
        cx + s * 0.31 * math.cos(a - 0.30), cy + s * 0.31 * math.sin(a - 0.30),
        cx + s * 0.31 * math.cos(a + 0.55), cy + s * 0.31 * math.sin(a + 0.55))
    end
    disc(b, cx, cy, s * 0.07, 8)
  elseif kind == "l" then
    spk(b, cx, cy, s, t, -1)
  elseif kind == "r" then
    spk(b, cx, cy, s, t, 1)
  elseif kind == "bass" then
    -- one slow, heavy wave over a floor rule
    local px, py
    for i = 0, 12 do
      local x = cx + s * (-0.44 + 0.88 * i / 12)
      local y = cy - s * 0.06 - math.sin(i / 12 * 2 * math.pi) * s * 0.24
      if px then hline(b, px, py, x, y, t * 1.25) end
      px, py = x, y
    end
    F.brect(b, cx - s * 0.44, cy + s * 0.34, cx + s * 0.44, cy + s * 0.34 + t)
  elseif kind == "loud" then
    -- VU meter: scale arc, three ticks, needle on a square pivot
    arc(b, cx, cy + s * 0.30, s * 0.50, math.pi * 1.18, math.pi * 1.82, t, 10)
    for _, a in ipairs({ 1.25, 1.5, 1.75 }) do
      local ca, sa = math.cos(math.pi * a), math.sin(math.pi * a)
      hline(b, cx + ca * s * 0.50, cy + s * 0.30 + sa * s * 0.50,
        cx + ca * s * 0.64, cy + s * 0.30 + sa * s * 0.64, t * 0.9)
    end
    local na = math.pi * 1.66
    hline(b, cx, cy + s * 0.30, cx + math.cos(na) * s * 0.60, cy + s * 0.30 + math.sin(na) * s * 0.60, t)
    F.brect(b, cx - s * 0.09, cy + s * 0.22, cx + s * 0.09, cy + s * 0.38)
  end
end

-- Tower cell geometry shared by chrome and live so the two always agree.
function F.tower_cell(gx, gy, gw, gh, i)
  local cp = gw / 4
  local compact = gw < 300   -- STATUS-panel alternative: four narrower towers
  local fw = math.floor(cp - (compact and 6 or 12))
  local x0 = gx + (i - 1) * cp + (cp - fw) / 2
  local c = { x0 = x0, fw = fw, compact = compact }
  if compact then
    c.fy0, c.fy1 = gy + 17, gy + gh - 14
    c.pad, c.bw = 4, math.floor(fw * 0.38)
    c.wf, c.sf, c.vf, c.isz = 10.2, 10.2, 12.5, 12.5
    c.icx, c.icy, c.wx, c.ruley, c.valy, c.loff = 6.5, gy + 6.5, 15.5, gy + 14.6, gy + gh - 6.5, 6
  else
    c.fy0, c.fy1 = gy + 23, gy + gh - 16
    c.pad, c.bw = 7, math.floor(fw * 0.50)
    c.wf, c.sf, c.vf, c.isz = 12.6, 12.6, 15.5, 15.5
    c.icx, c.icy, c.wx, c.ruley, c.valy, c.loff = 8.5, gy + 8.5, 20, gy + 19, gy + gh - 7.5, 9
  end
  c.top, c.bot = c.fy0 + 4, c.fy1 - 4
  c.bx0, c.bx1 = x0 + c.pad, x0 + c.pad + c.bw
  c.pitch = (c.bot - c.top) / TW_N
  return c
end

function F.host_group_f(m, v, gx, gy, gw, gh, live)
  -- live == false: cached chrome. live == true: lit segments, marker and readouts only.
  -- omitted: both, the old single-pass draw.
  local draw_chrome = live ~= true
  local draw_live = live ~= false
  local sysm = Z.gmode == "system"
  local KEYS, WORDS = sysm and SKEYS or HKEYS, sysm and SWORD or HWORD
  if draw_chrome then
    local ink = Z.bg_on and Z.LAB or Z.VFD
    for i = 1, 4 do
      local c = F.tower_cell(gx, gy, gw, gh, i)
      local pic = { n = 0 }
      F.tpic(KEYS[i], pic, c.x0 + c.icx, c.icy, c.isz)
      F.flat(pic, Z.LAB, 0)
      F.atxt(c.x0 + c.wx, c.icy, WORDS[i], Z.FONT_B, c.wf, Z.LAB, 4, 0.2, false)
      local rule = { n = 0 }
      F.brect(rule, c.x0, c.ruley, c.x0 + c.fw, c.ruley + 1.1)
      F.flat(rule, Z.bg_on and Z.WEDGE or Z.EDG, 0)
      F.a_plate(c.x0, c.fy0, c.x0 + c.fw, c.fy1, 3, "050604", 255, Z.EDG, 1.1)
      local gh_ = { n = 0 }
      for k = 1, TW_N do
        local y1 = c.bot - (k - 1) * c.pitch
        F.brect(gh_, c.bx0, y1 - c.pitch + 1.2, c.bx1, y1)
      end
      F.flat(gh_, Z.GH, 0)
      local rail = { n = 0 }
      local rx = c.bx1 + 5
      F.brect(rail, rx, c.top, rx + 1.1, c.bot)
      for q = 0, 2 do
        local yy = c.bot - (c.bot - c.top) * q / 2
        F.brect(rail, rx + 1.1, yy - 0.6, rx + (q == 1 and 5 or 7), yy + 0.6)
      end
      F.flat(rail, Z.bg_on and Z.WEDGE or Z.EDG, 0)
      for q = 0, 2 do
        local yy = c.bot - (c.bot - c.top) * q / 2
        F.atxt(rx + c.loff, yy, HSCALE3[q + 1], Z.FONT_B, c.sf, Z.LAB, 4, 0, false)
      end
    end
  end
  if not draw_live then return end
  local mus, mpk, mrd = v and v.mus, v and v.mpk, v and v.mrd
  F.ly_reset()
  for i = 1, 4 do
    local c = F.tower_cell(gx, gy, gw, gh, i)
    if sysm then
      -- 1.3.6 system tower: CPU / TEMP / MEM / FAN from the host readings.
      local val = Z.host and Z.host[SKEYS[i]]
      local f = val and math.max(0, math.min(1, val / 99)) or nil
      if f then
        local n = math.floor(f * TW_N + 0.5)
        if n < 1 and val > 0.5 then n = 1 end
        for k = 1, n do
          local y1 = c.bot - (k - 1) * c.pitch
          local fk = k / TW_N
          local key = fk > 0.88 and "rd" or (fk > 0.70 and "am" or "vf")
          if k == n then key = "pk" end   -- brighter marker segment at the level
          F.ly_rect(key, c.bx0, y1 - c.pitch + 1.2, c.bx1, y1)
        end
        if n >= 1 then   -- level tick across the scale rail
          local y1 = c.bot - (n - 1) * c.pitch
          local ym = y1 - (c.pitch - 1.2) / 2
          F.ly_rect("pk", c.bx1 + 1.5, ym - 0.9, c.bx1 + (c.compact and 10 or 12), ym + 0.9)
        end
      end
      local cap = f and (f > 0.88 and Z.RD or (Z.bg_on and Z.LAB or Z.AM)) or Z.DIML
      F.atxt(c.x0 + c.fw / 2, c.valy, f and (string.format("%d", math.floor(val + 0.5)) .. SUNIT[i]) or "--", Z.FONT_B, c.vf, cap, 5, 0.1, false)
    else
      local val = mus and mus[i]
      if val then
        local n, pn = F.mus_seg(val), F.mus_seg(mpk and mpk[i] or val)
        if pn < n then pn = n end
        for k = 1, n do
          local y1 = c.bot - (k - 1) * c.pitch
          local fk = k / TW_N
          local key = fk > 0.88 and "rd" or (fk > 0.70 and "am" or "vf")
          if k == pn then key = "pk" end
          F.ly_rect(key, c.bx0, y1 - c.pitch + 1.2, c.bx1, y1)
        end
        if pn >= 1 then   -- peak-hold segment and its tick across the scale rail
          local y1 = c.bot - (pn - 1) * c.pitch
          if pn > n then F.ly_rect("pk", c.bx0, y1 - c.pitch + 1.2, c.bx1, y1) end
          local ym = y1 - (c.pitch - 1.2) / 2
          F.ly_rect("pk", c.bx1 + 1.5, ym - 0.9, c.bx1 + (c.compact and 10 or 12), ym + 0.9)
        end
      end
      local cap = val and (val / 99 > 0.88 and Z.RD or (Z.bg_on and Z.LAB or Z.AM)) or Z.DIML
      local txt = val and string.format("%02d", (mrd and mrd[i]) or math.floor(val + 0.5)) or "--"
      F.atxt(c.x0 + c.fw / 2, c.valy, txt, Z.FONT_B, c.vf, cap, 5, 0.1, false)
    end
  end
  F.ly_flush(false)
end

function F.mus_seg(val)
  local n = math.floor(math.max(0, math.min(1, (val or 0) / 99)) * TW_N + 0.5)
  if n < 1 and (val or 0) > 2 then n = 1 end
  return n
end

-- Ballistics: quick rise, slower fall; LOUD is a short-term (~0.4 s) average.
local MUS_UP = { 0.05, 0.05, 0.06, 0.25 }
local MUS_DN = { 0.30, 0.30, 0.35, 0.60 }

function F.mus_view(v)
  if os.getenv("OMARAPTOR_SANDBOX") == "1" then
    local spec = os.getenv("OMARAPTOR_ZX_MUS")
    if spec and spec ~= "" then
      local t, i = {}, 1
      for num in spec:gmatch("[^,%s]+") do
        if i <= 4 then t[i] = math.max(0, math.min(99, tonumber(num) or 0)) end
        i = i + 1
      end
      for k = 1, 4 do t[k] = t[k] or 0 end
      local rd = {}
      for k = 1, 4 do rd[k] = math.floor(t[k] + 0.5) end
      return t, t, rd
    end
  end
  if v.hold or v.live and (v.level or 0) <= 0 then
    Z.mus, Z.mpk, Z.mpk_t, Z.mus_t, Z.mrd_t = nil, nil, nil, nil, nil
    return nil
  end
  local now = mp.get_time()
  local dt = math.min(0.25, now - (Z.mus_t or now))
  Z.mus_t = now
  local b = v.bands or Z.zero28
  local bass = ((b[1] or 0) + (b[2] or 0) + (b[3] or 0) + (b[4] or 0)) / 4
  local tg = { v.l or 0, v.r or 0, bass, v.level or 0 }
  local cur, pk, pkt = Z.mus or { 0, 0, 0, 0 }, Z.mpk or { 0, 0, 0, 0 }, Z.mpk_t or {}
  for i = 1, 4 do
    local x = math.max(0, math.min(1, tg[i])) * 99
    local tau = x > cur[i] and MUS_UP[i] or MUS_DN[i]
    cur[i] = cur[i] + (x - cur[i]) * (1 - math.exp(-dt / tau))
    pk[i], pkt[i] = F.hold_peak(pk[i], pkt[i], cur[i], now, 0.8)
  end
  Z.mus, Z.mpk, Z.mpk_t = cur, pk, pkt
  -- readouts settle at 5 Hz so the numbers stay calm
  if not Z.mrd or now - (Z.mrd_t or 0) >= 0.2 then
    Z.mrd_t = now
    Z.mrd = {}
    for i = 1, 4 do Z.mrd[i] = math.floor(cur[i] + 0.5) end
  end
  return cur, pk, Z.mrd
end

function F.host_group(m, v)
  local elw = (v.elp ~= "") and F.a_dig_w(v.elp, 58) or 130
  local gx = math.max(m.hx0 + 212, m.hx0 + 20 + elw + 16)
  local gw = m.hx0 + 388 - gx
  if gw < 80 then gw = 80; gx = m.hx0 + 388 - 80 end
  local gy, gh = m.hy0 + 88, 72
  if Z.v131 then return F.host_group_f(m, v, gx, gy, gw, gh) end
  F.a_plate(gx, gy, gx + gw, gy + gh, 5, "050604", 255, Z.AMD, 1)
  F.atxt(gx + 8, gy + 9, "TURBO", Z.FONT_B, 7.5, Z.AM, 4, 1.4, true)
  F.atxt(gx + gw - 8, gy + 9, "SYSTEM", Z.FONT_M, 6.5, Z.VFD, 6, 1, false)
  local names, keys = { "CPU", "TEMP", "MEM", "FAN" }, { "cpu", "temp", "mem", "fan" }
  F.ly_reset()
  local bx, bw = gx + 34, gw - 34 - 24
  for i = 1, 4 do
    local ry = gy + 17 + (i - 1) * 13.5
    local val = Z.host and Z.host[keys[i]]
    F.ghost_bars("h", bx, ry, bw, 5, 12, 1.2, false)
    if val then F.hgauge(bx, ry, bw, 5, 12, math.max(0, math.min(1, val / 99)), Z.ZN, 1.2, nil, false) end
  end
  F.ly_flush(F.meter_glow())
  for i = 1, 4 do
    local ry = gy + 17 + (i - 1) * 13.5
    local val = Z.host and Z.host[keys[i]]
    F.atxt(gx + 8, ry + 2.5, names[i], Z.FONT_B, 6.2, Z.LAB, 4, 0.6, false)
    F.atxt(gx + gw - 8, ry + 2.5, val and string.format("%02d", math.floor(val + 0.5)) or "--", Z.FONT_B, 7.5, val and Z.AM or Z.DIMC, 6, 0.4, false)
  end
end

-- 1.3.1: boxed segment readout (thin frame, unit legend, row of small dots under the window)
function F.readout_box(x0, y0, x1, y1, unit, ndots, col, label)
  if Z.bg_on then
    local win = { n = 0 }
    F.brect(win, x0, y0, x1, y1)
    F.flat(win, "050604", 0)
  end
  local fr = { n = 0 }
  F.bout(fr, x0, y0, x1, y1, 0.9)
  F.flat(fr, Z.bg_on and Z.WEDGE or Z.EDG, 0)
  local dots = { n = 0 }
  local step = (x1 - x0 - 16) / (ndots - 1)
  for i = 0, ndots - 1 do
    local dx = x0 + 8 + i * step
    F.brect(dots, dx - 1, y1 - 4, dx + 1, y1 - 2)
  end
  F.flat(dots, col or Z.VFD, 0)
  F.atxt(x1 - 6, y0 + 8, unit, Z.FONT_M, 6.2, Z.VFD, 6, 1, false)
  if Z.bg_on and label then F.atxt(x0 + 8, y0 + 9, label, Z.FONT_B, 10.5, Z.LAB, 4, 0.6, false) end
end

function F.slow_draw_b(m, v)
  local dk = F.dk_push()
  if m.fs and Z.tline then
    F.atxt(40, 112, v.title, Z.FONT_V, 26, Z.VF, 4, 1, true)
  end
  F.gauge_readout(m.bx + 310, m.by + 14, 60, 214, v.vol_s, v.vol_col, v.vol_gh)
  if v.mu then F.atxt(m.bx + 340, m.by + 86, "MUTED", Z.FONT_B, 8.5, Z.AM, 5, 1, true) end
  -- SIGNAL legend when muted
  if v.mu and not dk then
    if Z.v131 then
      local tg = F.sig_tach_geom(m)
      F.atxt(tg.wx + tg.ww / 2, tg.wy + tg.wh / 2, "MUTED", Z.FONT_V, 28, Z.AM, 5, 3, true)
    else
      local g = F.sig_geom(m)
      F.atxt(g.x + g.w / 2, g.y + g.h / 2, "MUTED", Z.FONT_V, 40, Z.AM, 5, 4, true)
    end
  end
  -- hero progress labels
  local p = F.prog_geom(m)
  if Z.v131 then
    F.prog_labels_f(m, v)
  elseif v.live then
    F.atxt(p.x + 14, p.y + p.h / 2, "ON AIR  //  LIVE STREAM  //  NO END", Z.FONT_B, 13, Z.RD, 4, 2, true)
  else
    local qs = { 0, 0.25, 0.5, 0.75, 1 }
    for i = 1, 5 do
      local t = (v.dur or 0) > 0 and F.mmss((v.dur or 0) * qs[i]) or (i == 1 and "00:00" or "--:--")
      local an = (i == 1) and 4 or ((i == 5) and 6 or 5)
      F.atxt(p.x + p.w * qs[i], p.y + p.h + 24, t, Z.FONT_M, 7.5, Z.VFD, an, 0, false)
    end
  end
  local c = Z.cluster or F.cluster_geom(m)
  local held, rl = Z.roll_from, Z.roll
  local elp, rem = v.elp, v.rem
  if held then elp, rem = held.elp, held.rem
  elseif (v.dur or 0) > 0 then Z.last_elp, Z.last_rem = v.elp, v.rem end
  if elp ~= "" then
    F.box_digits(c.el, elp, v.elp_col, Z.GH, rl and rl.elp)
  elseif v.live then
    F.atxt(c.el.x + c.el.w / 2, c.el.y + c.el.h / 2, "LIVE", Z.FONT_B, 22, Z.RD, 5, 1.2, false)
  end
  if rem ~= "" then
    F.box_digits(c.rm, rem, v.rem_col, v.rem_gh, rl and rl.rem)
  end
  if v.ofline ~= "" and c.rm.h >= 70 then
    F.atxt(c.rm.x + c.rm.w / 2, c.rm.y + c.rm.h - 11, v.ofline, Z.FONT_B, 10, v.live and Z.RD or (Z.bg_on and Z.LAB or Z.VFD), 5, 0.4, false)
  end
  local hold = v.hold
  if hold then F.hold_plate() end
  if dk then F.dk_pop() end
  if m.fs and Z.fs_flag then F.tape_readout(v) end
  if dk then F.dk_push() end
  -- transport keys
  local kind = (v.playing and not v.pr) and "pause" or "play"
  for i = 1, #m.keys do
    local k = m.keys[i]
    local pressed = (k.id == "play" and v.pr) or (k.id ~= "play" and F.hot(k.id))
    local st = pressed and "press" or ((k.id == "play" and hold) and "call" or "rest")
    local kk = (k.id == "play") and kind or k.kind
    F.rk(k.x, k.y, k.w, k.h, st, nil, nil, { c = 6, glyph = kk, num = k.num })
  end
  F.gauge_readout(m.bx + 1088, m.by + 14, 60, 214, v.spd_s, Z.VF, Z.GH)
  F.buf_text(m, v)
  -- STATUS keys
  local sg = F.st_geom(m)
  local groups = F.status_groups()
  for r = 1, (dk and 0 or #groups) do
    for c = 1, 4 do
      local id = groups[r][2][c]
      local st = F.cap_state(id)
      if st == "on" and id == "mute" then st = "warn" elseif st == "on" and id == "live" then st = "alert" end
      if st == "press" and id == "mute" then st = "press" end
      F.rk(sg.gx + (c - 1) * (sg.kw + sg.gp), sg.rows[r] + sg.ky, sg.kw, sg.kh, st, LEGL[id], SUBL[id], { c = 4, lamp = true })
    end
  end
  if Z.win_left and not dk then
    local wg = F.win_keys_geom(m)
    for c, id in ipairs(F.window_ids()) do
      local st = F.cap_state(id)
      F.rk(wg.x0 + (c - 1) * (wg.kw + wg.gp), wg.y, wg.kw, wg.kh, st, LEGL[id], SUBL[id], { c = 3, lamp = true, fs = 8 })
    end
  end
  if dk then F.dk_pop() end
end

function F.layout_b()
  local m = F.a_metrics()
  local b = Z.b
  local p = F.prog_geom(m)
  b.shift = F.box(p.x, p.y - 8, p.w, p.h + 16 + 22, "seek", "seek")
  b.hold = nil
  local sg = F.st_geom(m)
  local groups = F.status_groups()
  for r = 1, (Z.port and 0 or #groups) do
    for c = 1, 4 do
      local id = groups[r][2][c]
      local x = sg.gx + (c - 1) * (sg.kw + sg.gp)
      local y = sg.rows[r] + sg.ky
      if id == "live" then b.live = F.box(x, y, sg.kw, sg.kh, nil)
      elseif id == "helpcap" then b.helpcap = F.box(x, y, sg.kw, sg.kh, "help")
      else b[id] = F.box(x, y, sg.kw, sg.kh, id) end
    end
  end
  if Z.win_left and not Z.port then
    local wg = F.win_keys_geom(m)
    for c, id in ipairs(F.window_ids()) do
      local x = wg.x0 + (c - 1) * (wg.kw + wg.gp)
      if id == "helpcap" then b.helpcap = F.box(x, wg.y, wg.kw, wg.kh, "help")
      else b[id] = F.box(x, wg.y, wg.kw, wg.kh, id) end
    end
  end
  -- MUTE telltale is its own target; Z.b.mute is the STATUS cap.
  local bk = F.bank_geom(m)
  local mb, hb = F.bank_box(bk, "mute"), F.bank_box(bk, "help")
  b.mute_lamp = F.box(mb.x, mb.y, mb.w, mb.h, "mute")
  b.help = F.box(hb.x, hb.y, hb.w, hb.h, "help")
  local hl = F.bank_box(bk, "hold")
  b.hold_lamp = F.box(hl.x, hl.y, hl.w, hl.h, "pause")   -- 1.4.2: click = pause / play, like SPACE
  Z.bank_scr = {}
  for _, bb in ipairs({ { "hold", hl }, { "mute", mb }, { "help", hb } }) do
    local sx, sy, sw, sh = F.sr(F.box(bb[2].x, bb[2].y, bb[2].w, bb[2].h, bb[1]))
    Z.bank_scr[#Z.bank_scr + 1] = { id = bb[1], x = sx, y = sy, w = sw, h = sh }
  end
  local sig = F.sig_geom(m)
  b.signal = F.box(sig.sx, sig.sy, sig.sw, sig.sh, "signal")
  if Z.port then b.signal = nil end
end

-- ---- signatures + live layer ---------------------------------------------------
function F.meter_sig_b(v, m)
  local t = {}
  if Z.v131 then
    local sg = F.sig_tach_geom(m)
    local bands = F.sig_rebin(v.bands or Z.zero28, sg.n)
    for i = 1, sg.n do
      t[#t + 1] = F.pyround((bands[i] or 0) * sg.nseg)
    end
  else
  local nseg = 37
  local bands, peaks = v.bands or Z.zero28, v.peaks
  for i = 1, #bands do
    t[#t + 1] = F.pyround((bands[i] or 0) * nseg)
    t[#t + 1] = peaks and F.pyround((peaks[i] or 0) * nseg) or 0
  end
  end
  if Z.sigv == "B" then
    t[#t + 1] = F.bar_count(v.l, 44); t[#t + 1] = F.bar_count(v.r, 44)
  end
  t[#t + 1] = F.vol_pct(v.vol_f)
  -- REM tape fill is the mask overlay, not this meter signature, so a
  -- draining column does not rebuild the spectrum and the dash meters.
  if m.fs and Z.fs_flag then t[#t + 1] = F.vol_pct(v.sys_f) end
  t[#t + 1] = F.bar_count(v.spd_f, 22)
  t[#t + 1] = F.bar_count(v.buf_f, 24) .. ":" .. math.floor(v.buf_f * 60)
  t[#t + 1] = F.bar_count(v.prog, Z.v131 and 96 or 60)
  t[#t + 1] = (v.mu and 1 or 0) .. (v.live and 1 or 0)
  t[#t + 1] = (v.spd_on and 1 or 0) .. (v.buf_low and 1 or 0) .. (v.rem_low and 1 or 0)
  t[#t + 1] = (m.fs and 1 or 0) .. ":" .. (Z.fs_flag and 1 or 0) .. ":" .. (Z.sw or 0) .. ":" .. (Z.sh or 0)
  if Z.gmode == "system" then
    local h = Z.host
    local function q(x) return x and tostring(math.floor(x + 0.5)) or "-" end
    t[#t + 1] = h and string.format("h:%s:%s:%s:%s", q(h.cpu), q(h.temp), q(h.mem), q(h.fan)) or "h-"
  elseif v.mus then
    for i = 1, 4 do
      t[#t + 1] = F.mus_seg(v.mus[i]) .. "/" .. F.mus_seg(v.mpk[i]) .. "/" .. (v.mrd[i] or 0)
    end
  else
    t[#t + 1] = "m-"
  end
  return table.concat(t, ",")
end

function F.slow_sig_b(v)
  return F.slow_sig(v) .. "|" .. (v.hold and "H" or "-") .. (v.dur or 0) .. (Z.sigv or "") .. (Z.bufv or "") .. (v.mu and "M" or "")
end

function F.live_b()
  local m = F.a_metrics()
  local v = F.view()
  local msig = F.meter_sig_b(v, m)
  if msig ~= Z.meter_sig then
    F.begin(); F.meters_draw_b(m, v); F.finish(Z.live, 22); Z.meter_sig = msig
  end
  local lsig = string.format("%s%s%s%s%s%s", v.hold and 1 or 0, v.mu and 1 or 0, v.live and 1 or 0, Z.pulse and 1 or 0,
    Z.help_open and 1 or 0, Z.bank_hot or "-")
  local rsig = F.roll_sig()
  local nsig = F.tk_sig(m, v) .. "|" .. lsig .. rsig
  if nsig ~= Z.needle_sig then
    -- Ticker and telltale bank share one overlay (a sixth overlay never reached the screen).
    F.begin(); F.tk_emit(m, v); F.lamp_draw(m, v); F.finish(Z.needle, 24); Z.needle_sig = nsig
  end
  local ssig = F.slow_sig_b(v) .. rsig
  if ssig ~= Z.slow_sig then
    F.begin(); F.slow_draw_b(m, v); F.finish(Z.slow, 25); Z.slow_sig = ssig
  end
  F.rem_layer(v)
  F.pulse_sync(v.hold or v.live)
end

function F.pulse_sync(need)
  if need and not Z.pulse_t then
    Z.pulse_t = mp.add_periodic_timer(0.7, function()
      Z.pulse = not Z.pulse
      if Z.active and Z.visible and not Z.modal then F.paint() end
    end)
  elseif not need and Z.pulse_t then
    Z.pulse_t:kill(); Z.pulse_t = nil; Z.pulse = true
  end
end

function F.live_a()
  local m = F.a_metrics()
  local v = F.view()
  local msig = F.meter_sig(v, m)
  if msig ~= Z.meter_sig then
    F.begin()
    F.meters_draw(m, v)
    F.finish(Z.live, 22)
    Z.meter_sig = msig
  end
  local nsig = F.needle_sig(m, v)
  if nsig ~= Z.needle_sig then
    F.begin()
    F.needle(m, v)
    F.finish(Z.needle, 24)
    Z.needle_sig = nsig
  end
  local ssig = F.slow_sig(v)
  if ssig ~= Z.slow_sig then
    F.begin()
    F.slow_draw(m, v)
    F.finish(Z.slow, 25)
    Z.slow_sig = ssig
  end
end

function F.with_hold(fn)
  local s, ox, oy, pt = Z.s, Z.ox, Z.oy, Z.port
  Z.port = false
  if Z.fs and Z.sw and Z.sw >= 64 then
    Z.s = math.min(Z.sw / 1600, Z.sh / 900)
    Z.ox = (Z.sw - 1600 * Z.s) / 2
    Z.oy = (Z.sh - 900 * Z.s) / 2
  end
  fn()
  Z.s, Z.ox, Z.oy, Z.port = s, ox, oy, pt
end

function F.layout_a()
  local m = F.a_metrics()
  local b = Z.b
  b.band = F.box(m.bx, m.by, 1480, 242, "chrome")
  b.console = F.box(m.hx0, m.hy0, m.hx1 - m.hx0, m.hy1 - m.hy0, "chrome")
  b.vol = F.box(m.bx + 310, m.by + 14, 60, 214, "vol", "vol")
  b.speed = F.box(m.bx + 1088, m.by + 14, 60, 214, "spd")
  b.shift = F.box(m.sx0, m.py - 4, m.sw, 24, "seek", "seek")
  local i = 1
  while i <= #m.keys do
    local k = m.keys[i]
    b[k.id] = F.box(k.x, k.y, k.w, k.h, k.id)
    i = i + 1
  end
  local caps = F.cap_list()
  local cw, ch, gp = 51, 50, 5
  i = 1
  while i <= #caps do
    local id = caps[i][1]
    local col = (i - 1) % 4
    local row = math.floor((i - 1) / 4)
    local x = m.cx0 + 11 + col * (cw + gp)
    local y = m.cy0 + 28 + row * (ch + gp)
    if id == "live" then
      b.live = F.box(x, y, cw, ch, nil)
    elseif id == "helpcap" then
      b.helpcap = F.box(x, y, cw, ch, "help")
    else
      b[id] = F.box(x, y, cw, ch, id)
    end
    i = i + 1
  end
  if m.fs then
    b.title = F.box(18, 12, m.W - 36, 110, "chrome")
    b.fsvol = F.box(20, 150, 66, 640, "vol", Z.sysvol_tower and "sysvol" or "vol")
    b.pos = F.box(m.W - 86, 150, 66, 640, "seek", "rem")
  else
    b.title = F.box(24, 22, 1352, 40, "chrome")
    b.new = F.box(1390, 22, 90, 40, "new")
    b.help = F.box(1490, 22, 86, 40, "help")
  end
  if Z.paused and not Z.demo then
    b.hold = F.box(450, 548, 700, 156, "chrome")
    b.hold.hold1600 = true
  end
end

function F.mock_audio(t, n)
  n = n or 28
  local kick = math.max(0, math.sin(t * 2 * math.pi * 1.9))
  kick = kick ^ 5
  local bands = {}
  local i = 0
  while i < n do
    local f = i / (n - 1)
    local tilt = 0.95 * math.exp(-1.7 * f) + 0.10
    local m1 = 0.5 + 0.5 * math.sin(t * (2.3 + i * 0.41) + i * 1.9)
    local m2 = 0.5 + 0.5 * math.sin(t * (6.1 + i * 0.13) + i * 0.7)
    local vv = tilt * (0.30 + 0.42 * m1 + 0.28 * m2) * (0.72 + 0.55 * kick * (1 - f * 0.8))
    if vv < 0.03 then vv = 0.03 elseif vv > 1 then vv = 1 end
    bands[i + 1] = vv
    i = i + 1
  end
  return bands
end

function F.mock_level(t)
  local b = F.mock_audio(t, 28)
  local lo, hi = 0, 0
  local i = 1
  while i <= 10 do lo = lo + b[i]; i = i + 1 end
  while i <= 28 do hi = hi + b[i]; i = i + 1 end
  lo, hi = lo / 10, hi / 18
  local v = 0.12 + 0.95 * (0.62 * lo + 0.38 * hi) * 1.15
  if v < 0.05 then v = 0.05 elseif v > 1 then v = 1 end
  return v
end

function F.mock_peaks(t, n)
  n = n or 28
  local pk, k = {}, 0
  local i = 1
  while i <= n do pk[i] = 0; i = i + 1 end
  while k * 0.05 <= 0.9 do
    local tt = t - k * 0.05
    local b = F.mock_audio(tt, n)
    local decay = 1 - 0.55 * (k * 0.05 / 0.9)
    i = 1
    while i <= n do
      local vv = b[i] * decay
      if vv > pk[i] then pk[i] = vv end
      i = i + 1
    end
    k = k + 1
  end
  return pk
end

function F.mock_lpeak(t)
  local p, k = 0, 0
  while k * 0.05 <= 1.2 do
    local vv = F.mock_level(t - k * 0.05) * (1 - 0.5 * (k * 0.05 / 1.2))
    if vv > p then p = vv end
    k = k + 1
  end
  return p
end

function F.demo_ensure()
  if Z.demo_ready then return end
  local t = 0.1316 + 3 * 0.5263
  Z.demo_bands = F.mock_audio(t, 28)
  Z.demo_peaks = F.mock_peaks(t, 28)
  Z.demo_level = F.mock_level(t)
  Z.demo_lpeak = F.mock_lpeak(t)
  Z.demo_ready = true
end

-- 1.2.1: run the meter graph single-threaded. libavfilter's default slice threading wakes a pool of
-- worker threads for every small audio frame inside mpv; astats then cost ~4x what it costs inline.
F.AF_OPTS = ":o=[threads=1,thread_type=0]"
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
  local hz = { 60, 150, 400, 1000, 2400, 6000, 12000, 16000 }
  -- 2048-sample frames (about 43-47 ms, so 21-23 meter updates a second, above the 14 Hz paint).
  -- Samples pass through untouched; fewer, larger frames halve mpv's per-frame filter overhead.
  local parts = {
    "asetnsamples=n=2048:p=0,asplit=2[main][side]",
    "[side]" .. mono .. ",asplit=8[s0][s1][s2][s3][s4][s5][s6][s7]",
  }
  local ins = "[main]"
  local i = 1
  while i <= 8 do
    parts[#parts + 1] = string.format("[s%d]bandpass=f=%d:width_type=o:w=1[b%d]", i - 1, hz[i], i - 1)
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

function F.interp8(src, n)
  local out = {}
  local i = 0
  while i < n do
    local x = (n <= 1) and 0 or (i * 7 / (n - 1))
    local i0 = math.floor(x)
    local i1 = i0 + 1
    if i1 > 7 then i1 = 7 end
    local f = x - i0
    local a = src[i0 + 1] or 0
    local b = src[i1 + 1] or a
    out[i + 1] = a + (b - a) * f
    i = i + 1
  end
  return out
end

function F.hold_peak(pk, pkt, v, now, hold)
  if v >= (pk or 0) then return v, now end
  if now - (pkt or now) < hold then return pk, pkt end
  return pk + (v - pk) * 0.45, pkt
end
function F.hold_panel(b)
  F.cham_fill(b.x, b.y, b.x + b.w, b.y + b.h, 8, Z.GLASS, F.opa(220))
  F.cham_stroke(b.x, b.y, b.x + b.w, b.y + b.h, 8, Z.LINE, 0)
  F.txt(b.x + 16, b.y + 22, "TURBO", Z.FONT_SB, 14, Z.AMB, 4, 1)
  F.txt(b.x + 120, b.y + 22, "SYSTEM", Z.FONT_M, 12, Z.PHD, 4, 1)
  F.txt(b.x + b.w - 16, b.y + 22, "HOLD", Z.FONT_SB, 16, Z.RED, 6, 1.2)
  local names = { "CPU", "TEMP", "MEM", "FAN" }
  local keys = { "cpu", "temp", "mem", "fan" }
  local slot = (b.w - 24) / 4
  local i = 1
  while i <= 4 do
    local x = b.x + 12 + (i - 1) * slot
    F.txt(x, b.y + 52, names[i], Z.FONT_M, 11, Z.AMB, 4, 1)
    local v = Z.host and Z.host[keys[i]]
    local text = v and string.format("%02d", math.floor(v + 0.5)) or "--"
    F.digits_hold(x, b.y + 64, 36, text, Z.PH, Z.OLV)
    i = i + 1
  end
end

function F.go_flash()
  if Z.demo then return end
  if not Z.go_until or mp.get_time() >= Z.go_until then return end
  local x, y, w, h = 700, 390, 200, 100
  F.cham_fill(x, y, x + w, y + h, 8, Z.GLASS, F.opa(210))
  F.cham_stroke(x, y, x + w, y + h, 8, Z.PH, 0)
  F.rect_stroke(x + 10, y + 10, x + w - 10, y + h - 10, Z.PH, 2)
  F.txt(x + w / 2, y + h / 2, "GO", Z.FONT_V, 54, Z.PH, 5, 2)
end

function F.layout()
  Z.b = {}
  F.layout_a()
  if Z.v13 then
    F.layout_b()
    F.layout_shared()
  end
  F.screen_map()
end

function F.screen_map()
  local n = 0
  for i = 1, #Z.order do
    local name = Z.order[i]
    local box = Z.b[name]
    if box and box.w and box.w > 0 and box.id then
      n = n + 1
      local s = Z.slots[n]
      if not s then s = {}; Z.slots[n] = s end
      local dk = (not box.screen) and box.y and box.y >= 400 and F.dk_push()
      local x, y, w, h = F.sr(box)
      if dk then F.dk_pop() end
      s.x, s.y, s.w, s.h = x, y, w, h
      s.id, s.drag, s.name = box.id, box.drag, name
      Z.screen[name] = s
    else
      Z.screen[name] = nil
    end
  end
  local old = Z.hitn or 0
  for i = n + 1, old do Z.slots[i] = nil end
  Z.hitn = n
end

function F.hit_at(x, y)
  if Z.drag then return Z.drag end
  if not Z.visible or Z.modal then return nil end
  for i = 1, Z.hitn or 0 do
    local r = Z.slots[i]
    if x >= r.x and y >= r.y and x < r.x + r.w and y < r.y + r.h then return r end
  end
  return nil
end

function F.pointer_on_dash()
  local m = mp.get_property_native("mouse-pos")
  if type(m) ~= "table" or not m.hover then return false end
  local x, y = m.x or 0, m.y or 0
  local names = { "title", "band", "hold", "fsvol", "pos", "vtape", "ttape", "help" }
  for i = 1, #names do
    local r = Z.screen[names[i]]
    if r and x >= r.x and y >= r.y and x < r.x + r.w and y < r.y + r.h then return true end
  end
  return false
end

function F.host_num(v, scale)
  if not v then return nil end
  v = v / (scale or 1)
  if v < 0 then v = 0 elseif v > 99 then v = 99 end
  return v
end

-- 1.3.5: find the CPU package temperature sensor once and cache its sysfs path.
-- 1.3.4 only opened thermal_zone0..7 and took the first zone as a fallback. On this XPS
-- x86_pkg_temp is thermal_zone10, so it fell back to zone 0 (INT3400 Thermal, a fixed 20 C).
-- Order: thermal zone typed x86_pkg_temp, hwmon coretemp "Package id 0", thermal zone typed
-- TCPU, thermal zone typed acpitz. Zones are listed by name, so no index is assumed.
local TEMP = { done = false, path = nil }

local function sysfs_line(path)
  local f = io.open(path, "r")
  if not f then return nil end
  local s = f:read("*l")
  f:close()
  return s
end

local function sysfs_list(root, prefix)
  local out = {}
  local names = utils.readdir and utils.readdir(root)
  if type(names) == "table" then
    for i = 1, #names do
      local n = names[i]
      if type(n) == "string" and n:match("^" .. prefix .. "%d+$") then out[#out + 1] = root .. "/" .. n end
    end
  end
  if #out == 0 then
    for i = 0, 31 do out[#out + 1] = root .. "/" .. prefix .. i end
  end
  return out
end

local function temp_ok(path)
  local v = tonumber(sysfs_line(path) or "")
  return v ~= nil and v > 0 and v < 150000
end

function F.temp_path()
  if TEMP.done then return TEMP.path end
  TEMP.done = true
  local zones = {}
  for _, z in ipairs(sysfs_list("/sys/class/thermal", "thermal_zone")) do
    local typ = sysfs_line(z .. "/type")
    if typ and temp_ok(z .. "/temp") then zones[#zones + 1] = { typ = typ:lower(), path = z .. "/temp" } end
  end
  local function zone(want)
    for _, z in ipairs(zones) do
      if z.typ == want then return z.path end
    end
  end
  local p = zone("x86_pkg_temp")
  if not p then
    for _, h in ipairs(sysfs_list("/sys/class/hwmon", "hwmon")) do
      if (sysfs_line(h .. "/name") or ""):lower() == "coretemp" then
        for t = 1, 48 do
          local lab = sysfs_line(h .. "/temp" .. t .. "_label")
          if lab and lab:lower() == "package id 0" and temp_ok(h .. "/temp" .. t .. "_input") then
            p = h .. "/temp" .. t .. "_input"
            break
          end
        end
      end
      if p then break end
    end
  end
  p = p or zone("tcpu") or zone("acpitz")
  TEMP.path = p
  return p
end

function F.temp_read()
  local p = F.temp_path()
  if not p then return nil end
  local v = tonumber(sysfs_line(p) or "")
  if not v or v <= 0 then return nil end
  return v / 1000
end

local FANMAX -- 1.3.6: fan max RPM, resolved once

function F.host_read()
  -- Sandbox proof hook only. Unset, the real /proc readings are unchanged.
  if os.getenv("OMARAPTOR_SANDBOX") == "1" then
    local spec = os.getenv("OMARAPTOR_ZX_HOST")
    if spec and spec ~= "" then
      local host = Z.host or {}
      Z.host = host
      local keys = { "cpu", "temp", "mem", "fan" }
      local i = 1
      for num in spec:gmatch("[^,%s]+") do
        local v = tonumber(num)
        if keys[i] and v then host[keys[i]] = v end
        i = i + 1
      end
      return
    end
  end
  local host = Z.host or {}
  Z.host = host
  local f = io.open("/proc/stat", "r")
  if f then
    local line = f:read("*l") or ""
    f:close()
    local nums, n = {}, 0
    for num in line:gmatch("%d+") do n = n + 1; nums[n] = tonumber(num) or 0 end
    if n >= 4 then
      local idle = (nums[4] or 0) + (nums[5] or 0)
      local tot = 0
      for i = 1, n do tot = tot + nums[i] end
      if host.tot and tot > host.tot then
        local dt = tot - host.tot
        local di = idle - (host.idle or 0)
        local pct = (1 - di / dt) * 100
        if pct < 0 then pct = 0 elseif pct > 100 then pct = 100 end
        host.cpu = pct
      end
      host.idle, host.tot = idle, tot
    end
  end
  f = io.open("/proc/meminfo", "r")
  if f then
    local tot, avail = 0, 0
    for line in f:lines() do
      local k, v = line:match("^(%w+):%s+(%d+)")
      if k == "MemTotal" then tot = tonumber(v) or 0 end
      if k == "MemAvailable" then avail = tonumber(v) or 0 end
    end
    f:close()
    if tot > 0 then
      local pct = (1 - avail / tot) * 100
      if pct < 0 then pct = 0 elseif pct > 100 then pct = 100 end
      host.mem = pct
    end
  end
  -- 1.3.5: CPU temperature from the sensor path resolved once (see F.temp_path).
  local t = F.temp_read()
  if t then host.temp = t end
  for hn = 0, 7 do
    local got = false
    for n = 1, 4 do
      local ff = io.open("/sys/class/hwmon/hwmon" .. hn .. "/fan" .. n .. "_input", "r")
      if ff then
        local rpm = tonumber(ff:read("*l") or "") or 0
        ff:close()
        -- 1.3.6: scale against the fan's real max RPM (fan*_max on this hwmon, else on any
        -- hwmon, since dell_ddv reports RPM but no max), falling back to 4800.
        local fmax = FANMAX
        if not fmax then
          local function rd(path)
            local mf = io.open(path, "r")
            if not mf then return nil end
            local v = tonumber(mf:read("*l") or "")
            mf:close()
            return v and v > 0 and v or nil
          end
          fmax = rd("/sys/class/hwmon/hwmon" .. hn .. "/fan" .. n .. "_max")
          for mh = 0, 7 do
            if fmax then break end
            for mn = 1, 4 do
              fmax = rd("/sys/class/hwmon/hwmon" .. mh .. "/fan" .. mn .. "_max")
              if fmax then break end
            end
          end
          fmax = fmax or 4800
          FANMAX = fmax
        end
        host.fan = math.max(0, math.min(99, rpm / fmax * 100))
        got = true
        break
      end
    end
    if got then break end
  end
end

function F.audio_zero()
  local i = 1
  while i <= 28 do
    Z.bands[i] = 0
    Z.peaks[i] = 0
    i = i + 1
  end
  Z.level, Z.lv_l, Z.lv_r, Z.lpeak = 0, 0, 0, 0
  Z.aud_zero = true
end

function F.sample_audio()
  -- Frozen and demo frames keep the picture the harness asked for, including
  -- while the file itself is paused.
  if Z.frozen or Z.demo then return end
  local now = mp.get_time()
  if now - (Z.aud_t or 0) < 0.03 then return end
  Z.aud_t = now
  local mute = mp.get_property_bool("mute")
  local paused = mp.get_property_bool("pause") or mp.get_property_bool("paused-for-cache")
  if mute or paused then
    if not Z.aud_zero then F.audio_zero() end
    return
  end
  Z.aud_zero = false
  local nch = Z.af_nch or mp.get_property_number("audio-params/channel-count") or 2
  if nch ~= 1 and nch ~= 2 and nch ~= 6 then nch = 2 end
  local md = mp.get_property_native("af-metadata/zxband")
  local approx = false
  if type(md) ~= "table" then
    md = mp.get_property_native("af-metadata/ytfeq")
    approx = true
  end
  Z.af_approx = approx
  if type(md) ~= "table" then
    F.audio_zero()
    Z.aud_zero = false
    return
  end
  local function db_of(key)
    return tonumber(md[key])
  end
  local function power(db)
    if not db or db ~= db or db < -90 then return 0 end
    return 10 ^ (db / 10)
  end
  if approx then
    Z.level = F.db01(db_of("lavfi.astats.Overall.RMS_level"))
    Z.lv_l = F.db01(db_of("lavfi.astats.1.Peak_level") or db_of("lavfi.astats.1.RMS_level"))
    local rp = db_of("lavfi.astats.2.Peak_level") or db_of("lavfi.astats.2.RMS_level")
    Z.lv_r = rp and F.db01(rp) or Z.lv_l
    local i = 1
    while i <= 28 do Z.bands[i] = 0; i = i + 1 end
  else
    local acc, i = 0, 1
    while i <= nch do
      acc = acc + power(db_of("lavfi.astats." .. i .. ".RMS_level"))
      i = i + 1
    end
    local level_db = -120
    if acc > 0 then level_db = 10 * (math.log(acc / nch) / math.log(10)) end
    Z.level = F.db01(level_db)
    Z.lv_l = F.db01(db_of("lavfi.astats.1.RMS_level"))
    if nch >= 2 then Z.lv_r = F.db01(db_of("lavfi.astats.2.RMS_level"))
    else Z.lv_r = Z.lv_l end
    local raw = {}
    i = 1
    while i <= 8 do
      raw[i] = F.db01(db_of("lavfi.astats." .. (nch + i) .. ".RMS_level"))
      i = i + 1
    end
    Z.bands = F.interp8(raw, 28)
    if os.getenv("OMARAPTOR_ZX_AUDIOLOG") == "1" and now - (Z.alog_t or 0) > 0.08 then
      Z.alog_t = now
      local parts = { string.format("%.4f", Z.level or 0) }
      i = 1
      while i <= 8 do
        parts[#parts + 1] = string.format("%.4f", raw[i] or 0)
        i = i + 1
      end
      local path = (os.getenv("XDG_RUNTIME_DIR") or "/tmp") .. "/zx-audio.csv"
      local f = io.open(path, "a")
      if f then f:write(table.concat(parts, ","), "\n"); f:close() end
    end
  end
  local i = 1
  while i <= 28 do
    local pk, pkt = F.hold_peak(Z.peaks[i], Z.pk_t[i], Z.bands[i] or 0, now, 0.9)
    Z.peaks[i], Z.pk_t[i] = pk, pkt
    i = i + 1
  end
  Z.lpeak, Z.lpeak_t = F.hold_peak(Z.lpeak, Z.lpeak_t, Z.level or 0, now, 1.2)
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

function F.af_light()
  -- set_property_native stores a bare string. The string getter JSON-quotes
  -- it, so "light" and "\"light\"" both count. The observer caches the native
  -- value because a paused dash has no tick to poll.
  if Z.hud_mode == "light" then return true end
  local v = mp.get_property_native("user-data/omaraptor-hud-mode")
  if v == "light" then return true end
  v = tostring(mp.get_property("user-data/omaraptor-hud-mode") or "")
  return v == "light" or v == '"light"'
end

-- Same graph the HUD installs. 300ZX removes it while @zxband is up so the
-- play bench is not running two meters, and puts it back when @zxband leaves.
local YT_AF = "@ytfeq:lavfi=[astats=metadata=1:reset=2:measure_perchannel=Peak_level:measure_overall=RMS_level]"

function F.ytfeq_steal()
  if F.af_has("ytfeq") then
    mp.commandv("af", "remove", "@ytfeq")
    Z.ytfeq_stolen = true
  end
end

function F.ytfeq_restore()
  if not Z.ytfeq_stolen then return end
  if F.af_light() then return end
  Z.ytfeq_stolen = false
  if F.af_has("ytfeq") then return end
  mp.commandv("af", "add", YT_AF)
end

function F.af_ensure()
  if Z.noaf then
    Z.own_af = false
    return
  end
  local n = mp.get_property_number("audio-params/channel-count") or 0
  if n < 1 then return end
  if n ~= 1 and n ~= 2 and n ~= 6 then n = 2 end
  if Z.own_af and Z.af_nch == n and F.af_has("zxband") then
    F.ytfeq_steal()
    return
  end
  if F.af_has("zxband") then mp.commandv("af", "remove", "@zxband") end
  mp.commandv("af", "add", "@zxband:lavfi=[" .. F.af_graph(n) .. "]" .. F.AF_OPTS)
  Z.own_af = F.af_has("zxband") and true or false
  Z.af_nch = n
  if Z.own_af then F.ytfeq_steal() else Z.af_fail = true end
end

function F.af_drop()
  if F.af_has("zxband") then mp.commandv("af", "remove", "@zxband") end
  Z.own_af = false
  F.ytfeq_restore()
end

function F.af_sync()
  local need = Z.active and Z.visible and not Z.modal and not F.af_light()
    and not mp.get_property_bool("pause")
    and not mp.get_property_bool("idle-active")
  if need then F.af_ensure() else F.af_drop() end
end

function F.sysvol_now()
  local d = mp.get_property_native("user-data/omaraptor-sysvol")
  if type(d) == "table" and tonumber(d.shown) then
    return tonumber(d.shown), d.muted and true or false
  end
  return Z.sys_vol or 0, Z.sys_mute and true or false
end

function F.on_sysvol(_, d)
  if not Z.active or not Z.visible or Z.painting or not Z.sysvol_tower then return end
  if type(d) ~= "table" then return end
  local key = tostring(d.shown) .. (d.muted and "m" or "u")
  if key == Z.sysvol_key then return end
  Z.sysvol_key = key
  if Z.fs then F.paint() end
end

function F.sys_parse(out)
  if not out then return nil end
  local v = tonumber(out:match("Volume:%s*([%d.]+)"))
  if not v then return nil end
  local vol = math.floor(v * 100 + 0.5)
  if vol < 0 then vol = 0 elseif vol > 100 then vol = 100 end
  return vol, out:find("[MUTED]", 1, true) ~= nil
end

function F.sys_poll()
  if Z.sys_hold and mp.get_time() < Z.sys_hold then return end
  mp.command_native_async({
    name = "subprocess", playback_only = false, capture_stdout = true,
    args = { "wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@" },
  }, function(success, res)
    if not success or not res or not Z.active then return end
    if Z.sys_hold and mp.get_time() < Z.sys_hold then return end
    local vol, muted = F.sys_parse(res.stdout or "")
    if not vol then return end
    if vol == Z.sys_vol and muted == Z.sys_mute then return end
    Z.sys_vol, Z.sys_mute = vol, muted
    if Z.visible then F.paint() end
  end)
end

function F.sys_apply(vol, final)
  vol = math.max(0, math.min(100, math.floor((vol or 0) + 0.5)))
  Z.sys_vol, Z.sys_mute = vol, false
  Z.sys_hold = mp.get_time() + 0.4
  local now = mp.get_time()
  if not final and vol == Z.sys_sent and now - (Z.sys_sent_t or 0) < 0.08 then return end
  Z.sys_sent, Z.sys_sent_t = vol, now
  mp.command_native_async({
    name = "subprocess", playback_only = false, detach = true,
    args = { "wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "0" },
  }, function() end)
  mp.command_native_async({
    name = "subprocess", playback_only = false, detach = true,
    args = { "wpctl", "set-volume", "-l", "1.0", "@DEFAULT_AUDIO_SINK@", string.format("%d%%", vol) },
  }, function() end)
  if Z.visible then F.paint() end
end

function F.sys_nudge(delta)
  F.sys_apply((F.sysvol_now() or 0) + (tonumber(delta) or 0), true)
end

function F.sys_start()
  if Z.sys_timer then return end
  F.sys_poll()
  Z.sys_timer = mp.add_periodic_timer(1.0, function()
    if Z.visible and not Z.modal and Z.active then F.sys_poll() end
  end)
end

function F.sys_stop()
  if Z.sys_timer then Z.sys_timer:kill(); Z.sys_timer = nil end
end

function F.pvol_apply(v)
  v = math.max(0, math.min(100, math.floor((v or 0) + 0.5)))
  mp.set_property_number("volume", v)
end

function F.speed_step(dir)
  local cur = mp.get_property_number("speed") or 1
  local best = 1
  for i = 1, #Z.speeds do
    if math.abs(Z.speeds[i] - cur) < math.abs(Z.speeds[best] - cur) then best = i end
  end
  local j = best + dir
  if j < 1 then j = 1 elseif j > #Z.speeds then j = #Z.speeds end
  mp.set_property_number("speed", Z.speeds[j])
end

function F.mode_path()
  local base = os.getenv("XDG_STATE_HOME")
  if not base or base == "" then base = (os.getenv("HOME") or "/tmp") .. "/.local/state" end
  return base .. "/omaraptor", base .. "/omaraptor/300zx-mode"
end

function F.mode_read()
  local _, path = F.mode_path()
  local f = io.open(path, "r")
  if not f then Z.mode = "RACE"; return end
  local s = (f:read("*l") or ""):upper()
  f:close()
  Z.mode = (s == "CRUISE") and "CRUISE" or "RACE"
end

function F.mode_write()
  local dir, path = F.mode_path()
  if utils and utils.subprocess then
    utils.subprocess({ args = { "mkdir", "-p", dir }, playback_only = false, cancellable = false })
  end
  local f = io.open(path, "w")
  if f then f:write(Z.mode, "\n"); f:close() end
end

function F.set_mode(mode)
  if mode ~= "RACE" and mode ~= "CRUISE" then return end
  if mode == Z.mode then return end
  Z.mode = mode
  Z.chrome_key = ""
  F.mode_write()
  if Z.visible then F.paint() end
end

function F.toggle_mode()
  F.set_mode(Z.mode == "RACE" and "CRUISE" or "RACE")
end

-- 1.4.1: gauge set. Saved next to 300zx-mode, default music.
function F.gauge_path()
  local dir = F.mode_path()
  return dir, dir .. "/300zx-gauges"
end

function F.gauge_read()
  local _, path = F.gauge_path()
  local f = io.open(path, "r")
  local s = f and (f:read("*l") or ""):lower() or ""
  if f then f:close() end
  Z.gmode = (s == "system") and "system" or "music"
end

function F.gauge_write()
  local dir, path = F.gauge_path()
  local f = io.open(path, "w")
  if not f and utils and utils.subprocess then
    utils.subprocess({ args = { "mkdir", "-p", dir }, playback_only = false, cancellable = false })
    f = io.open(path, "w")
  end
  if f then f:write(Z.gmode, "\n"); f:close() end
end

-- System readings are read only while the system set is on screen (see F.tick, F.host_refresh).
-- Music values are computed only while the music set is on screen (see F.view).
function F.gauge_set(g)
  if (g ~= "music" and g ~= "system") or g == Z.gmode then return end
  Z.gmode = g
  Z.mus, Z.mpk, Z.mpk_t, Z.mus_t, Z.mrd, Z.mrd_t = nil, nil, nil, nil, nil, nil
  Z.host = nil
  if Z.host_once then Z.host_once:kill(); Z.host_once = nil end
  Z.chrome_key = ""
  Z.meter_sig = nil
  F.gauge_write()
  if g == "system" and Z.visible then F.host_refresh() end
  F.timer_pub()
end

function F.gauge_toggle()
  F.gauge_set(Z.gmode == "system" and "music" or "system")
end

-- 1.4.2: clock format for the top-bar info strip. Saved as 300zx-clock ("12" default, or "24"). D flips it.
function F.clock_read()
  local dir = F.mode_path()
  local f = io.open(dir .. "/300zx-clock", "r")
  local s = f and (f:read("*l") or "") or ""
  if f then f:close() end
  Z.clk24 = (s == "24")
end

function F.clock_toggle()
  Z.clk24 = not Z.clk24
  local dir = F.mode_path()
  local path = dir .. "/300zx-clock"
  local f = io.open(path, "w")
  if not f and utils and utils.subprocess then
    utils.subprocess({ args = { "mkdir", "-p", dir }, playback_only = false, cancellable = false })
    f = io.open(path, "w")
  end
  if f then f:write(Z.clk24 and "24" or "12", "\n"); f:close() end
  Z.ik_sec = nil
end

-- 1.4.2: while paused there is no 14 Hz timer, so a 2 s timer keeps the clock honest. It only repaints
-- when the strip text changed (the needle layer is signature-gated), and it runs only on a visible dash.
function F.ik_slow(on)
  if on then
    if not Z.ik_timer then
      Z.ik_timer = mp.add_periodic_timer(1, function()
        if Z.active and Z.visible and not Z.modal and not Z.noboot then F.paint() end
      end)
    end
  elseif Z.ik_timer then
    Z.ik_timer:kill(); Z.ik_timer = nil
  end
end

-- One read now, one 0.4 s later, so CPU % has a baseline and a paused dash still fills in.
function F.host_refresh()
  if Z.gmode ~= "system" or Z.noboot or Z.host_once then return end
  F.host_read()
  Z.host_t = mp.get_time()
  Z.host_once = mp.add_timeout(0.4, function()
    Z.host_once = nil
    if Z.gmode == "system" and Z.visible and not Z.noboot then
      F.host_read()
      Z.host_t = mp.get_time()
      F.paint()
    end
    F.timer_pub()
  end)
end

function F.mark_visible()
  pcall(function()
    mp.set_property("user-data/omaraptor-300zx-visible", Z.visible and "true" or "false")
  end)
end

function F.overlays_make()
  if Z.chrome then return end
  Z.chrome = mp.create_osd_overlay("ass-events")
  Z.live = mp.create_osd_overlay("ass-events")
  Z.mask = mp.create_osd_overlay("ass-events")
  Z.needle = mp.create_osd_overlay("ass-events")
  Z.slow = mp.create_osd_overlay("ass-events")
  Z.chrome.z = 21
  Z.live.z = 22
  Z.mask.z = 23
  Z.needle.z = 24
  Z.slow.z = 25
end

function F.overlay_drop(ov)
  if not ov then return end
  ov:remove()
  -- remove() leaves the cached ASS. finish() would treat that as unchanged
  -- and never put the overlay back.
  ov.data = nil
  ov._zx_z = nil
  ov._zx_due = false
end

function F.overlays_off()
  F.overlay_drop(Z.chrome)
  F.overlay_drop(Z.live)
  F.overlay_drop(Z.mask)
  F.overlay_drop(Z.needle)
  F.overlay_drop(Z.slow)
  Z.chrome_key = ""
  Z.meter_sig, Z.slow_sig, Z.needle_sig, Z.lamp_sig, Z.rem_sig = nil, nil, nil, nil, nil
  Z.layout_key = nil
end

function F.wheel_off()
  Z.wheel_zone = nil
  Z.hover_zone = nil
  pcall(function() mp.input_disable_section("zx-wheel") end)
end

function F.wheel_sync()
  local zone = Z.hover_zone
  if zone == Z.wheel_zone then return end
  Z.wheel_zone = zone
  if not zone or not Z.screen[zone] then
    pcall(function() mp.input_disable_section("zx-wheel") end)
    return
  end
  local r = Z.screen[zone]
  mp.set_mouse_area(r.x, r.y, r.x + r.w, r.y + r.h, "zx-wheel")
  mp.input_enable_section("zx-wheel", "force")
end

function F.zone_has(name, x, y)
  local r = Z.screen[name]
  return r and x >= r.x and y >= r.y and x < r.x + r.w and y < r.y + r.h
end

function F.pick_zone(x, y)
  Z.hover_zone = nil
  if F.zone_has("vol", x, y) then Z.hover_zone = "vol"; return end
  if F.zone_has("fsvol", x, y) then Z.hover_zone = "fsvol"; return end
  if F.zone_has("console", x, y) then Z.hover_zone = "console" end
end

function F.wheel(d)
  if not Z.active or not Z.visible then return end
  if Z.wheel_zone == "fsvol" and Z.sysvol_tower then
    F.sys_nudge(d)
  elseif Z.wheel_zone == "vol" or Z.wheel_zone == "fsvol" then
    F.pvol_apply((mp.get_property_number("volume") or 100) + d)
  elseif Z.wheel_zone == "console" then
    if Z.v13 then F.pvol_apply((mp.get_property_number("volume") or 100) + d) else F.sys_nudge(d) end
  end
end

function F.arm_hide(secs)
  if Z.hide_t then Z.hide_t:kill(); Z.hide_t = nil end
  if Z.paused or Z.pinned or Z.modal or not Z.visible then return end
  Z.hide_t = mp.add_timeout(secs or 7, function()
    Z.hide_t = nil
    if not Z.active or Z.drag or Z.paused or Z.pinned or Z.modal then return end
    if F.pointer_on_dash() then F.arm_hide(7); return end
    F.hide()
  end)
end

function F.flush_arm()
  if Z.flush_timer or not Z.active or not Z.visible then return end
  Z.flush_timer = mp.add_periodic_timer(1.0, F.flush)
end

function F.flush_stop()
  if not Z.flush_timer then return end
  Z.flush_timer:kill()
  Z.flush_timer = nil
end

function F.timer_pub()
  local n = 0
  if Z.timer then n = n + 1 end
  if Z.flush_timer then n = n + 1 end
  if Z.sys_timer then n = n + 1 end
  if Z.pulse_t then n = n + 1 end
  if Z.hide_t then n = n + 1 end
  if Z.submit_t then n = n + 1 end
  if Z.paint_arm then n = n + 1 end
  if Z.host_once then n = n + 1 end
  if Z.flash_arm then n = n + 1 end
  pcall(function() mp.set_property("user-data/omaraptor-300zx-timers", tostring(n)) end)
end

function F.paint_later()
  if Z.paint_arm then return end
  -- The skin property is published at script load. This timer only has to
  -- leave activate before the bloom, and timeout(0) still runs on this turn,
  -- after the bench has already observed the property.
  Z.paint_arm = mp.add_timeout(0, function()
    Z.paint_arm = nil
    Z.defer_paint = false
    if Z.active and Z.visible and not Z.modal and not Z.noboot then F.paint() end
    F.timer_pub()
  end)
end

function F.show()
  if not Z.active or Z.modal or Z.noboot then return end
  F.overlays_make()
  local was = Z.visible
  Z.visible = true
  F.mark_visible()
  F.retune()
  F.sys_start()
  F.af_sync()
  F.flush_arm()
  if not was then
    F.host_refresh()
    F.paint()
  end
  F.timer_pub()
end

function F.hide()
  Z.visible = false
  Z.drag = nil
  if Z.hide_t then Z.hide_t:kill(); Z.hide_t = nil end
  if Z.paint_arm then Z.paint_arm:kill(); Z.paint_arm = nil end
  Z.defer_paint = false
  -- Drop a parked overlay submit. A hidden dash does not keep libass rasterizing.
  if Z.submit_t then Z.submit_t:kill(); Z.submit_t = nil end
  if Z.flash_arm then Z.flash_arm:kill(); Z.flash_arm = nil end
  if Z.host_once then Z.host_once:kill(); Z.host_once = nil end
  if Z.host then Z.host.tot, Z.host.idle = nil, nil end   -- the next CPU % starts a fresh baseline
  if Z.chrome then Z.chrome._zx_due = false end
  if Z.live then Z.live._zx_due = false end
  if Z.mask then Z.mask._zx_due = false end
  if Z.needle then Z.needle._zx_due = false end
  if Z.slow then Z.slow._zx_due = false end
  F.pulse_sync(false)
  F.overlays_off()
  F.wheel_off()
  F.sys_stop()
  F.af_drop()
  F.flush_stop()
  F.retune()
  F.mark_visible()
  F.timer_pub()
end

function F.retune()
  if not Z.active or Z.modal or not Z.visible then
    if Z.timer then Z.timer:kill(); Z.timer = nil end
    F.ik_slow(false)
    return
  end
  local paused = mp.get_property_bool("pause") or mp.get_property_bool("idle-active")
  -- 14 Hz while playing. Paused keeps no 14 Hz timer (only the 2 s clock timer). Peak decay is wall time.
  if paused and not Z.roll then
    if Z.timer then Z.timer:kill(); Z.timer = nil end
    F.ik_slow(true)
    return
  end
  F.ik_slow(false)
  local iv = 1 / (Z.roll and 30 or (Z.hz or 14))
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

function F.tick()
  if not Z.active or not Z.visible or Z.modal then return end
  if Z.v13 then
    F.tk_advance()
    if Z.gmode == "system" then
      local now = mp.get_time()
      if now - (Z.host_t or 0) >= 1 then
        Z.host_t = now
        F.host_read()
      end
    end
  end
  F.af_sync()
  F.paint()
  if Z.roll_end then
    Z.roll_end = nil
    F.retune()
  end
end

function F.paint_body()
  F.geom()
  if not Z.sw or Z.sw < 64 or not Z.sh or Z.sh < 64 then return false end
  F.sample_audio()
  local lay = ":" .. (Z.glayout or "A") .. (Z.fs_flag and ":F" or "")
  local lkey = (Z.fs and "f:" or "w:") .. Z.sw .. "x" .. Z.sh .. (Z.paused and ":p" or ":g") .. lay
  if lkey ~= Z.layout_key then
    F.layout()
    Z.layout_key = lkey
  end
  local key = (Z.fs and "f:" or "w:") .. Z.sw .. "x" .. Z.sh .. lay .. (Z.gmode == "system" and ":S" or "")
  if key ~= Z.chrome_key then
    F.overlays_make()
    F.begin()
    Z.tile_ok = true
    if Z.v13 then F.chrome_b() else F.chrome_a() end
    Z.tile_ok = nil
    F.finish(Z.chrome, 21)
    if not Z.segs then
      F.begin()
      F.gap_mask()
      F.finish(Z.mask, 23)
    end
    Z.chrome_key = key
    Z.meter_sig, Z.slow_sig, Z.needle_sig, Z.lamp_sig, Z.rem_sig = nil, nil, nil, nil, nil
  end
  if Z.v13 then F.live_b() else F.live_a() end
  return true
end

local thread_now
do
  local ok, ffi = pcall(require, "ffi")
  if ok then
    -- Same declaration as golf2.lua. Both skins share one process, and a second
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

function F.paint()
  -- The activation turn used to build the bloomed overlay before the skin
  -- property was observable. That paint is the whole startup regression.
  if Z.defer_paint then return end
  if Z.painting or not Z.active or not Z.visible or Z.modal then return end
  Z.painting = true
  -- LIGHT removes @zxband on the same turn the HUD calls render().
  F.af_sync()
  -- Wall time counts a preempted core as Lua. The tick is this thread's CPU.
  -- A full collection inside the body is a 16 ms spike, so the collector stays
  -- stopped until the sample is stored.
  collectgarbage("stop")
  local now = thread_now or mp.get_time
  local t0 = now()
  local ok, drew = pcall(F.paint_body)
  local ms = (now() - t0) * 1000
  collectgarbage("restart")
  Z.painting = false
  if not ok then msg.error("300zx paint: " .. tostring(drew)); return end
  if drew then
    Z.last_ms = ms
    F.note(ms)
  end
  collectgarbage("step", 200)
end

function F.note(ms)
  -- The first second covers font warmup and the first libass shape.
  if not Z.t_ready then Z.t_ready = mp.get_time() + 1.0 end
  if mp.get_time() < Z.t_ready then return end
  Z.si = ((Z.si or 0) % 256) + 1
  Z.samples[Z.si] = ms
  if (Z.sn or 0) < 256 then Z.sn = (Z.sn or 0) + 1 end
end

function F.pct(arr, n, p)
  if n <= 0 then return 0 end
  local i = math.floor((n - 1) * p + 0.5) + 1
  if i < 1 then i = 1 elseif i > n then i = n end
  return arr[i]
end

function F.flush()
  local n = Z.sn or 0
  local arr, sum, maxv = {}, 0, 0
  for i = 1, n do
    local v = Z.samples[i] or 0
    arr[i] = v
    sum = sum + v
    if v > maxv then maxv = v end
  end
  table.sort(arr)
  local hits = {}
  local hn = 0
  for i = 1, Z.hitn or 0 do
    local r = Z.slots[i]
    if r and r.name then
      hn = hn + 1
      hits[hn] = string.format('"%s":{"x":%d,"y":%d,"w":%d,"h":%d,"id":"%s"}',
        r.name, r.x or 0, r.y or 0, r.w or 0, r.h or 0, r.id or "")
    end
  end
  local function rect_json(r)
    if not r then return "null" end
    return string.format('{"x":%d,"y":%d,"w":%d,"h":%d}',
      math.floor((r.x or 0) + 0.5), math.floor((r.y or 0) + 0.5),
      math.floor((r.w or 0) + 0.5), math.floor((r.h or 0) + 0.5))
  end
  local c, g = Z.cluster, Z.f22
  local cluster = "null"
  if c and c.el and c.rm then
    cluster = string.format('{"kind":"%s","el":%s,"rm":%s,"gx":%d,"gy":%d,"gw":%d,"gh":%d}',
      c.kind or "A", rect_json(c.el), rect_json(c.rm),
      math.floor((c.gx or 0) + 0.5), math.floor((c.gy or 0) + 0.5),
      math.floor((c.gw or 0) + 0.5), math.floor((c.gh or 0) + 0.5))
  end
  local f22 = "null"
  if g then
    f22 = string.format('{"help":%s,"vtape":%s,"ttape":%s,"htape":%s}',
      rect_json(g.help), rect_json(g.vtape), rect_json(g.ttape), rect_json(g.htape))
  end
  local body = string.format(
    '{"n":%d,"p95":%.3f,"max":%.3f,"avg":%.3f,"last":%.3f,"switch_ms":%.3f,"visible":%s,"mode":"%s","version":"%s","own_af":%s,"layout":"%s","hits":{%s},"cluster":%s,"f22":%s,"gmode":"%s"}',
    n, F.pct(arr, n, 0.95), maxv, n > 0 and (sum / n) or 0, Z.last_ms or 0,
    Z.switch_ms or 0, Z.visible and "true" or "false", Z.mode or "RACE", Z.ver,
    Z.own_af and "true" or "false", Z.glayout or "A", table.concat(hits, ","), cluster, f22, Z.gmode or "music")
  local path = (os.getenv("XDG_RUNTIME_DIR") or "/tmp") .. "/zx-stats.json"
  local f = io.open(path, "w")
  if f then f:write(body); f:close() end
  pcall(function()
    mp.set_property("user-data/omaraptor-300zx-ms", string.format("%.3f", Z.last_ms or 0))
    mp.set_property("user-data/omaraptor-300zx-visible", Z.visible and "true" or "false")
  end)
end

function F.osd_on()
  if not Z.osd_saved then
    Z.osd_color = mp.get_property("osd-color")
    Z.osd_border = mp.get_property("osd-border-color")
    Z.osd_saved = true
  end
  pcall(function() mp.set_property("osd-color", "#BED652") end)
  pcall(function() mp.set_property("osd-border-color", "#0C0E08") end)
end

function F.osd_off()
  if not Z.osd_saved then return end
  pcall(function() if Z.osd_color then mp.set_property("osd-color", Z.osd_color) end end)
  pcall(function() if Z.osd_border then mp.set_property("osd-border-color", Z.osd_border) end end)
  Z.osd_saved = false
end

function F.on_pause(_, paused)
  if not Z.active then return end
  paused = paused and true or false
  local was = Z.was_paused
  Z.was_paused = paused
  Z.paused = paused
  if paused then
    if not Z.demo then Z.saw_hold = true end
    Z.go_until = 0
    if not Z.modal then F.show() end
    if Z.visible then F.host_refresh() end
  else
    if was and Z.saw_hold and not Z.demo then Z.go_until = mp.get_time() + 0.45 end
    if was then Z.saw_hold = false end
    if Z.visible and not Z.modal and not Z.pinned then F.arm_hide(7) end
  end
  F.retune()
  F.af_sync()
  if Z.visible then F.paint() end
end

function F.bank_at(x, y)
  local t = Z.bank_scr
  if not t then return nil end
  for i = 1, #t do
    local r = t[i]
    if x >= r.x and y >= r.y and x < r.x + r.w and y < r.y + r.h then return r.id end
  end
  return nil
end

function F.hot_set(id)
  if id == Z.bank_hot then return end
  Z.bank_hot = id
  if Z.active and Z.visible and not Z.modal and not Z.painting and not Z.noboot then F.paint() end
end

function F.on_tips(_, v)
  local o = type(v) == "table" and v.open == true
  if o == Z.help_open then return end
  Z.help_open = o
  if Z.active and Z.visible and not Z.modal and not Z.painting and not Z.noboot then F.paint() end
end

function F.on_mouse(_, m)
  if not Z.active or type(m) ~= "table" then return end
  Z.mx, Z.my = m.x or 0, m.y or 0
  if not Z.drag then F.hot_set(m.hover and F.bank_at(Z.mx, Z.my) or nil) end
  if Z.drag then
    F.apply_drag(m, false)
    F.paint()
    return
  end
  if m.hover then
    Z.seen_hover = true
    F.pick_zone(m.x or 0, m.y or 0)
    F.wheel_sync()
    return
  end
  Z.hover_zone = nil
  F.wheel_sync()
  if Z.seen_hover and Z.visible and not Z.paused and not Z.pinned and not Z.drag then F.hide() end
end

function F.on_fs(name, value)
  if not Z.active then return end
  local changed = false
  if name == "osd-dimensions" and type(value) == "table" then
    changed = F.apply_geom(value.w, value.h)
  elseif name == "fullscreen" then
    local fs = value and true or false
    if fs ~= Z.fs_flag then Z.fs_flag = fs; changed = true; Z.chrome_key = "" end
  elseif name == "window-maximized" then
    local mx = value and true or false
    if mx ~= Z.max_flag then Z.max_flag = mx; changed = true; Z.chrome_key = "" end
  end
  if not changed then return end
  Z.fs = F.detect_fs()
  if Z.visible and not Z.painting then F.paint() end
end

function F.on_dirty()
  if Z.active and Z.visible and not Z.painting then F.paint() end
end

function F.on_idle(_, v)
  if not Z.active then return end
  Z.idle = v and true or false
  if Z.idle and Z.visible and not Z.painting then F.paint() end
end

function F.on_hud_mode(_, v)
  if v == "light" then Z.hud_mode = "light"
  elseif type(v) == "string" then Z.hud_mode = v
  else Z.hud_mode = "" end
  if Z.active and not Z.painting then F.af_sync() end
end

function F.observe()
  if Z.obs then return end
  Z.obs = true
  mp.observe_property("mouse-pos", "native", F.on_mouse)
  mp.observe_property("pause", "bool", F.on_pause)
  mp.observe_property("fullscreen", "bool", F.on_fs)
  mp.observe_property("window-maximized", "bool", F.on_fs)
  mp.observe_property("osd-dimensions", "native", F.on_fs)
  mp.observe_property("volume", "number", F.on_dirty)
  mp.observe_property("user-data/omaraptor-sysvol", "native", F.on_sysvol)
  mp.observe_property("mute", "bool", F.on_dirty)
  mp.observe_property("speed", "number", F.on_dirty)
  mp.observe_property("loop-file", "native", F.on_dirty)
  mp.observe_property("media-title", "string", F.on_dirty)
  mp.observe_property("idle-active", "bool", F.on_idle)
  mp.observe_property("user-data/omaraptor-hud-mode", "native", F.on_hud_mode)
  mp.observe_property("user-data/omaraptor-hud-tips", "native", F.on_tips)
  mp.register_event("end-file", F.on_start)
  mp.register_event("start-file", F.on_start)
  mp.register_event("file-loaded", F.on_loaded)
end

function F.unobserve()
  if not Z.obs then return end
  Z.obs = false
  pcall(function() mp.unobserve_property(F.on_mouse) end)
  pcall(function() mp.unobserve_property(F.on_pause) end)
  pcall(function() mp.unobserve_property(F.on_fs) end)
  pcall(function() mp.unobserve_property(F.on_dirty) end)
  pcall(function() mp.unobserve_property(F.on_idle) end)
  pcall(function() mp.unobserve_property(F.on_hud_mode) end)
  pcall(function() mp.unobserve_property(F.on_tips) end)
  pcall(function() mp.unregister_event(F.on_start) end)
  pcall(function() mp.unregister_event(F.on_loaded) end)
  Z.roll, Z.roll_from = nil, nil
end

function F.apply_drag(m, final)
  local d = Z.drag
  if not d or not m then return end
  local function clamp01(v)
    if v < 0 then return 0 elseif v > 1 then return 1 end
    return v
  end
  if d.drag == "sysvol" then
    F.sys_apply(clamp01((d.y + d.h - (m.y or 0)) / math.max(1, d.h)) * 100, final)
  elseif d.drag == "vol" then
    F.pvol_apply(clamp01((d.y + d.h - (m.y or 0)) / math.max(1, d.h)) * 100)
  elseif d.drag == "seek" or d.drag == "rem" then
    local dur = mp.get_property_number("duration") or 0
    if dur <= 0 then return end
    if Z.force_live or F.is_live(dur, mp.get_property_bool("demuxer-via-network")) then
      if final and d.drag == "rem" then
        mp.commandv("no-osd", "seek", tostring(math.max(0, dur - 1)), "absolute+exact")
        mp.set_property("pause", "no")
      end
      return
    end
    local f
    if d.drag == "seek" then f = clamp01(((m.x or 0) - d.x) / math.max(1, d.w))
    else f = 1 - clamp01((d.y + d.h - (m.y or 0)) / math.max(1, d.h)) end
    local now = mp.get_time()
    Z.seek_disp = f
    if final then Z.seek_hold = now + 0.7 end
    if Z.v13 and Z.visible then F.paint() end
    if final or now - (Z.last_seek or 0) > 0.06 then
      mp.commandv("no-osd", "seek", tostring(f * dur), final and "absolute+exact" or "absolute+keyframes")
      Z.last_seek = now
    end
  end
end

function F.flash(id)
  Z.flashes = Z.flashes or {}
  Z.flashes[id] = mp.get_time() + 0.15
  if Z.flash_arm then return end
  Z.flash_arm = mp.add_timeout(0.16, function()
    Z.flash_arm = nil
    if Z.visible and not Z.flash_hold then F.paint() end
    F.timer_pub()
  end)
end

function F.fire(hit)
  if not hit or hit.id == "chrome" or hit.id == "" then return end
  local now = mp.get_time()
  if hit.id == Z.fire_id and now - (Z.fire_t or -10) < 0.05 then return end
  Z.fire_id, Z.fire_t = hit.id, now
  local id = hit.id
  local a = Z.ctx and Z.ctx.actions
  F.flash(id)
  if id == "hud" then F.toggle_mode()
  elseif id == "spd" then
    local r = Z.screen.speed
    local dir = (r and Z.my and Z.my < r.y + r.h / 2) and 1 or -1
    F.speed_step(dir)
  elseif id == "nite" then
    if a and a.night then a.night() end
  elseif id == "mute" then
    if a and a.vol then a.vol() end
  elseif id == "gauges" then
    F.gauge_toggle()
  elseif id == "pause" then
    mp.commandv("cycle", "pause")
  elseif id == "signal" then
    -- Unmute only. Existing non-mute hits on this box (WINDOW keys) win in Z.order.
    if mp.get_property_bool("mute") and a and a.vol then a.vol() end
  elseif id == "auto" then
    Z.auto = not Z.auto
  elseif id == "cc" then
    if (mp.get_property_number("sid") or 0) > 0 then
      mp.commandv("cycle", "sub-visibility")
    end
  elseif a and a[id] then
    a[id]()
  end
  if Z.visible then F.paint() end
end

function F.click(e)
  if not e or not Z.active or Z.modal then return nil end
  local ev = e.event or "press"
  if ev == "up" or ev == "move" then
    if Z.drag then
      local m = mp.get_property_native("mouse-pos") or { x = Z.mx or 0, y = Z.my or 0 }
      F.apply_drag(m, ev == "up")
      if ev == "up" then Z.drag = nil end
      F.paint()
      return true
    end
    return ev == "up" and true or nil
  end
  if ev ~= "down" and ev ~= "press" then return true end
  local m = mp.get_property_native("mouse-pos")
  if not m then return nil end
  Z.mx, Z.my = m.x, m.y
  local hit = F.hit_at(m.x, m.y)
  if not hit then return nil end
  if hit.id == "chrome" then return true end
  if hit.drag then
    Z.drag = hit
    F.show()
    F.apply_drag(m, ev ~= "down")
    return true
  end
  F.fire(hit)
  return true
end

function F.activate(c)
  local t0 = mp.get_time()
  Z.dead = false
  Z.ctx = c or {}
  Z.active = true
  Z.modal = Z.ctx.modal and true or false
  Z.drag = nil
  Z.chrome_key = ""
  -- Hold every paint, including the one skin_set's render() makes on this
  -- same turn, until the event loop can observe the skin property.
  Z.defer_paint = true
  F.mode_read()
  F.gauge_read()
  F.clock_read()
  F.osd_on()
  pcall(function() mp.commandv("script-message", "omaraptor-boot-dismiss") end)
  Z.paused = mp.get_property_bool("pause") and true or false
  Z.was_paused = Z.paused
  if Z.paused then Z.saw_hold = true end
  -- Sandbox hide benches start hidden, so the sample is not the bloomed show.
  -- Set before observe: the pause observer would otherwise call F.show.
  Z.noboot = os.getenv("OMARAPTOR_SANDBOX") == "1" and os.getenv("OMARAPTOR_ZX_NOBOOT") == "1"
  F.observe()
  if Z.modal or Z.noboot then
    Z.visible = false
    Z.defer_paint = false
    F.overlays_off()
    F.mark_visible()
    F.timer_pub()
  else
    F.show()
    if not Z.paused and not Z.pinned then F.arm_hide(7) end
    F.paint_later()
  end
  Z.switch_ms = (mp.get_time() - t0) * 1000
  pcall(function()
    mp.set_property("user-data/omaraptor-300zx-switch-ms", string.format("%.2f", Z.switch_ms))
    mp.set_property("user-data/omaraptor-300zx-ready", "1")
  end)
  F.flush()
end

function F.deactivate()
  -- Shutdown used to drop @zxband and then flush, so the play bench read
  -- own_af false. Snapshot first. A second deactivate must not overwrite it.
  if Z.dead then return end
  pcall(F.flush)
  Z.dead = true
  Z.active = false
  Z.modal = false
  Z.visible = false
  Z.drag = nil
  Z.go_until = 0
  Z.defer_paint = false
  if Z.hide_t then Z.hide_t:kill(); Z.hide_t = nil end
  if Z.paint_arm then Z.paint_arm:kill(); Z.paint_arm = nil end
  if Z.timer then Z.timer:kill(); Z.timer = nil end
  if Z.flash_arm then Z.flash_arm:kill(); Z.flash_arm = nil end
  if Z.host_once then Z.host_once:kill(); Z.host_once = nil end
  F.flush_stop()
  F.unobserve()
  F.overlays_off()
  F.wheel_off()
  F.sys_stop()
  F.af_drop()
  F.osd_off()
  F.mark_visible()
end

function M.activate(c)
  local ok, err = pcall(F.activate, c)
  if not ok then
    msg.error("300zx activate: " .. tostring(err))
    pcall(F.deactivate)
  end
end

function M.deactivate()
  pcall(F.deactivate)
end

function M.render()
  F.paint()
end

function M.hit(x, y)
  local ok, hit = pcall(F.hit_at, tonumber(x) or -1, tonumber(y) or -1)
  if not ok then msg.error("300zx hit: " .. tostring(hit)); return nil end
  return hit
end

function M.click(e)
  local ok, handled = pcall(F.click, e)
  if not ok then
    msg.error("300zx click: " .. tostring(handled))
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
    F.wheel_off()
    F.retune()
    F.af_drop()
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

function M.show()
  F.show()
end

function M.hide()
  F.hide()
end

function M.arm_hide(secs)
  F.arm_hide(secs)
end

function M.arm_show(secs)
  if not Z.active or Z.modal then return end
  F.show()
  if not Z.paused and not Z.pinned then F.arm_hide(secs or 7) end
end

function M.toggle_mode()
  if Z.active then F.toggle_mode() end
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
  if Z.visible then F.paint() end
end

function M.set_mode(mode)
  if Z.active then F.set_mode(mode) end
end

function M.enter(h) M.activate(h) end
function M.leave() M.deactivate() end
function M.freeze() end
function M.unfreeze() end
function M.preload() end
function M.boot_restart() end

function M.stats()
  return {
    last_ms = Z.last_ms or 0,
    visible = Z.visible,
    mode = Z.mode,
    version = Z.ver,
    own_af = Z.own_af,
  }
end

function M.selftest()
  local fails = {}
  local function eq(name, a, b)
    if a ~= b then fails[#fails + 1] = name end
  end
  eq("z", F.mmss(0), "00:00")
  eq("elp", F.mmss(12 * 60 + 47), "12:47")
  eq("hour", F.mmss(3661), "1:01:01")
  eq("round", F.mmss(59.6), "01:00")
  if math.abs(F.db01(-42)) > 1e-6 then fails[#fails + 1] = "db0" end
  if math.abs(F.db01(-2) - 1) > 1e-6 then fails[#fails + 1] = "db1" end
  if math.abs(F.db01(-12) - 0.75) > 1e-6 then fails[#fails + 1] = "dbm" end
  if math.abs(F.db01(3) - 1) > 1e-6 then fails[#fails + 1] = "dbhi" end
  if not F.is_live(nil, true) then fails[#fails + 1] = "live" end
  if F.is_live(100, true) then fails[#fails + 1] = "vod" end
  if not F.is_live(6 * 3600 + 1, true) then fails[#fails + 1] = "long" end
  if F.is_live(6 * 3600 + 1, false) then fails[#fails + 1] = "local" end
  local s, ox, oy = F.geom_of(1920, 1080)
  if math.abs(s - 1.2) > 1e-6 or math.abs(ox) > 1e-6 or math.abs(oy) > 1e-6 then fails[#fails + 1] = "geom" end
  local s2, ox2, oy2 = F.geom_of(1920, 1200)
  if math.abs(s2 - 1.2) > 1e-6 or math.abs(ox2) > 1e-6 or math.abs(oy2 - 60) > 0.05 then
    fails[#fails + 1] = "wide"
  end
  eq("esc", F.esc("a{b}\\"), "a\\{b\\}\\\\")
  eq("ghost", F.ghost("12:47"), "88:88")
  eq("v0", F.vol3(0), "000")
  eq("v100", F.vol3(100), "100")
  eq("vhi", F.vol3(140), "100")
  if math.abs(F.digits_w("12:47", 26) - 71.5) > 0.05 then fails[#fails + 1] = "digits_w" end
  if math.abs(F.digits_w("88:88", 26) - F.digits_w("12:47", 26)) > 0.05 then fails[#fails + 1] = "digits_same" end
  local g2 = F.af_graph(2)
  if not g2:find("bandpass=f=60:width_type=o:w=1", 1, true) then fails[#fails + 1] = "af60" end
  if not g2:find("pan=stereo|c0=c0|c1=c1", 1, true) then fails[#fails + 1] = "afpan" end
  if not F.af_graph(1):find("pan=mono|c0=c0", 1, true) then fails[#fails + 1] = "afmono" end
  if not F.af_graph(6):find("pan=5.1|c0=c0|c1=c1|c2=c2|c3=c3|c4=c4|c5=c5", 1, true) then
    fails[#fails + 1] = "af51"
  end
  if F.pyround(2.5) ~= 2 or F.pyround(1.5) ~= 2 or F.pyround(0.5) ~= 0 then
    fails[#fails + 1] = "pyround"
  end
  -- VOL column: every integer percent is a distinct fill for both tower sizes.
  for _, n in ipairs({ 22, 48 }) do
    local prev = -1
    for p = 0, 100 do
      local lit = (p / 100) * n
      local full = math.floor(lit + 1e-12)
      if full > n then full = n end
      local part = lit - full
      if full == n then part = 0 end
      local key = full + part
      if key <= prev - 1e-12 then fails[#fails + 1] = "volstep" .. n .. "_" .. p; break end
      prev = key
    end
    if math.abs(((0 / 100) * n) - 0) > 1e-12 then fails[#fails + 1] = "vol0_" .. n end
    if math.abs(((100 / 100) * n) - n) > 1e-12 then fails[#fails + 1] = "vol100_" .. n end
  end
  eq("vp0", F.vol_pct(0), 0)
  eq("vp1", F.vol_pct(0.01), 1)
  eq("vp55", F.vol_pct(0.55), 55)
  eq("vp100", F.vol_pct(1), 100)
  -- Mute click paths: lamp and STATUS MUTE toggle both ways; SIGNAL unmutes only.
  do
    local sw, sh, fs, vis = Z.sw, Z.sh, Z.fs, Z.visible
    local fs_flag, max_flag = Z.fs_flag, Z.max_flag
    Z.sw, Z.sh, Z.fs, Z.fs_flag, Z.max_flag = 1600, 900, false, false, false
    Z.visible, Z.modal, Z.drag = true, false, nil
    F.geom()
    F.layout()
    local m = F.a_metrics()
    local bk = F.bank_geom(m)
    local lamp = F.hit_at(bk.x + bk.cw + bk.gap + bk.cw / 2, bk.y + bk.ch / 2)
    if not lamp or lamp.id ~= "mute" or lamp.name ~= "mute_lamp" then
      fails[#fails + 1] = "lamp_hit"
    end
    local st = F.st_geom(m)
    local cap = F.hit_at(st.gx + st.kw + st.gp + st.kw / 2, st.rows[1] + st.ky + st.kh / 2)
    if not cap or cap.id ~= "mute" or cap.name ~= "mute" then
      fails[#fails + 1] = "cap_hit"
    end
    local sg = F.sig_geom(m)
    -- Centre of the spectrum, above the WINDOW keys.
    local sig = F.hit_at(sg.sx + sg.sw / 2, sg.sy + 40)
    if not sig or sig.id ~= "signal" then
      fails[#fails + 1] = "sig_hit"
    end
    local wg = F.win_keys_geom(m)
    local wk = F.hit_at(wg.x0 + wg.kw / 2, wg.y + wg.kh / 2)
    if not wk or wk.id ~= "smaller" then
      fails[#fails + 1] = "sig_keys"
    end
    -- Title chrome must not steal the lamp; band chrome must not steal SIGNAL.
    if lamp and lamp.name == "title" then fails[#fails + 1] = "lamp_title" end
    if sig and sig.id == "chrome" then fails[#fails + 1] = "sig_chrome" end
    Z.ctx = { actions = { vol = function()
      mp.set_property("mute", not mp.get_property_bool("mute"))
    end } }
    Z.visible = false
    local function tap(hit)
      Z.fire_id, Z.fire_t = nil, -10
      F.fire(hit)
    end
    if lamp then
      mp.set_property("mute", false)
      tap(lamp)
      if not mp.get_property_bool("mute") then fails[#fails + 1] = "lamp_mute" end
      tap(lamp)
      if mp.get_property_bool("mute") then fails[#fails + 1] = "lamp_unmute" end
    end
    if cap then
      mp.set_property("mute", false)
      tap(cap)
      if not mp.get_property_bool("mute") then fails[#fails + 1] = "cap_mute" end
      tap(cap)
      if mp.get_property_bool("mute") then fails[#fails + 1] = "cap_unmute" end
    end
    if sig then
      mp.set_property("mute", false)
      tap(sig)
      if mp.get_property_bool("mute") then fails[#fails + 1] = "sig_no_mute" end
      mp.set_property("mute", true)
      tap(sig)
      if mp.get_property_bool("mute") then fails[#fails + 1] = "sig_unmute" end
      tap(sig)
      if mp.get_property_bool("mute") then fails[#fails + 1] = "sig_stay" end
    end
    Z.sw, Z.sh, Z.fs, Z.visible = sw, sh, fs, vis
    Z.fs_flag, Z.max_flag = fs_flag, max_flag
    Z.ctx, Z.drag, Z.fire_id, Z.fire_t = nil, nil, nil, nil
  end
  -- Gauge strip, ELAPSED/REMAIN pair, centre HOLD plate, F-22 tapes and ?.
  do
    local sw, sh = Z.sw, Z.sh
    local fs, fs_flag, max_flag = Z.fs, Z.fs_flag, Z.max_flag
    local paused, demo, vis = Z.paused, Z.demo, Z.visible
    local lay = Z.glayout
    local function near(slot, r, name)
      if not slot or not r then fails[#fails + 1] = name .. "_miss"; return end
      if math.abs(slot.x - r.x) > 1 or math.abs(slot.y - r.y) > 1
        or math.abs(slot.w - r.w) > 1 or math.abs(slot.h - r.h) > 1 then
        fails[#fails + 1] = name .. "_box"
      end
    end
    local function pair_ok(tag)
      local c = Z.cluster
      if not c or not c.el or not c.rm then fails[#fails + 1] = tag .. "_cluster"; return end
      if c.kind ~= tag then fails[#fails + 1] = tag .. "_kind" end
      if math.abs(c.el.y - c.rm.y) > 1 then fails[#fails + 1] = tag .. "_remain_y" end
      if c.rm.x + 1 < c.el.x + c.el.w then fails[#fails + 1] = tag .. "_remain_x" end
      if tag == "A" and c.gx + 1 < c.rm.x + c.rm.w then fails[#fails + 1] = "strip_right" end
      if tag == "B" and c.gy + 1 < c.el.y + c.el.h then fails[#fails + 1] = "strip_under" end
      if (c.gw or 0) < 40 or (c.gh or 0) < 20 then fails[#fails + 1] = tag .. "_strip" end
    end
    Z.visible, Z.modal, Z.drag, Z.demo = true, false, nil, false
    Z.glayout = "A"
    Z.sw, Z.sh, Z.fs_flag, Z.max_flag, Z.paused = 1920, 1080, true, false, false
    F.geom()
    F.layout()
    pair_ok("A")
    if Z.b.hold then fails[#fails + 1] = "hold_while_play" end
    local g = F.f22_geom(1920, 1080, true)
    near(Z.screen.help, g.help, "fs_help")
    near(Z.screen.vtape, g.vtape, "fs_vtape")
    near(Z.screen.ttape, g.ttape, "fs_ttape")
    if Z.screen.help and Z.screen.help.id ~= "help" then fails[#fails + 1] = "fs_help_id" end
    if Z.screen.vtape and Z.screen.vtape.id ~= "vol" then fails[#fails + 1] = "fs_vtape_id" end
    if Z.screen.ttape and (Z.screen.ttape.id ~= "seek" or Z.screen.ttape.drag ~= "rem") then
      fails[#fails + 1] = "fs_ttape_id"
    end
    if Z.screen.htape then fails[#fails + 1] = "fs_htape_present" end
    Z.paused = true
    F.layout()
    local hld = Z.screen.hold
    if not hld or hld.id ~= "play" then fails[#fails + 1] = "hold_pause" end
    if hld and math.abs((hld.x + hld.w / 2) - 1920 / 2) > 2 then fails[#fails + 1] = "hold_cx" end
    local dash = (Z.oy or 0) + F.a_metrics().by * (Z.s or 1)
    if hld and hld.y + hld.h > dash - 8 then fails[#fails + 1] = "hold_on_dash" end
    if hld and hld.id == "chrome" then fails[#fails + 1] = "hold_chrome" end
    Z.paused, Z.fs_flag = false, false
    Z.sw, Z.sh = 1600, 900
    F.geom()
    F.layout()
    if Z.screen.vtape or Z.screen.ttape or Z.screen.htape then fails[#fails + 1] = "win_tapes" end
    near(Z.screen.help, F.f22_geom(1600, 900, false).help, "win_help")
    if Z.b.help and Z.b.help.w > 40 then fails[#fails + 1] = "win_help_plate" end
    Z.glayout = "B"
    Z.sw, Z.sh, Z.fs_flag, Z.paused = 1920, 1080, true, false
    F.geom()
    F.layout()
    pair_ok("B")
    local b_gh = Z.cluster and Z.cluster.gh
    Z.glayout = "A"
    F.layout()
    a_gh = Z.cluster and Z.cluster.gh
    if not a_gh or not b_gh or not (a_gh > b_gh + 10) then fails[#fails + 1] = "ab_height" end
    if F.rem_text(3600 + 42 * 60 + 7.266) ~= "1:42:07.266" then fails[#fails + 1] = "rem_text_h" end
    if F.rem_text(7 * 60 + 59.482) ~= "07:59.482" then fails[#fails + 1] = "rem_text_m" end
    if F.rem_phase(10) ~= 0 then fails[#fails + 1] = "rem_phase0" end
    if math.abs(F.rem_phase(9.75) - 0.25) > 1e-6 then fails[#fails + 1] = "rem_phase" end
    if F.rem_chase_index(48, 0) ~= 47 then fails[#fails + 1] = "chase_top" end
    if F.rem_chase_index(48, 0.999) ~= 0 then fails[#fails + 1] = "chase_bot" end
    Z.sw, Z.sh, Z.fs, Z.fs_flag, Z.max_flag = sw, sh, fs, fs_flag, max_flag
    Z.paused, Z.demo, Z.visible, Z.glayout = paused, demo, vis, lay
    Z.drag = nil
  end
  if #fails > 0 then return "fail:" .. table.concat(fails, ",") end
  return "ok"
end

function F.bind()
  if Z.bound then return end
  Z.bound = true
  local me = mp.get_script_name()
  mp.add_key_binding(nil, "zx-wheel-up", function() F.wheel(1) end)
  mp.add_key_binding(nil, "zx-wheel-down", function() F.wheel(-1) end)
  -- 1.4.1: A flips the gauge set, same as a click on the gauges. A is unbound in mpv's
  -- defaults, in omaraptor's input.conf and in the HUD script.
  mp.add_key_binding("a", "zx-gauges", function()
    if not Z.active or Z.modal then return end
    F.gauge_toggle()
    if Z.visible then
      if not Z.paused and not Z.pinned then F.arm_hide(7) end
      F.paint()
    else
      M.arm_show(7)
    end
  end)
  -- 1.4.2: D flips the top-bar clock between 12 h (AM/PM) and 24 h. It shadows only mpv's built-in
  -- deinterlace toggle, which this player never uses.
  mp.add_key_binding("d", "zx-clock", function()
    if not Z.active or Z.modal then return end
    F.clock_toggle()
    if Z.visible then
      if not Z.paused and not Z.pinned then F.arm_hide(7) end
      F.paint()
    else
      M.arm_show(7)
    end
  end)
  mp.input_define_section("zx-wheel",
    "WHEEL_UP script-binding " .. me .. "/zx-wheel-up\n" ..
    "WHEEL_DOWN script-binding " .. me .. "/zx-wheel-down\n", "force")
  mp.register_script_message("omaraptor-300zx", function(cmd, arg)
    cmd = tostring(cmd or "")
    if cmd == "hot" and os.getenv("OMARAPTOR_SANDBOX") == "1" then   -- sandbox only: pretend the pointer is on a bank button
      F.hot_set((arg and arg ~= "" and arg ~= "none") and arg or nil)
    elseif cmd == "clk" and os.getenv("OMARAPTOR_SANDBOX") == "1" then
      F.clock_toggle(); if Z.visible then F.paint() end
    elseif cmd == "hide" then M.hide()
    elseif cmd == "show" then M.arm_show(7)
    elseif cmd == "mode" then M.set_mode(tostring(arg or ""):upper())
    elseif cmd == "selftest" then
      local result = M.selftest()
      pcall(function() mp.set_property("user-data/omaraptor-300zx-selftest", result) end)
    elseif cmd == "dump" then F.flush()
    elseif cmd == "wheel-at" then
      if os.getenv("OMARAPTOR_SANDBOX") ~= "1" then return end
      local xs, ys, ds = tostring(arg or ""):match("^([^,]+),([^,]+),([^,]+)$")
      local x, y, d = tonumber(xs), tonumber(ys), tonumber(ds)
      if not x or not y then return end
      F.geom()
      F.layout()
      F.pick_zone(x, y)
      Z.wheel_zone = Z.hover_zone
      F.wheel(d or 0)
    elseif cmd == "force-live" then
      if os.getenv("OMARAPTOR_SANDBOX") ~= "1" then return end
      Z.force_live = tostring(arg or "") ~= "0"
      if Z.visible then F.paint() end
    elseif cmd == "test-audio" then
      if os.getenv("OMARAPTOR_SANDBOX") ~= "1" then return end
      local nums, n = {}, 0
      for tok in tostring(arg or ""):gmatch("[^,]+") do
        n = n + 1
        nums[n] = tonumber(tok) or 0
      end
      if n < 59 then return end
      Z.fz_level, Z.fz_l, Z.fz_r = nums[1], nums[2], nums[3]
      Z.fz_bands, Z.fz_peaks = {}, {}
      local i = 1
      while i <= 28 do
        Z.fz_bands[i] = nums[3 + i]
        Z.fz_peaks[i] = nums[31 + i]
        i = i + 1
      end
      Z.fz_lpeak = nums[60]
      Z.frozen = true
      if Z.visible then F.paint() end
    elseif cmd == "test-flash" then
      if os.getenv("OMARAPTOR_SANDBOX") ~= "1" then return end
      local which = tostring(arg or "off")
      if which == "off" or which == "" then Z.flash_hold = nil
      else Z.flash_hold = which end
      if Z.visible then F.paint() end
    elseif cmd == "af-dump" then
      if os.getenv("OMARAPTOR_SANDBOX") ~= "1" then return end
      local af = mp.get_property_native("af")
      local labels, n = {}, 0
      if type(af) == "table" then
        local i = 1
        while i <= #af do
          if af[i] and af[i].label then
            n = n + 1
            labels[n] = af[i].label
          end
          i = i + 1
        end
      end
      local path = (os.getenv("XDG_RUNTIME_DIR") or "/tmp") .. "/zx-af.txt"
      local f = io.open(path, "w")
      if f then f:write(table.concat(labels, ","), "\n"); f:close() end
    elseif cmd == "boot-restart" or cmd == "preload" or cmd == "freeze" or cmd == "unfreeze" then
      return
    end
  end)
  mp.register_script_message("omaraptor-300zx-click", function(xs, ys)
    local x, y = tonumber(xs), tonumber(ys)
    if not x or not y then return end
    local hit = F.hit_at(x, y)
    local id = hit and hit.id or ""
    pcall(function()
      mp.set_property_native("user-data/omaraptor-300zx-hit", {
        id = id, x = x, y = y, drag = hit and (hit.drag or "") or "",
      })
    end)
    if not hit or id == "chrome" then return end
    if hit.drag then
      Z.drag = hit
      F.apply_drag({ x = x, y = y }, true)
      Z.drag = nil
      F.paint()
    else
      Z.my = y
      F.fire(hit)
    end
  end)
  mp.register_script_message("omaraptor-300zx-hitquery", function(xs, ys)
    local x, y = tonumber(xs), tonumber(ys)
    if not x or not y then return end
    local hit = F.hit_at(x, y)
    pcall(function()
      mp.set_property_native("user-data/omaraptor-300zx-hit", {
        id = hit and hit.id or "", x = x, y = y, drag = hit and (hit.drag or "") or "",
      })
    end)
  end)
  mp.register_script_message("omaraptor-300zx-sysvol", function(cmd, arg)
    cmd = tostring(cmd or "")
    if cmd == "apply" then F.sys_apply(tonumber(arg) or 0, true)
    elseif cmd == "nudge" then F.sys_nudge(tonumber(arg) or 1)
    elseif cmd == "poll" then Z.sys_hold = 0; F.sys_poll()
    end
  end)
  mp.register_event("shutdown", function() pcall(M.deactivate) end)
end

F.boot()
F.bind()
return M
