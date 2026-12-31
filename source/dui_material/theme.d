/// Material Design 3 `ThemeTokens` builder and `DuiThemePack` catalog registration.
module dui_material.theme;

import dew : ColorRgba;
import dui.ink : InkEffectKind, InteractionStyle;
import dui.theme : defaultDuiFontFamily, DuiThemePack, DuiThemePair, lerpColor,
    registerDuiThemePack, ThemeColors, ThemeMetrics, ThemeMode, ThemeTokens;
import dui_material.scheme : material3ColorSchemeFromSeed, Material3ColorScheme;

/// Default Material Design 3 baseline seed color (`#6750A4`).
enum ColorRgba defaultMaterial3Seed = ColorRgba.rgb(103, 80, 164);

/// Build Material 3 `InteractionStyle` matching Flutter M3 state-layer opacities & timings.
InteractionStyle material3InteractionStyle(InkEffectKind ink = InkEffectKind.sparkle) @safe @nogc pure nothrow
{
    InteractionStyle s;
    s.inkEffect = ink;
    s.hoverLayerOpacity = 0.08f;
    s.focusLayerOpacity = 0.10f;
    s.pressedLayerOpacity = 0.10f;
    s.hoverFadeMs = 100f;
    s.pressFadeMs = 150f;
    s.rippleExpandMs = 225f;
    s.rippleFadeMs = 375f;
    s.sparkleNoiseOpacity = 0.16f;
    s.enableElevationShadows = true;
    s.pillButtons = true;
    s.springControls = true;
    s.elevationShadowScale = 1.0f;
    return s;
}

/// Convert a `Material3ColorScheme` + mode into DUI `ThemeTokens`.
ThemeTokens material3ThemeTokensFromScheme(const ref Material3ColorScheme cs, ThemeMode mode,
    InkEffectKind ink = InkEffectKind.sparkle) @safe @nogc pure nothrow
{
    ThemeTokens t;
    const bool isDark = mode == ThemeMode.dark;

    t.metrics.fontFamily = defaultDuiFontFamily;
    t.metrics.radiusControl = 12f;
    t.metrics.radiusGroup = 16f;
    t.metrics.radiusSheet = 24f;
    t.metrics.controlHeight = 40f;
    t.metrics.toolbarHeight = 56f;
    t.metrics.rowHeight = 44f;

    t.colors.windowBackground = cs.surface;
    t.colors.controlBackground = cs.surfaceContainerLowest;
    t.colors.groupedBackground = cs.surfaceContainerLow;
    t.colors.sidebarBackground = cs.surfaceContainerLow;
    t.colors.toolbarBackground = cs.surfaceContainer;
    t.colors.label = cs.onSurface;
    t.colors.settingLabel = cs.onSurface;
    t.colors.secondaryLabel = cs.onSurfaceVariant;
    t.colors.tertiaryLabel = lerpColor(cs.onSurfaceVariant, cs.surface, 0.25f);
    t.colors.quaternaryLabel = cs.outline;
    t.colors.separator = cs.outlineVariant;
    t.colors.accent = cs.primary;
    t.colors.accentPressed = lerpColor(cs.primary, cs.onPrimary, 0.14f);
    t.colors.onAccent = cs.onPrimary;
    t.colors.controlBorder = cs.outlineVariant;
    t.colors.focusRing = cs.primary;
    t.colors.destructive = cs.error;
    t.colors.onDestructive = cs.onError;
    t.colors.textFieldBackground = cs.surfaceContainerHighest;
    t.colors.searchFieldBackground = cs.surfaceContainerHigh;
    t.colors.selectedContentBackground = cs.secondaryContainer;
    t.colors.selectedText = cs.onSecondaryContainer;
    t.colors.checkboxStroke = cs.outline;
    t.colors.checkboxFill = cs.primary;
    t.colors.switchTrackOff = cs.surfaceContainerHighest;
    t.colors.switchTrackOn = cs.primary;
    t.colors.switchThumb = isDark ? cs.onPrimary : cs.surfaceContainerLowest;

    t.colors.cardBackground = cs.surfaceContainerLow;
    t.colors.cardBorder = cs.outlineVariant;
    t.colors.popoverBackground = cs.surfaceContainerHigh;
    t.colors.mutedBackground = cs.surfaceContainer;
    t.colors.hoverBackground = lerpColor(cs.surfaceContainer, cs.onSurface, 0.08f);
    t.colors.pressedBackground = lerpColor(cs.surfaceContainer, cs.onSurface, 0.12f);
    t.colors.disabledBackground = cs.surfaceContainerHigh;
    t.colors.disabledLabel = lerpColor(cs.onSurface, cs.surface, 0.60f);
    t.colors.success = isDark ? ColorRgba.rgb(122, 224, 158) : ColorRgba.rgb(20, 108, 46);
    t.colors.warning = isDark ? ColorRgba.rgb(255, 200, 112) : ColorRgba.rgb(148, 88, 0);
    t.colors.backdrop = cs.scrim;
    t.colors.link = cs.primary;
    t.colors.highlightTint = ColorRgba(cs.primary.r, cs.primary.g, cs.primary.b, 38);
    t.colors.meterTrackBackground = cs.surfaceContainerHighest;
    t.colors.meterTrackBorder = cs.outlineVariant;
    t.colors.alertInfoBg = cs.primaryContainer;
    t.colors.alertSuccessBg = isDark ? ColorRgba.rgb(22, 54, 34) : ColorRgba.rgb(224, 246, 229);
    t.colors.alertWarningBg = isDark ? ColorRgba.rgb(64, 44, 18) : ColorRgba.rgb(255, 240, 214);
    t.colors.alertDestructiveBg = cs.errorContainer;
    t.colors.recordAccent = cs.error;
    t.colors.waveformBar = cs.outline;
    t.colors.waveformPlayed = cs.primary;
    t.colors.waveformGrid = cs.outlineVariant;

    t.interaction = material3InteractionStyle(ink);
    return t;
}

/// Build complete Material 3 `ThemeTokens` from a seed color and light/dark mode.
ThemeTokens material3ThemeTokens(ColorRgba seed, ThemeMode mode,
    InkEffectKind ink = InkEffectKind.sparkle) @safe @nogc pure nothrow
{
    const cs = material3ColorSchemeFromSeed(seed, mode);
    return material3ThemeTokensFromScheme(cs, mode, ink);
}

private DuiThemePair buildM3SparklePair(ColorRgba seed) @safe nothrow
{
    return DuiThemePair(
        material3ThemeTokens(seed, ThemeMode.light, InkEffectKind.sparkle),
        material3ThemeTokens(seed, ThemeMode.dark, InkEffectKind.sparkle));
}

private DuiThemePair buildM3RipplePair(ColorRgba seed) @safe nothrow
{
    return DuiThemePair(
        material3ThemeTokens(seed, ThemeMode.light, InkEffectKind.ripple),
        material3ThemeTokens(seed, ThemeMode.dark, InkEffectKind.ripple));
}

/// Official `DuiThemePack` descriptor for Material 3 with procedural `InkSparkle` feedback.
DuiThemePack material3ThemePack() @safe nothrow
{
    return DuiThemePack(
        "material-3",
        "Material 3 (Sparkle)",
        "Material Design 3 tonal surfaces, OKLCH ColorScheme.fromSeed, pill buttons, blurred shadows, and InkSparkle.",
        "dui-material",
        defaultMaterial3Seed,
        true,
        &buildM3SparklePair);
}

/// Official `DuiThemePack` descriptor for Material 3 with classic radial `InkRipple` feedback.
DuiThemePack material3RippleThemePack() @safe nothrow
{
    return DuiThemePack(
        "material-3-ripple",
        "Material 3 (Ripple)",
        "Material Design 3 tonal surfaces and interaction timings with classic radial InkRipple waves.",
        "dui-material",
        defaultMaterial3Seed,
        true,
        &buildM3RipplePair);
}

/// Register both `"material-3"` and `"material-3-ripple"` into DUI's global theme-pack catalog.
void registerMaterial3Themes() @safe nothrow
{
    registerDuiThemePack(material3ThemePack());
    registerDuiThemePack(material3RippleThemePack());
}

unittest
{
    import dew : mouseDown, mouseUp, PointerButton, SoftwareBackend, UiBuilder;
    import dui.app : DuiApp;
    import dui.controls.button : StyledButton;
    import dui.theme : ButtonVariant, findDuiThemePack, ThemeController;

    registerMaterial3Themes();
    DuiThemePack found;
    assert(findDuiThemePack("material-3", found));
    assert(findDuiThemePack("material-3-ripple", found));

    ThemeController ctrl;
    assert(ctrl.useThemePack("material-3", ColorRgba.rgb(75, 139, 255), true));
    assert(ctrl.current.interaction.inkEffect == InkEffectKind.sparkle);
    assert(ctrl.current.interaction.pillButtons);
    assert(ctrl.current.interaction.enableElevationShadows);
    assert(ctrl.current.interaction.springControls);

    // End-to-end sparkle tap through DuiApp -> clipped SoftwareBackend render -> settle.
    DuiApp app;
    app.theme.useThemePack("material-3", defaultMaterial3Seed, true);
    app.init((ref UiBuilder ui) {
        return StyledButton("Material", ButtonVariant.accent, null).width(140).height(40);
    }, new SoftwareBackend(200, 80));
    app.anims.reducedMotion = false;
    app.ink.reducedMotion = false;
    app.dew.resize(200, 80);
    app.frame();
    app.pointer(mouseDown(50, 20, PointerButton.Left));
    assert(app.ink.activeRippleCount() == 1);
    app.ink.tick(60f);
    app.frame();
    assert(app.hasActiveAnimations());
    app.pointer(mouseUp(50, 20, PointerButton.Left));
    foreach (_; 0 .. 25)
        app.ink.tick(25f);
    assert(app.ink.activeRippleCount() == 0);

    // Reduced-motion mode suppresses ripples deterministically.
    app.anims.reducedMotion = true;
    app.pointer(mouseDown(50, 20, PointerButton.Left));
    assert(app.ink.activeRippleCount() == 0);
    app.pointer(mouseUp(50, 20, PointerButton.Left));
}
