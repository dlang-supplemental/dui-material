# dui-material

Material Design 3 theme pack, perceptual OKLCH `ColorScheme.fromSeed`, and thin M3 component wrappers built on top of [`dui`](https://github.com/dlang-supplemental/dui) and [`dew`](https://github.com/dlang-supplemental/dew).

## Highlights

- **Perceptual `material3ColorSchemeFromSeed(seed, mode)`** powered by `dui.color` OKLCH tonal stops with guaranteed contrast across light and dark modes.
- **Official `DuiThemePack` catalog registration** (`registerMaterial3Themes()`):
  - `"material-3"` — Material 3 with procedural `InkSparkle` ripples, 8%/10%/10% state layers, pill buttons, blurred elevation shadows, and spring-animated controls.
  - `"material-3-ripple"` — Material 3 with classic radial `InkRipple` waves.
- **Thin M3 component wrappers**: `M3FilledButton`, `M3FilledTonalButton`, `M3OutlinedButton`, `M3TextButton`, `M3ElevatedButton`, `M3IconButton`, `M3Fab`, `M3ExtendedFab`, `M3Switch`, `M3SegmentedButton`, `M3Chip`, `M3Card`, `M3AppBar`, `M3NavigationRail`.

## Usage

```d
import dui;
import dui_material;

registerMaterial3Themes();

DuiApp app;
app.theme.useThemePack("material-3", ColorRgba.rgb(103, 80, 164), true);
```

## License

BSL-1.0. Material Design 3 interaction timings, state-layer opacities, and tonal concepts are informed by Flutter's Material library (BSD 3-Clause) and Material Color Utilities (Apache-2.0).
