/// Material Design 3 perceptual color scheme generator built on `dui.color` OKLCH tonal math.
module dui_material.scheme;

import dew : ColorRgba;
import dui.color : contrastRatio, Oklch, oklchToRgb, rgbToOklch;
import dui.theme : ThemeMode;
import std.algorithm : clamp;

/// Complete Material Design 3 semantic color role palette.
struct Material3ColorScheme
{
    ColorRgba primary;
    ColorRgba onPrimary;
    ColorRgba primaryContainer;
    ColorRgba onPrimaryContainer;

    ColorRgba secondary;
    ColorRgba onSecondary;
    ColorRgba secondaryContainer;
    ColorRgba onSecondaryContainer;

    ColorRgba tertiary;
    ColorRgba onTertiary;
    ColorRgba tertiaryContainer;
    ColorRgba onTertiaryContainer;

    ColorRgba error;
    ColorRgba onError;
    ColorRgba errorContainer;
    ColorRgba onErrorContainer;

    ColorRgba surface;
    ColorRgba surfaceContainerLowest;
    ColorRgba surfaceContainerLow;
    ColorRgba surfaceContainer;
    ColorRgba surfaceContainerHigh;
    ColorRgba surfaceContainerHighest;

    ColorRgba onSurface;
    ColorRgba onSurfaceVariant;
    ColorRgba outline;
    ColorRgba outlineVariant;

    ColorRgba scrim;
}

private float wrapHue(float h) @safe @nogc pure nothrow
{
    while (h < 0.0f) h += 360.0f;
    while (h >= 360.0f) h -= 360.0f;
    return h;
}

private ColorRgba toneColor(float hDeg, float c, float l) @safe @nogc pure nothrow
{
    return oklchToRgb(Oklch(clamp(l, 0.0f, 1.0f), c > 0.0f ? c : 0.0f, wrapHue(hDeg), 1.0f));
}

private ColorRgba ensureAccessibleOn(ColorRgba bg, ColorRgba candidate, float minRatio = 4.5f) @safe @nogc pure nothrow
{
    if (contrastRatio(bg, candidate) >= minRatio)
        return candidate;
    const white = ColorRgba.rgb(255, 255, 255);
    const ink = ColorRgba.rgb(18, 18, 22);
    return contrastRatio(bg, white) >= contrastRatio(bg, ink) ? white : ink;
}

/// Generate a complete Material 3 light or dark color scheme from a single brand `seed` color.
Material3ColorScheme material3ColorSchemeFromSeed(ColorRgba seed, ThemeMode mode) @safe @nogc pure nothrow
{
    const auto base = rgbToOklch(seed);
    const float h = base.c < 0.01f ? 265.0f : base.h;
    const float pC = clamp(base.c, 0.08f, 0.22f);
    const float sC = clamp(base.c * 0.34f, 0.025f, 0.075f);
    const float tH = wrapHue(h + 60.0f);
    const float tC = clamp(base.c * 0.50f, 0.045f, 0.11f);
    const float eH = 25.0f;
    const float eC = 0.17f;
    const float nC = clamp(base.c * 0.05f, 0.004f, 0.014f);
    const float nvC = clamp(base.c * 0.09f, 0.008f, 0.024f);

    Material3ColorScheme cs;
    cs.scrim = ColorRgba.rgba(0, 0, 0, 110);

    if (mode == ThemeMode.light)
    {
        cs.primary = toneColor(h, pC, 0.48f);
        cs.onPrimary = ensureAccessibleOn(cs.primary, toneColor(h, pC * 0.2f, 1.0f));
        cs.primaryContainer = toneColor(h, pC * 0.55f, 0.90f);
        cs.onPrimaryContainer = ensureAccessibleOn(cs.primaryContainer, toneColor(h, pC * 0.7f, 0.22f));

        cs.secondary = toneColor(h, sC, 0.46f);
        cs.onSecondary = ensureAccessibleOn(cs.secondary, ColorRgba.rgb(255, 255, 255));
        cs.secondaryContainer = toneColor(h, sC * 0.9f, 0.90f);
        cs.onSecondaryContainer = ensureAccessibleOn(cs.secondaryContainer, toneColor(h, sC * 1.1f, 0.22f));

        cs.tertiary = toneColor(tH, tC, 0.48f);
        cs.onTertiary = ensureAccessibleOn(cs.tertiary, ColorRgba.rgb(255, 255, 255));
        cs.tertiaryContainer = toneColor(tH, tC * 0.75f, 0.90f);
        cs.onTertiaryContainer = ensureAccessibleOn(cs.tertiaryContainer, toneColor(tH, tC * 0.9f, 0.22f));

        cs.error = toneColor(eH, eC, 0.46f);
        cs.onError = ensureAccessibleOn(cs.error, ColorRgba.rgb(255, 255, 255));
        cs.errorContainer = toneColor(eH, eC * 0.45f, 0.91f);
        cs.onErrorContainer = ensureAccessibleOn(cs.errorContainer, toneColor(eH, eC * 0.75f, 0.22f));

        cs.surface = toneColor(h, nC, 0.985f);
        cs.surfaceContainerLowest = ColorRgba.rgb(255, 255, 255);
        cs.surfaceContainerLow = toneColor(h, nC, 0.965f);
        cs.surfaceContainer = toneColor(h, nC * 1.15f, 0.945f);
        cs.surfaceContainerHigh = toneColor(h, nC * 1.25f, 0.922f);
        cs.surfaceContainerHighest = toneColor(h, nC * 1.35f, 0.90f);

        cs.onSurface = ensureAccessibleOn(cs.surface, toneColor(h, nC * 1.2f, 0.20f), 7.0f);
        cs.onSurfaceVariant = ensureAccessibleOn(cs.surfaceContainerHighest, toneColor(h, nvC, 0.36f), 4.5f);
        cs.outline = toneColor(h, nvC, 0.56f);
        cs.outlineVariant = toneColor(h, nvC * 0.8f, 0.83f);
    }
    else
    {
        cs.scrim = ColorRgba.rgba(0, 0, 0, 156);

        cs.primary = toneColor(h, pC * 0.85f, 0.78f);
        cs.onPrimary = ensureAccessibleOn(cs.primary, toneColor(h, pC * 0.65f, 0.22f));
        cs.primaryContainer = toneColor(h, pC * 0.72f, 0.34f);
        cs.onPrimaryContainer = ensureAccessibleOn(cs.primaryContainer, toneColor(h, pC * 0.35f, 0.92f));

        cs.secondary = toneColor(h, sC * 0.9f, 0.78f);
        cs.onSecondary = ensureAccessibleOn(cs.secondary, toneColor(h, sC * 0.8f, 0.24f));
        cs.secondaryContainer = toneColor(h, sC * 0.9f, 0.34f);
        cs.onSecondaryContainer = ensureAccessibleOn(cs.secondaryContainer, toneColor(h, sC * 0.5f, 0.92f));

        cs.tertiary = toneColor(tH, tC * 0.85f, 0.80f);
        cs.onTertiary = ensureAccessibleOn(cs.tertiary, toneColor(tH, tC * 0.75f, 0.24f));
        cs.tertiaryContainer = toneColor(tH, tC * 0.7f, 0.35f);
        cs.onTertiaryContainer = ensureAccessibleOn(cs.tertiaryContainer, toneColor(tH, tC * 0.4f, 0.92f));

        cs.error = toneColor(eH, eC * 0.82f, 0.76f);
        cs.onError = ensureAccessibleOn(cs.error, toneColor(eH, eC * 0.7f, 0.22f));
        cs.errorContainer = toneColor(eH, eC * 0.7f, 0.34f);
        cs.onErrorContainer = ensureAccessibleOn(cs.errorContainer, toneColor(eH, eC * 0.35f, 0.92f));

        cs.surface = toneColor(h, nC, 0.17f);
        cs.surfaceContainerLowest = toneColor(h, nC, 0.135f);
        cs.surfaceContainerLow = toneColor(h, nC * 1.1f, 0.20f);
        cs.surfaceContainer = toneColor(h, nC * 1.2f, 0.225f);
        cs.surfaceContainerHigh = toneColor(h, nC * 1.3f, 0.255f);
        cs.surfaceContainerHighest = toneColor(h, nC * 1.4f, 0.285f);

        cs.onSurface = ensureAccessibleOn(cs.surfaceContainerHighest, toneColor(h, nC * 0.8f, 0.92f), 7.0f);
        cs.onSurfaceVariant = ensureAccessibleOn(cs.surfaceContainerHighest, toneColor(h, nvC, 0.80f), 4.5f);
        cs.outline = toneColor(h, nvC, 0.58f);
        cs.outlineVariant = toneColor(h, nvC * 0.8f, 0.35f);
    }
    return cs;
}

unittest
{
    import dui.color : wcagLuminance;

    const ColorRgba[4] seeds = [
        ColorRgba.rgb(75, 139, 255),   // Cobalt
        ColorRgba.rgb(103, 80, 164),   // M3 Baseline Violet
        ColorRgba.rgb(15, 157, 88),    // Emerald
        ColorRgba.rgb(233, 30, 99),    // Magenta
    ];

    foreach (seed; seeds)
    {
        const light = material3ColorSchemeFromSeed(seed, ThemeMode.light);
        assert(contrastRatio(light.primary, light.onPrimary) >= 4.5f);
        assert(contrastRatio(light.primaryContainer, light.onPrimaryContainer) >= 4.5f);
        assert(contrastRatio(light.error, light.onError) >= 4.5f);
        assert(contrastRatio(light.surface, light.onSurface) >= 7.0f);
        // Light surface container ladder monotonically darkens.
        assert(wcagLuminance(light.surfaceContainerLowest) >= wcagLuminance(light.surfaceContainerLow));
        assert(wcagLuminance(light.surfaceContainerLow) >= wcagLuminance(light.surfaceContainer));
        assert(wcagLuminance(light.surfaceContainer) >= wcagLuminance(light.surfaceContainerHigh));
        assert(wcagLuminance(light.surfaceContainerHigh) >= wcagLuminance(light.surfaceContainerHighest));

        const dark = material3ColorSchemeFromSeed(seed, ThemeMode.dark);
        assert(contrastRatio(dark.primary, dark.onPrimary) >= 4.5f);
        assert(contrastRatio(dark.primaryContainer, dark.onPrimaryContainer) >= 4.5f);
        assert(contrastRatio(dark.error, dark.onError) >= 4.5f);
        assert(contrastRatio(dark.surface, dark.onSurface) >= 7.0f);
        // Dark surface container ladder monotonically brightens.
        assert(wcagLuminance(dark.surfaceContainerLowest) <= wcagLuminance(dark.surfaceContainerLow));
        assert(wcagLuminance(dark.surfaceContainerLow) <= wcagLuminance(dark.surfaceContainer));
        assert(wcagLuminance(dark.surfaceContainer) <= wcagLuminance(dark.surfaceContainerHigh));
        assert(wcagLuminance(dark.surfaceContainerHigh) <= wcagLuminance(dark.surfaceContainerHighest));
    }
}
