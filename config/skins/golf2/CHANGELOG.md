# GOLF II

## 0.2.7

- END clearance tweak (Nik, 9:46 PM): the last major label is kept whenever it fits beside the red END label, using about 2 digit widths of clear space between the two edges instead of the full 1.5x label spacing. 5:00 comes back on a 5:57 song at 1920 and wider. On a 0:45 song, 0:40 physically overlaps END at every width, so it stays dropped. Label spacing between majors is unchanged.

- TIME ruler label spacing (Nik, 8:59 PM, fullscreen on a 1:38:14 track): the labelled major step is now chosen from the measured label text width (Chakra Petch Bold glyph advances at the drawn screen-pixel font size, including \fsp) plus a clear gap. Centre-to-centre spacing must be at least 1.5x the longest label and at least the label plus 3 digit widths. Nice majors: 10 s, 15 s, 30 s, 1, 2, 5, 10, 15, 30 min, 1 h. A 1:38:14 track now gets 15-minute majors at 1280, 1920 and fullscreen widths. Medium and minor ticks stay denser. The red END label uses its measured width, and a last major label that would come within the clear gap of it is dropped. The tick-count bound (400) thins minor then medium ticks on its own. Nothing else changed.

## 0.2.6

- The left SYS VOL column and the right REMAIN column are removed from Golf completely, in window and fullscreen (Nik, 7:47 PM). Their draw code, hit areas, drag and wheel handling, and the 0.25 s wpctl system-volume poll with its 60 fps roll timer are gone. The dash VOL meter (drag and click), the dash clock, ELAPSED and REMAIN readouts and the ? button are unchanged.
- TIME scale (Nik, 7:56 PM): the generic 1-8 scale under the LED track is replaced by a real per-song time ruler: labelled major ticks (1:00, 2:00 ...), medium ticks at half the major step and small ticks in between; it ends at the song's real duration with an END label showing that time (e.g. END 5:57). Steps adapt to length and pixel width so labels never collide at 1280; live streams or unknown durations fall back to plain unlabelled ticks with LIVE. The layout is cached per duration and size and recomputed only on file load, duration change or resize. Tick counts are bounded (max 400) against forged durations. The 32-LED track and its linear fill are unchanged.
- Telltales (Nik, 7:48 PM): lighter strokes, about halfway between 0.2.4 and 0.2.5. One on/off scheme for all 11: OFF is the same dark neutral plate with a dim glyph; ON is a bright plate in that telltale's colour with a dark knockout glyph. Same 26x20 cells, same hit areas.
- SOUND spectrum (Nik, 8:03 PM): clicking or dragging the spectrum no longer seeks. Only the TIME row under it (the 32-LED meter, the ruler ticks and its labels, design y 800-834) seeks on click and drag, as before. A click on the spectrum cycles the visualizer style: LED bars, mirrored VU (bars grow up and down from a centre line, red only on the outer tips) and a thin oscilloscope-style wave line (mirrored, with peak caps), then back to the bars. All three use the same band levels and peak-hold, with no extra filters. The chosen style is saved in `golf2-vis` next to `golf2-odo`, written only on change, and restored on restart. A small key-cap hint (LED BARS / MIRRORED VU / SCOPE) shows for about 1 s after switching.
- TIME ruler: the "SCALE" caption at the left of the label row is removed because it crowded the first time label.

## 0.2.5

- Side tapes (SYS VOL left, REMAIN right) are slimmer and shorter: the block column is 34 px wide at 1920 (was 40) and 60 % of the edge-rectangle height, with its top at 47 %. Labels and 7-segment readouts are larger relative to the column. Value mapping (drag / click) follows the drawn column. Hit areas are unchanged.
- The top-centre ±60 s timer and elapsed box are removed on Golf only (they obstructed the view). F-22 keeps its own. The rectangle is still computed for geometry and the dump, but is neither hit-tested nor drawn, and clicks there no longer seek.
- Telltale icons got a second, bolder pass (about 6 % larger inside the same 26x20 cell, thicker strokes, heavier rings and arrowheads) so they read at 1280; the dash does not grow. Every icon is redrawn as a clean vector graphic: speaker (dash VOL + SYS VOL), ISO 2575 coolant thermometer-in-waves, and the 11 dash telltales (play, ISO brake (!), mute speaker+slash, repeat loop, live broadcast, auto ring-arrow, HUD windshield, pin, night crescent+star, CC caption box, speed dial). Curves use cubic Beziers / arcs at quarter-pixel precision.
- Dash VOL block (Nik, 6:54 PM): the coolant thermometer is removed from the block, the meter is thinner (20 px blocks, 5 px rail) and centred in the block, the speaker icon and VOL label are centred over it, and the % sign is a bold vector glyph about 70 % of the digit height. Drag, click, rail and 1 % marker are unchanged.
- Label legibility (Nik t4468u applied to Golf): every caption is large, bold and readable from a distance on 1280 and 1600 as well as 1920. Bright printed-legend ink, a screen-pixel floor so captions never go below ~12–15 px, bigger SOUND / TIME / SCALE / ELAPSED / REMAIN / D-H-M-S / cs / VOL / tape labels and footers. No hairline text. Unlit telltale glyphs are brighter.
- Carries the live skin-switch fix (0f53d39): shared `struct omr_timespec` clock_gettime declaration in pcall, replacing `g2_timespec` (colon-blink wall clock and thread clock).
- Everything else in 0.2.4 is unchanged. The HUD script, theme, init and 300ZX skin are byte-identical to 72b2cdc, and F-22 is at 0 px.


## 0.2.4

- The three edge instruments (left SYS VOL, right REMAIN, top-centre time) are rebuilt in the Golf VDO dash language. The F-22 ruler graduations, number scale, pointer flags and gradient panels are gone. Same places, same rectangles, same functions.
- Every instrument sits in a dark VDO bezel with recessed windows like the dash, with chunky solid blocks with gaps (unlit ghost blocks stay visible), 7-segment digits over ghost 8s and small caps legends in the dash font.
- SYS VOL: a speaker icon with the SYS VOL label, a bigger 7-segment percentage in its own window, and a column of 20 blocks at 5 % each with red on top, green in the middle and amber at the bottom like the dash VOL. The top block fills in five slices, so every 1 % step shows. It still tracks system volume live, drags, clicks and wheels in 1 % steps, and MUTED turns it orange.
- REMAIN: a block column plus a 7-segment H:MM:SS with small ticking hundredths, a minus mark and a blinking colon, in the Golf GTI 16V digital style. The top block drains by fractions of a block, a light chases down the lit blocks once a second, and it freezes and dims while paused. The LIVE variant counts up with a plus mark and shows HOLD while paused. It still shows DUR at the bottom.
- Top time tape: 48 blocks of 2.5 s covering minus and plus 60 s. Lime behind the playhead, ghost ahead, dark outside the media, an amber playhead cursor, and a Golf bezel tab with the 7-segment elapsed time and thousandths. Click or drag still seeks relative to the playhead.
- The "?" corner button is a Golf bezel with a lit "?" in a recessed window, same spot and hit area as F-22's, same help panel.
- Everything else in 0.2.3 is unchanged. The HUD script, theme, init and 300ZX skin are byte-identical to 72b2cdc, and F-22 is at 0 px.

## 0.2.3

- Title ticker fills the whole title window, scrolling smoothly edge to edge and clipped cleanly at the frame. Short titles still sit still.
- TEMP window: a ghost 88 shows behind the digits, the digits are centred, bigger and moved right, and the °F / °C legend is much bigger. Snowflake, click cycle, long-press unit toggle and the offline "--°" are unchanged.
- VOL coolant gauge: clean solid lit and dim blocks (no hatch lines) in zone colours, red on top, green in the middle, amber and yellow at the bottom, matching the side strip. The speaker icon moves to the top next to the VOL label. A bigger 7-segment percentage with ghost 8s updates live, a thin marker on the strip tracks every 1 %, and an ISO coolant-thermometer-in-waves symbol is added. Drag and click are unchanged.
- SYS leaves the dash. The logo, SOUND and TIME are rebalanced on the left.
- Edge instruments mirror F-22 pixel for pixel (same rectangles, same show and hide rules): a SYS VOL tape on the left edge (drag, click, wheel, pointer box with % readout, 1 % steps), a REMAIN tape on the right edge (T-0 at the bottom up to the duration, pointer box descending, DUR readout, LIVE variant), and a top-centre ±60 s time tape (click or drag to seek, elapsed box with milliseconds). All in Golf's VDO segment-LCD style with ghost 8s.
- The REMAIN tape reads as a live countdown, distinct from the steady SYS VOL tape: the top cell drains by fractions of a cell, a light chases down the lit column once a second in step with the seconds, and the hundredths tick. While paused it freezes and dims slightly. It animates only while playing, on the existing play tick.
- A "?" skin and help button sits top right where F-22's is, same hit area, and opens the help panel with the SKIN switcher. The dash HELP key stays.
- System volume follows wpctl live, one percent at a time with no skips (keys, wpctl, other apps, drag). Polled every 0.25 s with an async wpctl call while the dash is visible, never blocking mpv, and a 60 Hz roll only while the value is moving.
- The tapes show in fullscreen FULL, like F-22. Windowed and CRUISE keep the "?" but not the tapes.
- The HUD script, theme, init and the 300ZX skin are byte-identical to 72b2cdc.

## 0.2.2

- Key row: one element per key, big and bold. Transport keys (PREV, REW, PLAY/PAUSE, FF, NEXT) show only standard glyphs. The rest are large word labels (SPEED- / SPEED+, MUTE, REPEAT, AUTO, HUD, PIN, NIGHT, CC, FULL, SIZE- / SIZE+, HELP, NEW, LIST). Silkscreen group labels are gone. Latched keys stay pressed in, with a flat LED slot that is a dim visible bar when off and a solid function-colour bar when on.
- CRUISE no longer traps you: a slim KEYS tab stays on the bezel lip, and a click, the H key, or the HUD telltale brings the row back.
- Mute and repeat telltales use a simple speaker-with-slash and two opposing rectangular arrows.
- REMAIN keeps the odometer and adds a smaller .CC hundredths field (cs legend) after SS. It counts down only while playing, on the existing play tick, and hides or freezes with LIVE.
- Telltale row is flat Mk2 VDO: rectangular backlit colour blocks between two thin rules, lit as solid ISO-colour fills with knockout glyphs, unlit as dim tinted rectangles with a faint glyph. Same hit boxes and functions. On/off fades in about 100 ms.
- VOL takes the full right-edge slot as a coolant-gauge tribute: a wide teal/green segment column with fine lines, a maroon cap that lights red at 100% and above, a thin red/white/yellow side strip, and a simple speaker glyph at the lower left. The LCD percentage and drag stay.
- SYS moves to the far left, a slim quiet teal column by the logo / SOUND / TIME, as tall as the spectrum, still draggable for system volume.
- The left window defaults to OUTSIDE TEMP (click cycle TEMP → ODO → TRIP → TRK, TRK only with a playlist). Large digits plus a small °F/°C legend, and a snowflake that lights at or below 37°F / 3°C. A long press in TEMP toggles the unit (saved, default °F). Temperature comes from Open-Meteo at city level only (default Los Angeles 34.05, -118.24 in ~/.config/omaraptor/golf2.conf). Fetched asynchronously with curl (5 s timeout) at launch and every 15 minutes, cached in $XDG_STATE_HOME/omaraptor/golf2-temp. Stale (>2 h) or offline shows a dim "--°". No street address, no per-frame work, no new dependency beyond curl.

## 0.2.1

- Speed telltale (the orange SPD lamp): left-click steps up through the speed table and wraps from 2x back to 1x (not 0.5). Right-click steps down and stops at 0.5. Middle-click or a long press resets to 1x. The SPD- / SPD+ keys still clamp. Bound only while the Golf skin is active; the HUD script is unchanged.
- Telltale row restyled as Mk2-era warning lights: a black recessed strip, smoked lens cells, thin dividers, a faint unlit outline, and an ISO-colour glyph with a soft stacked bloom when lit (no blur). AUTO, HUD and CC are symbols, not text. Same positions, hit boxes and functions.
- VOL is a proper level meter: lower green, upper amber, top two red, lit to the current volume, plus a small LCD percentage. SYS is a slimmer teal/white column with no red zone (it still adjusts system volume on drag; it is not a read-only buffer). Both legends are VDO-sized.
- All 20 keys have a larger icon over a smaller label. Toggle keys (PLAY while playing, MUTE, RPT, AUTO, HUD, PIN, NITE, CC, FS) sit pressed-in with a lit icon; momentary keys only dip when pressed. The row is grouped with silkscreen labels, same function order: TRANSPORT | SPEED | AUDIO | MODE | SIZE | SYSTEM.
- Timeline under the spectrum is a 32-cell LED strip that fills left to right (lime, then amber/red in the last eighth). Unlit red-zone cells stay red-tinted. The playhead and click/drag seek stay. 1-8 digits are bolder, ticks are heavier, and an END label marks the red zone.
- Clock colon blinks once a second (on for 0.5 s, off for 0.5 s, wall-clock aligned). When the colon is off, the ghost colon shows through, so a paused player only redraws when the colon state changes (0.5 s timer). AM/PM type is larger.
- REMAIN is a fixed-width odometer, always -DD:HH:MM:SS, with drum-window cells, ghost 8s, slightly dimmer leading zeros, and D H M S under the groups. Minus stays; LIVE still replaces the count for streams.
- The left window is a real ODO / TRIP / TRK. Default ODO is lifetime play time (not paused), shown as HHH:MM, persisted in $XDG_STATE_HOME/omaraptor/golf2-odo (or ~/.local/state/omaraptor/), written at most every 60 s and on quit, never per frame. Click cycles ODO → TRIP (this session, resets each launch) → TRK (playlist n/total, skipped when the playlist has one entry or fewer). The legend switches in the larger label style. A long press on TRIP resets the trip and shows a tiny RESET hint.


## 0.2.0 (polish-v1)

- Compact cluster along the bottom: 198 px of 900 (22 %) at 1600x900 and 238 of 1080 at 1920x1080, close to the F-22 bottom bar (about 180 px). Anchored to the bottom edge in window and fullscreen, so the video stays visible above it.
- Premium finish: every segment, bar, needle and icon is drawn at quarter-pixel precision (ASS \p3), so libass anti-aliases the edges. Digits are pointed hexagonal 7-segment cells with the Digifiz forward lean. Recessed smoked LCD glass with an inner shadow, a faint sheen and a lit lower lip; machined charcoal bezel with sharp chamfered corners, top light and bottom shade, and a soft contact shadow over the video. No blur anywhere.
- The curved bar graph is the SOUND visualizer: 48 bars under the Digifiz tach curve, driven by an 8-band side-chain meter (60 Hz to 16 kHz), fast attack, smooth release, short peak hold. The tops of loud bars run into red.
- The 1-8 scale under it is the seek timeline: a lime progress line and needle; click or drag anywhere on the graph or scale to seek. The printed redline from 7 to 8 lights and the needle turns red near the end.
- The big LCD shows ELAPSED time (m:ss, h:mm:ss past an hour). REMAIN under it counts down (-m:ss); live streams show LIVE.
- The clock is 12-hour with printed AM / PM legends (the lit one shows), e.g. 11:06 PM.
- Molded early-90s push buttons: dark plastic with a lighter top face, top highlight, bottom lip, drop shadow, bold white legends (PLAY in lime). A press shows the key pushed in with a lime legend for 0.18 s, then it springs back. Every key does the F-22 action; HUD now goes through the same path as the H key (it used to call a missing function and did nothing).
- HUD / H toggles CRUISE: the key row folds away for an even smaller dash; the HUD lamp brings it back.
- Merged or dropped: MFA page (now the elapsed/remaining pair), the km/h speed readout (player volume is the VOL column), the coolant meter (the visualizer is the level), the fuel/buffer window, the big reserve R (the RPT lamp shows repeat), the MFA lamp, and the face-print chips. The odometer stays (track number, BOBI at power-on).
- Dedication B stays the default: "Bobi's Golf 2 GTi Mk2" next to the VDO mark at the same weight, and BOBI on the odometer for about a second at power-on.

## 0.1.1 (switch-v1 HUD note)

- No change to golf2.lua or its look. The keyboard panel's SKIN switch now lists GOLF II next to 300ZX (F-22 | 300ZX | GOLF II), so all three switch live; the `?  /  ESC  CLOSE` label closes the panel on click.

## 0.1.1

- Dedication B is the default: the mixed-case legend "Bobi's Golf 2 GTi Mk2" under the VDO mark, plus a one-second power-on sweep that writes BOBI on the odometer, then the track number. Amber and all-caps stay behind their flags. `OMARAPTOR_GOLF2_DEDICATION=a` or `off` still work.
- The legend is the same size and weight as the VDO mark, so it reads at the normal window size.
- The odometer shows bOBI in 7-segment letters during the dedication sweep, with the ghost 8s left behind each letter.
- The lit reserve R is the same segment letter as the ghost.
- Ghost 8s in the speed, odometer, clock, MFA and fuel windows are faint Digifiz unlit segments: visible, but clearly dimmer than the lit lime, so BOBI and 100 read cleanly.
- The dedication legend is the same face as VDO, larger, so the i in GTi keeps its dot. The caps line is the same sentence.
- System volume is a slim segmented column inside the face, with a SYS legend. The empty band under the title is shorter.
- Each lamp has a Digifiz pictogram: play, brake (!), mute, repeat, live, AUTO, HUD, pin, moon, CC, speed, MFA page.

## 0.1.0

VW Golf MK2 GTI 16V VDO Digifiz, drawn for Bobi.

- Cached face print (ghost segments, frames, legends, pictograms) and a lit overlay that resubmits only when its signature changes.
- Tach is playback progress, 64 steps of 125 rpm, red from 7125. Speed window is player volume. Temp column is one side-chain RMS.
- Lamp row, MFA, clock, odometer, fuel and the red R. Charcoal keys keep the full 300ZX control set, plus a system-volume slider.
- Dedication default A: the legend "Bobi's Golf 2 GTi Mk2" under VDO, and the ordinary segment test. Flag B adds a one-shot BOBI sweep.
- Audio side chain uses threads=1, measure_overall=none and asetnsamples=2048. The program channels are copied through.
