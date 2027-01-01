# 300ZX

## 1.4.6 (preview only, not installed)

- **Portrait deck adapted like F-22 portrait.** The left SIGNAL panel (with its WINDOW keys SIZE- / SIZE+ / FS / HELP) and the right STATUS panel fold away in portrait. The kept middle (inner VOL, hero console with ELAPSED / REMAIN, L / R / BASS / LOUD and the transport keys, SPD, BUF) is drawn 1.5x larger about its centre, anchored on the deck bottom, so the controls are bigger and the deck reads slimmer. The deck bottom stays on F-22 portrait's deck bottom (104 px above the screen bottom at 1200x1920). Click targets follow the new placement; the folded panels have none.
- **Portrait VOL / REM side meters slimmer.** 62% of their width (about 73 px to about 46 px at 1200 wide), centre and vertical span kept; captions and readouts scale to 80%.
- The top clock / ticker bar does not move. Landscape, windowed and the F-22 skin are unchanged.

## 1.4.5 (preview only, not installed)

- **Portrait layout for the ASUS (fullscreen, taller than wide).** The 1920 design splits into a top band and a deck band that share one scale. The top bar sits on F-22's top row and runs margin to margin. The deck spans F-22's deck width with its bottom on F-22's deck bottom. The VOL / REM towers keep F-22's tape rects, so nothing jumps when the skin switches. A machined corner-bracket frame runs from the top bar to the deck. Click targets follow the new placement. Landscape and windowed are unchanged.

## 1.4.4

Batch with OmaRaptor launch and F-22 portrait top row. Installed: everything below except the portrait layout.

- **Date bug fixed: it was the font, not the clock.** The 5x7 dot font had malformed glyphs (36 cells instead of 35, so every row after the first shifted). "3" drew like a "2", so 13 DEC read as 12 DEC; E, F, S and W looked squashed. Fixed 2, 3, 9, E, F, S, W and . , : - ? & (the title scroll gets the fixed letters too). The date value always came from local time (os.date), so no timezone or off-by-one change was needed.
- **Clock centred.** HH:MM is centred in its box on both axes by its lit dots. In 12 h mode the hidden leading zero no longer leaves a blank slot that pushed the clock right. AM/PM stays on the HH:MM baseline.
- **Date centred and in proportion.** Slightly larger (0.6), square dot pitch, centred in its zone and on the lens centre line. The zone grew by 2 dot columns.
- **MUTE / HOLD / HELP at rest are clearly off.** Dim amber outline and icon on a darker plate. HELP idles a touch brighter than MUTE and HOLD. Only an active toggle lights fully (MUTE solid amber, HOLD solid red, HELP while the panel is open). Hover unchanged.

## 1.4.3

- **Top bar, calmer and more compact.** Left clock shows HH:MM only: the seconds and the second colon are gone, and the one colon between hours and minutes blinks once a second. AM/PM stays small where it sat, and its space stays reserved in 24 h mode. Right date: the weekday (SAT) is near-white with a soft glow, "12 DEC" stays calm green, and the whole date is about 78% of its 1.4.2 size with tighter padding. Both fixed zones shrink to fit, so the middle title scroll gets the freed room. The scroll is still cut dot by dot at both middle-zone edges.

## 1.4.2

Top bar info strip, lit buttons, no jump between skins, calmer Golf II. Preview only until Nik approves. Touches skins/300zx.lua and scripts/omaraptor-hud.lua (the shared help panel). skins/golf2.lua is unchanged.

- **Top LED bar: fixed clock left, scrolling title middle, fixed date right.** Left, fixed: a calm green LED clock. HH:MM is large, :SS is smaller (63% of the HH:MM height) and sits on the same baseline, AM/PM is small on the same baseline (24 h with D, no AM/PM). The colons blink once a second. The clock icon is dropped for a cleaner left zone. Right, fixed: a small calm green date (SAT 12 DEC) just before MUTE / HOLD / HELP, centred in its zone, on the same baseline. The clock and date green is cooler and a little dimmer than the title green, so the title stays the hero. Middle: only the track TITLE scrolls, right to left, nonstop while playing, even when it fits. Title repeats are separated by a small, dimmer music-note icon with even space on both sides, and the loop is seamless at the wrap. No sunset, sunrise, outside temperature, time or date in the scroll. The scroll is smooth and steady at 6 dot columns per second (1 character per second), moving by fractions of a dot each frame. Paused: the scroll freezes where it is and the clock stays current. Text changes at most once a second. Both fixed zones are sized from their content, the thin dividers sit centred in the gaps between the fixed zones and the scroll, and the covers hide the scroll cleanly on both sides. The sunset, sunrise and outside-temperature code is removed. The scrolling title is now cut dot by dot at the start and end of the middle zone, so no scroll dot is drawn outside it (before, dots ran on past the date, between the date and MUTE, and beyond the bar next to + NEW). The glow is drawn only for dots fully inside the zone.
- **MUTE, HOLD and HELP look pressable.** Idle is a lit amber outline and ink (was dead grey); hover is full amber with a bloom; active is the solid lamp (MUTE on, HOLD while paused, HELP while the help panel is open). HOLD is now a click target too: it pauses / plays like SPACE. Sharp chamfered corners as before. ON AIR is not a button and is unchanged.
- **The help panel no longer jumps when the skin changes.** Its box is placed from the F-22 button row on every skin (same x, y, width, height, fonts size and inner layout). F-22 is unchanged to the pixel. The dim backdrop still follows each skin's own dash.
- **Help panel lists the new keys** (300ZX only, in free slots so the box does not grow): A gauges music / system (was missing), D clock 12 / 24 h.
- **Golf II help panel is calmer**: dark base, lime used only for the title, key labels, borders, the active segment and one rule under the header.

## 1.4.1

Gauge toggle. Preview only until Nik approves. Everything else is identical to 1.4.0.

- **One click flips the gauges.** A left click anywhere on the four towers switches between the music set (L / R / BASS / LOUD) and the 1.3.6 system set (CPU / TEMP / MEM / FAN, real CPU package temperature, FAN scaled to the real max RPM). Same towers, same layout, same colours.
- **A key does the same.** Press A with the player focused. A is unbound in mpv's defaults, in omaraptor's input.conf and in the HUD script. It also reveals the dash if it is hidden.
- **Remembered.** The set is saved in ~/.local/state/omaraptor/300zx-gauges (music or system) and restored on restart. Default is music.
- **Only the shown set runs.** System readings (/proc and sysfs, once a second) are read only while the system set is on a visible dash. Music values are computed only while the music set is showing. Hidden dash: neither.

## 1.4.0

Music gauges and a track-change roll. Preview only until Nik approves. Everything else is pixel-identical to 1.3.6.

- **Music gauges.** The four segmented towers read L, R, BASS and LOUD instead of CPU, TEMP, MEM and FAN. Same frames, segments, 0 / 50 / 99 rails, colours and label sizes. New line-art icons: speaker left, speaker right, a slow bass wave over a floor rule, and a VU meter. Readouts are 0-99 with no unit, settling at 5 Hz. Quick rise, slower fall (LOUD is a ~0.4 s short-term average). A brighter segment and a rail tick hold the recent peak for 0.8 s. Paused shows two dashes.
- **No new audio filter.** The values come from the meter graph the SIGNAL panel already runs (@zxband astats: per-channel RMS plus the 60 / 150 Hz bands). The towers draw in the meter layer, so the slow layer no longer rebuilds once a second for CPU / TEMP / MEM / FAN, and the sysfs host polling is gone.
- **Odometer digits on track change.** ELAPSED and REMAIN hold the old track's time until the new file loads, then each changed digit rolls up to its new value (300 ms each, staggered 45 ms right to left). The TRK / TITLE ticker wipes the new title in from the left behind a one-dot edge (420 ms). The timer runs at 30 Hz only for those ~0.6 s, then drops back.
- System gauges are not kept behind a toggle (nothing to click or bind).

## 1.3.4

Gauge towers, no top tape, HELP in the title bar. Preview only until Nik approves.

- **Host gauges are 300ZX towers.** The strip of four small bars is replaced, in the same slot, by four segmented towers like the original 1984 dash: a line-art icon plus a plain word on top (CPU chip, TEMP thermometer in heat waves, MEM RAM stick, FAN blades), a thin rule, a framed box of ten green vertical segments with one brighter marker segment at the level, a bold 0 / 50 / 99 scale on a rail, and the value with its unit underneath (22%, 61°C). Lit segments follow the zones (green, amber over 70%, red over 88%). The dash does not grow.
- **The top -60s / +60s tape and its time box are gone** on 300ZX. The VOL (left) and REMAIN (right) edge tapes stay. F-22 still has its own tape.
- **HELP moves into the title bar** as the fourth button, same size and style as HOLD / MUTE / ON AIR (chamfered frame, line-art "?" ring, bold HELP label). Click and the `?` key are unchanged and open the same help panel. The old separate `?` box beside the bar is no longer drawn.
- **Button order (Nik, 8:10 PM):** TRK label, ON AIR, title, MUTE, HOLD, HELP. The bar keeps its height and right edge; the title lens is a little shorter. The 2 + 2 preview and the `OMARAPTOR_ZX_BAR` switch are gone.
- The towers-in-STATUS alternative was a sandbox-only preview and is removed. The towers stay in the centre.

## 1.3.3

Layout A (gauges beside the times) only, plus the skin-switch fix and bigger tower scale labels. Preview only until Nik approves.

- **Layout A only.** Nik picked A. The `OMARAPTOR_ZX_LAYOUT=B` switch is removed and ignored.
- **Skin-switch fix carried in.** The clock_gettime ffi declaration is the shared `struct omr_timespec` (pcall), the same as live golf2.lua, so switching Golf II <-> 300ZX no longer kills the HUD script.
- **VOL and SPD tower scale labels bigger.** MAX / 1/2 / MIN and 2 / 1 / 0.5 go from 6.8 to 9 design px. The bar column in those two towers narrows from 22 to 15 design px to make room. The towers themselves do not change size, so the dash does not grow. BUF tower unchanged.

## 1.3.2

Ticker proportion fix on 1.3.1. Preview only until Nik approves. Same dark charcoal face, colours, fonts and the mute / 1% VOL behaviour.

- **Top ticker text is smaller.** The LED title text filled the whole lens edge to edge. Window: dot pitch 4 -> 3 px (letters 28 -> 21 px high in the 30 px lens, dot size 3.0 -> 2.25). Fullscreen: pitch 7 -> 5 px (49 -> 35 px high in the 64 px lens, dot 5.4 -> 3.85). Text is centred vertically in the lens; the lens, TRK/TITLE tag, NEW/HELP buttons and telltales are untouched. Longer titles show more characters before they scroll.
- The keyboard panel's SKIN switch is now F-22 | 300ZX | GOLF II and its `?  /  ESC  CLOSE` label closes the panel on click (an `omaraptor-hud.lua` change; F-22 pixels are unchanged apart from the third cell).
- **Gauges (preview, not installed).** The four-gauge strip (CPU, TEMP, MEM, FAN) stays up while playing. ELAPSED and REMAIN sit side by side. HOLD is a centre plate over the video with a parking-brake lamp. Fullscreen VOL, remaining time and the ±60s tape follow F-22's positions in 300ZX digits, and the `?` sits in F-22's corner. `OMARAPTOR_ZX_LAYOUT=A` (default) or `B`. The installer copies `skins/300zx.lua` only.
- **Live REMAIN tape (preview).** The fullscreen right-edge tape drains with a fractional top segment and a flat chase that travels the lit column once a second. Its readout is `T-` plus hundredths (`mm:ss.mmm`, or `h:mm:ss.mmm`). While paused the chase stops, the hundredths freeze, and the tape dims. The VOL tape does not animate. The dash REMAIN odometer stays `mm:ss`.
- **Tapes are 300ZX plates (preview).** The fullscreen VOL, REMAIN and ±60s tapes keep F-22's rectangles and seek behaviour, and are drawn as chamfered dash plates with lit and unlit segment blocks. The ±60s tape is a segment bar with a centre marker block, not a ruler. The corner `?` is a chamfered key cap. Chase colour on the REMAIN column is `D2FCA1`.

## 1.3.1

Z31 detail pass on the 1.3.0 dash, preview only (nothing installed). Each piece has a sandbox switch: `OMARAPTOR_ZX_V131=0` draws 1.3.0 again, `OMARAPTOR_ZX_BG=A|B|0` picks the face, `OMARAPTOR_ZX_TEAL=1` tries the optional Z31 teal tint (not the default).

- **SIGNAL is a Z31 tach window.** The left meter is a near-black window of 40 thin bars whose max heights follow the Z31 S-curve (low at the left, steep through the middle, nearly level at about 91% on the right). Live spectrum levels fill each column from the bottom in whole-segment steps, rebinned from the 28-band graph, with a cached bloom. A jade envelope traces the tops and turns red over the last 15% (the high-frequency redline); those columns light red. Unlit positions are dark ghosts. White face-print SIGNAL sits to the left of the window; scale numerals 40 120 400 1K 4K 12K sit underneath (the last two red), with a small x Hz unit. Peak caps are dropped — they fought the curve. MUTED still ghosts the meter; pause is still a flat floor.
- **Hero progress is a slim flat digital meter.** A single row of 96 fine, uniform-height segments sits in a thin-framed near-black window, like the Z31 SPEED readout. Jade fill with a whiter leading segment and a cached bloom; the last 8% of segments light red near the end. Jade speed-dots and time labels sit under the window. The meter is short so the hero can breathe; ELAPSED, REMAIN and the keys are unchanged. The whole window is the click and drag hit area. LIVE, HOLD and MUTE behave as before.
- **WINDOW keys move left.** SIZE-, SIZE+, FS and HELP sit as a slim key row under the SIGNAL tach (Z31 trip-button style, same keycaps, lamps and sub-labels, same functions and hotkeys). STATUS keeps PLAYBACK and VIEW and has more room to breathe.
- **Fuel-gauge language** on the cluster VOL, SPD, the fullscreen VOL and REMAIN towers and BUF: a rail on the left, a bracket scale with level marks (MIN/1/2/MAX, E/1/2/F, 0.5/1/2), a small amber warning lamp, a pictogram and a legend above a thin rule. The lamps light for mute (VOL), a non-1x speed (SPD), a low network buffer (BUF) and under 10% left (REMAIN). BUF is now a ten-bar stacked column with a seconds readout (still an indicator, not a control); the ring and line variants stay as `OMARAPTOR_ZX_BUF=A|B`.
- **Paused TURBO/SYSTEM** are four tall boxes in a slanted frame (CPU, TEMP, MEM, FAN) with a rail, a bracket scale, one thick marker block that jumps in twelfths, a pictogram and a small red lamp above, and a unit reading below. Real readings only.
- **Telltales** are lit lamp tiles: HOLD red, MUTE amber, ON AIR red, dark when off, with the pictogram cut dark into the lit face. HOLD and ON AIR keep their slow blink.
- **ELAPSED and REMAIN** sit in thin-framed black windows with ghost eights, a unit legend and a row of small dots. They still tick once a second.
- **Console face.** Deep smoky charcoal glass with a fine low-contrast grid, thin soft off-white frames and legends. The meter windows (signal, gauges, status, tach, readouts) stay near-black so the jade shines. Variant B (the default) is translucent so the video faintly shows through; variant A is the same charcoal, solid. The grid and a static top-edge glare are drawn once into the cached chrome, so nothing is added per frame.

## 1.3.0

Nik's left-to-right cleanup of the live 1.2.1 dash, one visual item at a time. Everything below is 300ZX-only; the F-22 skin is byte-identical. `OMARAPTOR_ZX_V13=0` (sandbox only) draws the 1.2.1 dash for comparison.

- **LED ticker.** The top strip is a 5x7 square-dot LED ticker with the current track title: jade lit dots, faint unlit dots behind them, dark smoked lens, amber TRK tag. A title that does not fit scrolls right to left (12 columns a second, looping with a gap, whole-column steps); a short title sits still. The small title line under the old bar is gone; `OMARAPTOR_ZX_TITLELINE=1` keeps it for comparison. The scroll costs no extra work when paused or hidden.
- **Telltale bank.** HOLD (circle-! brake lamp), MUTE (speaker-with-slash) and ON AIR sit in the ticker plate as Z31 warning lamps: dark and faintly visible when off, amber (MUTE) or red (HOLD, ON AIR) when lit. HOLD and ON AIR pulse slowly (0.7 s half period, one small timer, only while lit).
- **VOL tower (fullscreen, left)** follows the XPS system volume (HUD sysvol path, one step per keypress). The cluster VOL, wheel and Up/Down remain the player's own volume.
- **SIGNAL** is the spectrum only: full height, tighter segments, refined peak caps, unlit grid, Hz scale. L/R live in a thin pair of strips at the foot of STATUS (variant B), or are dropped (variant A, default).
- **BUF** is a passive ring dial (variant A, default) or a numeric with a thin fill line (variant B): seconds buffered ahead, in a quiet mid jade, never a tall stacked meter.
- **Hero.** The audio LEVEL bar is replaced by a 60-segment progress meter (bright leading segment, unlit segments ahead, ticks and quarter times). Click or drag seeks. The thin strip is gone. The five transport keys are chamfered keycaps with a lit legend and a sunk, solid-lit pressed state, and are taller.
- **STATUS** keys are grouped (PLAYBACK / VIEW / WINDOW) with a pilot lamp and a small sub-label on each. The LVL strip duplicated SIGNAL and is dropped.
- **POS tower** is a remaining-time tower: full at the start, draining top-down, mm:ss or h:mm:ss at the foot (remaining percent when it cannot fit). Click or drag seeks like the hero bar. It holds the last good position while mpv has no time-pos (it used to drop to 0 and jump) and shows the drag target while dragging.
- **MUTE** ghosts the meters to a faint level, keeps the real volume in amber, shows MUTED, lights the MUTE key amber and the MUTE telltale. **LIVE** lights the LIVE key and ON AIR telltale red with a slow blink; hero progress and POS switch to the LIVE state.
- **PAUSE.** The floating mid-screen panel is gone. The HOLD telltale lights, the hero says HOLD / PRESS PLAY TO RELEASE, the play key glows amber, and TURBO / SYSTEM (CPU, TEMP, MEM, FAN, real readings) sits in the hero as a dash gauge group while paused. Release drops the lamp and the group; the GO flash panel is not drawn.
- Scroll over the hero now changes the player volume (it stepped the system sink before).

## 1.2.1

CPU and glow pass on Option A. The design is unchanged.

- The `@zxband` real-audio meter graph runs single-threaded (`o=[threads=1,thread_type=0]`). libavfilter slice threading inside mpv made the 9-channel astats about four times dearer; mpv audio-only went from 16.3% to 10.8% of a core. The unused overall astats is off (`measure_overall=none`).
- The graph starts with `asetnsamples=n=2048:p=0`: fewer, larger frames (21-23 meter updates a second, still above the 14 Hz paint). Samples pass through untouched. Audio stays bit-exact on stereo, mono and 5.1.
- Meter rects land on the same 2x grid the mockup is drawn on, and strokes are placed the way Pillow draws a 2x wide line (whole-pixel width, the half-pixel side it falls on, and the included end pixel). Band match 0.9089 -> 0.969, window 0.9724 -> 0.991.
- The halo was re-swept after the snap (blur 1.4-2.0, alpha 0x00-0x60). Blur 1.6 / alpha 0x30 still scores best and is unchanged.
- Sandbox-only switches: `OMARAPTOR_ZX_NOSNAP=1` and `OMARAPTOR_ZX_NOLSNAP=1` turn the snapping off for comparison.

## 1.2.0

Option A, Faithful Z31. Coordinates, colours, chamfers, and segment counts are ported from `reference/optionA/render/option_a.py` and `zxlib.py`. The window is the 1600×900 design. Fullscreen uses the 1920×1080 design. The paused HOLD / TURBO / SYSTEM panel and the GO flash stay the 1.1.1 drawing.

- Lit Option A shapes use a tight halo (blur 1.6, ASS alpha 0x30). The core colour stays exact. HOLD digits keep the old triple bloom. Per-segment meters stay. A thinner halo and a solid-bar fill were measured and dropped; both cut the band score. Alpha 0x30 is the stopped pass (band 0.9089, was 0.9049).
- Labels use Chakra Petch Bold (`config/fonts/ChakraPetch-Bold.ttf`). The title is VT323. Small grey labels stay Medium.
- Playing paint is 14 Hz. Paused and hidden paint at 0 Hz. Peak hold stays on the wall clock. Plates and ghosts are one cached overlay. Meters, the playhead, and the slow readout (digits, caps, keys) are separate overlays and are not resubmitted when that layer's signature is unchanged.
- The 8-band `@zxband` filter is added only while the dash is visible, not LIGHT, and not paused. `@ytfeq` is removed while `@zxband` is installed and put back when `@zxband` leaves, including LIGHT and the switch back to F-22. Program level is the mean power of the program channels. Eight bandpass RMS values are interpolated to 28 spectrum bars. The sweep follows the overall level. Peak hold is 0.9 s. The level peak is 1.2 s. The suite's interleaved playing pairs were 128.8 versus 1.1.1 at 123.0 (+5.8). A separate 3-pair probe was about +7.4. The gap is 9-channel astats. A lower-rate meter either drops the metadata or runs at full rate again, so the graph is unchanged.
- CRUISE and RACE both draw Option A. The HUD cap is lit in RACE. AUTO defaults on and toggles the lamp locally.

## 1.1.1

The dash is the approved v4 construction (`reference/v4spec/render_v4.py`), 1:1 at a 1600×900 window and scaled uniformly at other sizes. Side tapes, the tall console, and the split transport squares are gone. Chamfers follow the construction. Digits are the polygon seven-segment with lean 0.1.

- Night 1 and Night 2 draw the same veil as F-22. Level 0 clears a leftover veil.
- The F-22 meter timer is killed while 300ZX is the skin and restored on the switch back.
- Playing paint is 8 Hz. The bloomed live overlay is submitted on the next turn. The recorded tick is this thread's CPU time.
- A hidden dash does not keep a parked overlay submit, and it does not keep the flush, system-volume, or paint timers.
- The first paint waits until the script has published the skin. The skin property is set while the script loads. Activation runs 0.20 s later, after the opening VO reconfig. Removing the F-22 overlay is scheduled after that property is visible.
- The seven-segment sharp layer uses blur 0.25. A wider digit halo, a toned core, HUD scanlines, and a lighter glass fill were measured against the mockup and reverted. Tone matching stopped after that pass.

## 1.1.0

Vector ASS dash. The 117 MB sprite atlas, the full-frame Lua compositor, and the Python bakers are gone. Nothing in this skin starts a process per frame.

- RACE is the locked v4 cluster, plus the larger system-volume tape on the left and the REM tape on the right.
- CRUISE is the short bar: no side tapes, no grid, no signal column.
- Paused RACE opens the TURBO/SYSTEM panel. A real unpause flashes GO once for under half a second.
- While playing, the dash stays up when the pointer is on it and hides after the same 7 s timeout as F-22. Leaving the window hides it immediately. Paused does not hide.
- SIGNAL is a scrolling mirrored level. L/R meters read the HUD's existing `@ytfeq` astats. `@zxvis` is created only when that filter is missing, and removed only if this skin added it.
- SHIFT is the seek drag. The 0/5/10/15/20 marks sit inside that box. There is no ±60 scrub ruler.
- Digits are DSEG7. Small labels are Chakra Petch Medium, which is the family name libass actually indexes. The title and the OMARAPTOR wordmark are VT323. Glow is `\bord1` only.
- Square 1 px frames. The mockup's tiny chamfer is intentionally not reproduced.
- If this module fails to load, the HUD falls back to F-22 and logs the error.
