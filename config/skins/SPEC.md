# OmaRaptor skin spec (Winamp 2.x classic, 1997–98)

A skin is not an overlay *on* the player. It **is** the player. One package
restyles every surface at once, the switch is instant, and the picture shows
through wherever the skin does not draw (Winamp's `region.txt`).

Classic Winamp shipped a folder or `.wsz` zip of fixed-role bitmaps and a few
text palettes. Missing files fell back to the Base Skin. OmaRaptor follows
that contract: F-22 is the base skin; 300ZX (and any later skin) is a complete
package under the same surfaces.

## Winamp file → OmaRaptor surface

| Winamp classic | Role | OmaRaptor surface |
|---|---|---|
| `main.bmp` | Main window chrome | `hud` — F-22 instruments or the 300ZX dash |
| `region.txt` | Transparent regions | Straight-alpha BGRA / ASS; video shows through undrawn pixels |
| `cbuttons.bmp` | Transport buttons | `transport` — prev / play / seek / next |
| `numbers.bmp` / `nums_ex.bmp` | Time digits | `digits` — ELP / REM / clocks |
| `text.bmp` | Title marquee font | `title` — live `media-title`, never demo/placeholder copy |
| `viscolor.txt` | Visualizer palette | `vis` — signal / waveform / VU colours |
| `eqmain.bmp` | Equalizer window | `eq` — meter, volume, night |
| `volume.bmp` | Volume slider | `volume` — volume / mute popup |
| `pledit.bmp` + `pledit.txt` | Playlist frame + colours/font | `playlist` — track info / playlist / link popup |
| `titlebar.bmp` / `gen.bmp` | Other windows | `help` — keyboard / help panel, menus, OSD, side panels, arm card |

A skin package is a folder under `~/.config/omaraptor/skins/<id>/` plus a
row in `init.lua`. It exports a `theme` table (palette, fonts, progress
stops) that **every** HUD surface reads from. Switching `f22` ↔ `300zx`
swaps the theme in one call and remakes the visible surfaces; F-22 values
are the live 1.0.4/1.0.6 constants so the F-22 look stays byte-identical
when that skin is selected.

## Rules

1. One package defines *all* surfaces. A half-skin is a bug, not a look.
2. Switch is instant (target under 200 ms). No subprocess, no per-frame Python.
3. Video shows through where the skin is not drawn.
4. Live data only (real title, time, volume). No demo/placeholder copy.
5. HOLD (paused) shows the main HUD; GO / playing matches F-22 hide behaviour:
   the dash stays up while the pointer is on it or the 7 s timeout has not
   fired, then it clears to clean video (plus the same brief play/pause flash
   F-22 already uses).
6. Anything a package omits falls back to the F-22 base skin.
