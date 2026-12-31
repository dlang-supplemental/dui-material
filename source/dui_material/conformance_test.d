/// Headless `ui-check --profile dui` conformance audit for `dui-material`.
/// Runs silently during `dub test`; writes JSON snapshots when `UI_CHECK_OUT_DIR` is set.
module dui_material.conformance_test;

version (unittest):

import dew;
import dui;
import dui_material;
import std.file : mkdirRecurse, write;
import std.format : format;
import std.json : parseJSON;
import std.path : buildPath;
import std.process : environment;

private struct SeedCase
{
    string name;
    ColorRgba seed;
}

private Widget buildM3Showcase(ref State!bool swA, ref State!bool swB, ref State!size_t seg, float vpW) @trusted
{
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
    ).spacing(10).flexWrap(FlexWrap.Wrap).alignItems(AlignItems.Center);

    auto controlsRow = HStack(
        M3Switch(swA, "Enabled"),
        M3Switch(swB, "Muted"),
        M3SegmentedButton(["Day", "Week", "Month"], seg),
    ).spacing(18).flexWrap(FlexWrap.Wrap).alignItems(AlignItems.Center);

    auto chipsRow = HStack(
        M3Chip("Design", true),
        M3Chip("Tokens", false),
        M3Chip("OKLCH", true),
        M3Chip("Motion", false),
    ).spacing(8).flexWrap(FlexWrap.Wrap).alignItems(AlignItems.Center);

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

    auto card3 = M3Card([
        Label("Filled Surface", LabelStyle.title3),
        Label("Low-emphasis container surface verifying contrast and padding.", LabelStyle.secondary),
    ], M3CardVariant.filled).width(Length.percent(100));

    auto fabRow = HStack(
        Spacer(),
        M3ExtendedFab("+ Create"),
        M3Fab("+"),
    ).spacing(12).width(Length.percent(100)).alignItems(AlignItems.Center);

    auto content = VStack(card1, card2, card3, fabRow)
        .spacing(16)
        .padding(20)
        .width(Length.percent(100))
        .alignItems(AlignItems.Stretch);

    auto body = HStack(rail, ScrollView(content).flexGrow(1).clipContent(true).alignItems(AlignItems.Stretch))
        .flexGrow(1)
        .width(Length.percent(100))
        .alignItems(AlignItems.Stretch);

    return VStack(bar, body)
        .width(Length.percent(100))
        .height(Length.percent(100))
        .alignItems(AlignItems.Stretch);
}

unittest
{
    static if (__traits(compiles, { import dui.conformance : exportThemeTokensSnapshotJson; }))
    {
        import dui.conformance : exportThemeTokensSnapshotJson, exportUiCheckSnapshotJson, UiCheckSnapshotOptions;

        registerMaterial3Themes();

    static immutable SeedCase[] seeds = [
        SeedCase("violet", ColorRgba.rgb(103, 80, 164)),
        SeedCase("cobalt", ColorRgba.rgb(75, 139, 255)),
        SeedCase("teal", ColorRgba.rgb(15, 118, 110)),
        SeedCase("amber", ColorRgba.rgb(180, 83, 9)),
        SeedCase("crimson", ColorRgba.rgb(220, 38, 38)),
    ];

    const outDir = environment.get("UI_CHECK_OUT_DIR", "");
    if (outDir.length)
        mkdirRecurse(outDir);

    // 1. Token snapshots across all 5 seeds x light/dark.
    foreach (sc; seeds)
    {
        foreach (modeEnum; [ThemeMode.light, ThemeMode.dark])
        {
            const mStr = modeEnum == ThemeMode.dark ? "dark" : "light";
            const tokens = material3ThemeTokens(sc.seed, modeEnum);
            const snap = exportThemeTokensSnapshotJson(tokens, "m3-" ~ sc.name, mStr, "m3-tokens-" ~ sc.name);
            auto j = parseJSON(snap);
            assert(j["tokens"].array.length >= 15);
            if (outDir.length)
                write(buildPath(outDir, format("tokens-m3-%s-%s.json", sc.name, mStr)), snap);
        }
    }

    // 2. Full M3 showcase snapshots at compact (720x480, 800x600) and desktop (1280x800) in light & dark.
    if (outDir.length)
    {
        State!bool swA = State!bool(true);
        State!bool swB = State!bool(false);
        State!size_t seg = State!size_t(1);

        foreach (vp; [[720, 480], [800, 600], [1280, 800]])
        {
            foreach (modeEnum; [ThemeMode.light, ThemeMode.dark])
            {
                const mStr = modeEnum == ThemeMode.dark ? "dark" : "light";
                const seed = modeEnum == ThemeMode.dark ? seeds[1].seed : seeds[0].seed;
                auto backend = new SoftwareBackend(vp[0], vp[1]);
                DuiApp app;
                app.theme.useThemePack("material-3", seed, true);
                app.theme.setMode(modeEnum, 0f);
                app.init((ref UiBuilder ui) {
                    return buildM3Showcase(swA, swB, seg, cast(float) vp[0]);
                }, backend);
                app.dew.resize(vp[0], vp[1]);
                app.frame();

                UiCheckSnapshotOptions opts;
                opts.page = format("m3-showcase-%dx%d", vp[0], vp[1]);
                opts.scheme = modeEnum == ThemeMode.dark ? "m3-cobalt" : "m3-violet";
                opts.mode = mStr;
                write(buildPath(outDir, format("showcase-%s-%dx%d.json", mStr, vp[0], vp[1])),
                    exportUiCheckSnapshotJson(app, opts));
            }
        }
    }
    }
}
