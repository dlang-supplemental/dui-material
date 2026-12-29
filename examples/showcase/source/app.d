/// Headless PNG preview generator for `dui-material` (light violet + dark cobalt + mid-sparkle ripple).
module app;

import dew;
import dew.screenshot : encodeRgbaToPng;
import dui;
import dui_material;
import std.file : mkdirRecurse, write;
import std.path : buildPath;
import std.process : environment;
import std.stdio : writeln;

private void renderShowcase(string outPath, ColorRgba seed, ThemeMode mode, bool triggerRipple)
{
    registerMaterial3Themes();

    State!bool swA = State!bool(true);
    State!bool swB = State!bool(false);
    State!size_t seg = State!size_t(1);

    auto backend = new SoftwareBackend(720, 480);
    DuiApp app;
    app.theme.useThemePack("material-3", seed, true);
    app.theme.setMode(mode, 0f);
    app.topTintGlow.enabled = true;
    app.topTintGlow.blendHeightPx = 140f;
    app.topTintGlow.darkAlpha = 0.20f;
    app.topTintGlow.lightAlpha = 0.14f;

    app.init((ref UiBuilder ui) {
        auto bar = M3AppBar("Material 3 Showcase", [
            M3TextButton("Docs"),
            M3FilledButton("Save"),
        ]);

        auto rail = M3NavigationRail([
            M3IconButton("H"),
            M3IconButton("S"),
            M3IconButton("C"),
        ]);

        auto buttonRow = HStack(
            M3FilledButton("Filled"),
            M3FilledTonalButton("Tonal"),
            M3OutlinedButton("Outlined"),
            M3TextButton("Text"),
            M3ElevatedButton("Elevated"),
        ).spacing(10).alignItems(AlignItems.Center);

        auto controlsRow = HStack(
            M3Switch(swA, "Enabled"),
            M3Switch(swB, "Muted"),
            M3SegmentedButton(["Day", "Week", "Month"], seg),
        ).spacing(18).alignItems(AlignItems.Center);

        auto chipsRow = HStack(
            M3Chip("Design", true),
            M3Chip("Tokens", false),
            M3Chip("OKLCH", true),
            M3Chip("Motion", false),
        ).spacing(8).alignItems(AlignItems.Center);

        auto card1 = M3Card([
            Label("Buttons & State Layers", LabelStyle.title3),
            Label("Pill geometry, blurred elevation shadows, and InkSparkle feedback.", LabelStyle.secondary),
            buttonRow,
        ], M3CardVariant.elevated).width(Length.percent(100));

        auto card2 = M3Card([
            Label("Spring Controls & Chips", LabelStyle.title3),
            controlsRow,
            chipsRow,
        ], M3CardVariant.outlined).width(Length.percent(100));

        auto fabRow = HStack(
            Spacer(),
            M3ExtendedFab("+ Create"),
            M3Fab("+"),
        ).spacing(12).width(Length.percent(100)).alignItems(AlignItems.Center);

        auto content = VStack(card1, card2, fabRow)
            .spacing(16)
            .padding(20)
            .flexGrow(1)
            .alignItems(AlignItems.Stretch);

        auto body = HStack(rail, content)
            .flexGrow(1)
            .width(Length.percent(100))
            .alignItems(AlignItems.Stretch);

        return VStack(bar, body)
            .width(Length.percent(100))
            .height(Length.percent(100))
            .alignItems(AlignItems.Stretch);
    }, backend);

    app.dew.resize(720, 480);
    app.frame();

    if (triggerRipple)
    {
        // Trigger a mid-ripple InkSparkle on the "Filled" button inside card1.
        float clickX = 165f;
        float clickY = 178f;
        foreach (ref n; app.dew.ui.store.nodes)
        {
            if (n.kind == NodeKind.Button && n.text == "Filled")
            {
                clickX = n.x + n.w * 0.35f;
                clickY = n.y + n.h * 0.5f;
                break;
            }
        }
        app.pointer(mouseDown(clickX, clickY, PointerButton.Left));
        app.ink.tick(65f);
        app.frame();
    }

    ubyte[] rgba;
    uint w, h;
    assert(backend.captureRgba(rgba, w, h));
    auto png = encodeRgbaToPng(rgba, w, h);
    write(outPath, png);
    writeln("Rendered ", outPath, " (", png.length, " bytes)");
}

void main()
{
    const localApp = environment.get("LOCALAPPDATA", ".");
    const outDir = buildPath(localApp, "AgentWorkspace", "temp", "scratch", "2026-12-28", "dui-material-preview");
    mkdirRecurse(outDir);

    renderShowcase(buildPath(outDir, "light-violet.png"), ColorRgba.rgb(103, 80, 164), ThemeMode.light, false);
    renderShowcase(buildPath(outDir, "dark-cobalt.png"), ColorRgba.rgb(75, 139, 255), ThemeMode.dark, false);
    renderShowcase(buildPath(outDir, "dark-cobalt-sparkle.png"), ColorRgba.rgb(75, 139, 255), ThemeMode.dark, true);
}
