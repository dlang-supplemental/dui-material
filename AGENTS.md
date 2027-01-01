# Agent notes — dui-material

- DUB package: `dui-material`; repo: `dlang-supplemental/dui-material`
- License: BSL-1.0 (with BSD 3-Clause / Apache-2.0 design attribution in `LICENSE`)
- Depends on `dui` (`~>0.8.20`) and `dew` (`~>0.1.31`). Keep `dub.sdl` registry-safe; never commit local paths in `dub.selections.json`.
- Keep `VERSION` and `dub.sdl` `version` in sync.
- Register theme packs via `registerMaterial3Themes()` using `dui.theme.registerDuiThemePack`.
- All color math uses `dui.color` OKLCH primitives; never duplicate raster/ink/clip math here.
