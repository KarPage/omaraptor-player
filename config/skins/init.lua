-- OmaRaptor skin registry (Winamp-classic contract).
-- Each id is a complete skin: HUD + help + menus + OSD + volume + playlist.
-- "f22" is the base skin (built-in HUD). "300zx" adds its compositor module.
-- Missing surfaces in a later package fall back to F-22, like Winamp's base skin.
return {
  { id = "f22",   name = "F-22",  file = nil,        theme = "theme.lua" },
  { id = "300zx", name = "300ZX", file = "300zx.lua", theme = "theme.lua" },
  { id = "golf2", name = "GOLF II", file = "golf2.lua", theme = "theme.lua" },
}
