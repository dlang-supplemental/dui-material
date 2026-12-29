/// Interactive Material Design 3 theme pack & component showcase (`dui-material-demo`).
module app;

import dew;
import dew.inspect : auditLayout;
import dui;
import dui.color : colorToHex, tryParseHexColor;
import dui_material;
import std.algorithm : max, min;
import std.conv : to;
import std.file : exists, mkdirRecurse, write;
import std.path : buildPath;
import std.stdio : stderr, writeln;
import std.string : startsWith, strip, toLower;
import tgc.gcobj;

version (Windows)
{
    version (DuiMaterialDemoWindowed)
    {
        import dui_material_demo.win32_host : attachParentConsoleForCli,
            installStartMenuShortcut, removeStartMenuShortcut, renderOffscreenPng, Win32MaterialHost;
        enum bool useWin32Host = true;
    }
    else
        enum bool useWin32Host = false;
}
else
    enum bool useWin32Host = false;

enum string demoVersion = import("VERSION").strip;

enum DemoSection : ubyte
{
    buttons,
    controls,
    colorsCards,
    themePacks,
}

private struct SeedPreset
{
    string name;
    ColorRgba color;
}

private static immutable SeedPreset[6] seedPresets = [
    SeedPreset("Violet",  ColorRgba.rgb(103, 80, 164)),
    SeedPreset("Cobalt",  ColorRgba.rgb(75, 139, 255)),
    SeedPreset("Emerald", ColorRgba.rgb(15, 157, 88)),
    SeedPreset("Rose",    ColorRgba.rgb(233, 30, 99)),
    SeedPreset("Amber",   ColorRgba.rgb(245, 158, 11)),
    SeedPreset("Teal",    ColorRgba.rgb(0, 137, 123)),
];

final class MaterialDemoState
{
    State!size_t section;
    State!int clickCount;
    State!bool swEnabled;
    State!bool swMuted;
    State!bool swSparkle;
    State!bool swGlow;
    State!bool cbAgreed;
    State!size_t segIndex;
    State!size_t radioIndex;
    State!float sliderVal;
    State!bool chipDesign;
    State!bool chipTokens;
    State!bool chipOklch;
    State!bool chipMotion;
    State!string textInputVal;
    State!string activePackId;
    State!bool isDark;
    ColorRgba seed = defaultMaterial3Seed;
    string seedLabel = "Violet";

    this() @safe
    {
        section = State!size_t(0);
        clickCount = State!int(0);
        swEnabled = State!bool(true);
        swMuted = State!bool(false);
        swSparkle = State!bool(true);
        swGlow = State!bool(true);
        cbAgreed = State!bool(true);
        segIndex = State!size_t(1);
        radioIndex = State!size_t(0);
        sliderVal = State!float(65f);
        chipDesign = State!bool(true);
        chipTokens = State!bool(false);
        chipOklch = State!bool(true);
        chipMotion = State!bool(false);
        textInputVal = State!string("Material 3 on DUI");
        activePackId = State!string("material-3");
        isDark = State!bool(false);
    }

    void bindAll(ref DuiApp app) @safe
    {
        app.bind(section);
        app.bind(clickCount);
        app.bind(swEnabled);
        app.bind(swMuted);
        app.bind(swSparkle);
        app.bind(swGlow);
        app.bind(cbAgreed);
        app.bind(segIndex);
        app.bind(radioIndex);
        app.bind(sliderVal);
        app.bind(chipDesign);
        app.bind(chipTokens);
        app.bind(chipOklch);
        app.bind(chipMotion);
        app.bind(textInputVal);
        app.bind(activePackId);
        app.bind(isDark);
    }

    DemoSection currentSection() const @safe @nogc pure nothrow
    {
        return section.value <= 3 ? cast(DemoSection) section.value : DemoSection.buttons;
    }

    void applyTheme(ref DuiApp app, bool snap = false) @trusted
    {
        const targetMode = isDark.value ? ThemeMode.dark : ThemeMode.light;
        app.topTintGlow.enabled = swGlow.value;
        app.theme.useThemePack(activePackId.value, seed, snap);
        app.theme.setMode(targetMode, snap ? 0f : 200f);
        app.requestRebuild();
    }
}

private Widget swatchDot(string name, ColorRgba col, bool active, ClickHandler onClick) @safe
{
    auto dot = Container()
        .width(22)
        .height(22)
        .background(col)
        .cursor(CursorShape.Pointer)
        .focusable(true)
        .onClick(onClick);
    dot = hintTooltip(dot, name ~ " (" ~ colorToHex(col) ~ ")");
    dot = hintCustomPaint(dot, (ref DisplayList list, const ref ThemeTokens tokens,
        float x, float y, float w, float h) @safe
    {
        const r = min(w, h) * 0.5f;
        if (active)
        {
            list.strokeCircle(x + w * 0.5f, y + h * 0.5f, r, 2.0f, tokens.colors.label);
            list.fillCircle(x + w * 0.5f, y + h * 0.5f, max(4f, r - 3.0f), col);
        }
        else
        {
            list.fillCircle(x + w * 0.5f, y + h * 0.5f, r - 1.0f, col);
        }
    });
    return dot;
}

private Widget colorTile(string roleName, ColorRgba bg, ColorRgba fg) @safe
{
    auto hex = colorToHex(bg);
    auto tile = VStack(
        Label(roleName, LabelStyle.headline).color(fg),
        Label(hex, LabelStyle.caption).color(fg),
    )
        .spacing(2)
        .paddingXY(12, 10)
        .flexGrow(1)
        .minWidth(120)
        .height(58)
        .justifyContent(JustifyContent.Center);
    tile = hintCustomPaint(tile, (ref DisplayList list, const ref ThemeTokens tokens,
        float x, float y, float w, float h) @safe
    {
        list.fillRoundedRect(x, y, w, h, 12f, bg);
        list.strokeRoundedRect(x, y, w, h, 12f, tokens.colors.controlBorder, 1f);
    });
    return tile;
}

private Widget railItem(string glyph, string label, bool selected, ClickHandler onClick) @safe
{
    auto btn = VStack(
        M3IconButton(glyph, onClick),
        Label(label, LabelStyle.caption).margin(0),
    )
        .spacing(2)
        .width(64)
        .alignItems(AlignItems.Center)
        .cursor(CursorShape.Pointer)
        .onClick(onClick);
    if (selected)
        return hintSuppressSelectionPill(hintSurface(btn.paddingXY(2, 4), SurfaceRole.listRowSelected, false, 12f));
    return btn.paddingXY(2, 4);
}

private Widget buildButtonsPage(ref DuiApp app, MaterialDemoState st) @safe
{
    void bump() @safe { st.clickCount = st.clickCount.value + 1; }

    auto primaryRow = HStack(
        M3FilledButton("Filled", &bump),
        M3FilledTonalButton("Tonal", &bump),
        M3OutlinedButton("Outlined", &bump),
        M3TextButton("Text", &bump),
        M3ElevatedButton("Elevated", &bump),
    ).spacing(10).flexWrap(FlexWrap.Wrap).alignItems(AlignItems.Center);

    auto fabRow = HStack(
        M3ExtendedFab("+ Create item", &bump),
        M3Fab("+", &bump),
        M3IconButton("★", &bump),
        M3IconButton("♥", &bump),
        M3FilledButton("Disabled", null, true),
    ).spacing(12).flexWrap(FlexWrap.Wrap).alignItems(AlignItems.Center);

    auto card1 = M3Card([
        Label("Material 3 Buttons & Ink Feedback", LabelStyle.title3),
        Label("Click any button to trigger clipped InkSparkle or InkRipple waves with blurred elevation shadows.",
            LabelStyle.secondary).wrap(true).width(Length.percent(100)),
        primaryRow,
    ], M3CardVariant.elevated).width(Length.percent(100));

    auto card2 = M3Card([
        Label("Floating Action Buttons & Icon Buttons", LabelStyle.title3),
        Label("Pill/squircle geometry adapts dynamically to the active DuiThemePack.",
            LabelStyle.secondary).wrap(true).width(Length.percent(100)),
        fabRow,
    ], M3CardVariant.outlined).width(Length.percent(100));

    auto statusCard = M3Card([
        HStack(
            Label("Interactive Click Counter", LabelStyle.headline),
            Spacer(),
            Badge(to!string(st.clickCount.value) ~ " clicks", BadgeVariant.accent),
        ).width(Length.percent(100)).alignItems(AlignItems.Center),
        Label("Active theme pack: " ~ st.activePackId.value ~ " · Seed: " ~ st.seedLabel ~ " " ~ colorToHex(st.seed),
            LabelStyle.caption).wrap(true).width(Length.percent(100)),
    ], M3CardVariant.filled).width(Length.percent(100));

    return VStack(card1, card2, statusCard)
        .spacing(16)
        .width(Length.percent(100))
        .alignItems(AlignItems.Stretch);
}

private Widget buildControlsPage(ref DuiApp app, MaterialDemoState st) @trusted
{
    auto switchRow = HStack(
        M3Switch(st.swEnabled, "Notifications"),
        M3Switch(st.swMuted, "Mute chimes"),
    ).spacing(24).flexWrap(FlexWrap.Wrap).alignItems(AlignItems.Center);

    auto chipRow = HStack(
        M3Chip("Design", st.chipDesign.value, () @safe { st.chipDesign = !st.chipDesign.value; }),
        M3Chip("Tokens", st.chipTokens.value, () @safe { st.chipTokens = !st.chipTokens.value; }),
        M3Chip("OKLCH", st.chipOklch.value, () @safe { st.chipOklch = !st.chipOklch.value; }),
        M3Chip("Motion", st.chipMotion.value, () @safe { st.chipMotion = !st.chipMotion.value; }),
    ).spacing(8).flexWrap(FlexWrap.Wrap).alignItems(AlignItems.Center);

    auto segRow = HStack(
        M3SegmentedButton(["Day", "Week", "Month", "Year"], st.segIndex),
    ).alignItems(AlignItems.Center);

    auto card1 = M3Card([
        Label("Spring Switches & Segmented Controls", LabelStyle.title3),
        Label("SwitchControl morphs thumb diameter on toggle; SegmentedControl glides on a closed-form RectSpring.",
            LabelStyle.secondary).wrap(true).width(Length.percent(100)),
        switchRow,
        segRow,
    ], M3CardVariant.elevated).width(Length.percent(100));

    auto card2 = M3Card([
        Label("Filter Chips & Inputs", LabelStyle.title3),
        chipRow,
        HStack(
            Label("Intensity (" ~ to!string(cast(int) st.sliderVal.value) ~ "%)", LabelStyle.body).width(120),
            Slider(st.sliderVal, 0, 100, 5).width(Length.auto_()).minWidth(0).flexGrow(1),
        ).spacing(12).width(Length.percent(100)).alignItems(AlignItems.Center),
        boundTextField(st.textInputVal, "Type here...")
            .width(Length.percent(100))
            .height(38),
    ], M3CardVariant.outlined).width(Length.percent(100));

    auto radioCard = M3Card([
        Label("Selection Controls", LabelStyle.title3),
        boundCheckBox(st.cbAgreed, "Enable reduced-motion fallback automatically"),
        RadioGroup(["Sparkle ripple (M3 default)", "Classic radial ripple", "Subtle state layers"], st.radioIndex),
    ], M3CardVariant.filled).width(Length.percent(100));

    return VStack(card1, card2, radioCard)
        .spacing(16)
        .width(Length.percent(100))
        .alignItems(AlignItems.Stretch);
}

private Widget buildColorsPage(ref DuiApp app, MaterialDemoState st) @safe
{
    const mode = st.isDark.value ? ThemeMode.dark : ThemeMode.light;
    const cs = material3ColorSchemeFromSeed(st.seed, mode);

    auto accentRow = HStack(
        colorTile("Primary", cs.primary, cs.onPrimary),
        colorTile("Primary Container", cs.primaryContainer, cs.onPrimaryContainer),
        colorTile("Secondary", cs.secondary, cs.onSecondary),
        colorTile("Tertiary", cs.tertiary, cs.onTertiary),
        colorTile("Error", cs.error, cs.onError),
    ).spacing(10).flexWrap(FlexWrap.Wrap).width(Length.percent(100));

    auto surfaceRow = HStack(
        colorTile("Lowest", cs.surfaceContainerLowest, cs.onSurface),
        colorTile("Low", cs.surfaceContainerLow, cs.onSurface),
        colorTile("Container", cs.surfaceContainer, cs.onSurface),
        colorTile("High", cs.surfaceContainerHigh, cs.onSurface),
        colorTile("Highest", cs.surfaceContainerHighest, cs.onSurface),
    ).spacing(10).flexWrap(FlexWrap.Wrap).width(Length.percent(100));

    auto card1 = M3Card([
        Label("OKLCH Seed Color Scheme (" ~ st.seedLabel ~ " · " ~ colorToHex(st.seed) ~ ")", LabelStyle.title3),
        Label("Every role is derived perceptually in OKLCH with WCAG AA/AAA contrast guarantees.",
            LabelStyle.secondary).wrap(true).width(Length.percent(100)),
        accentRow,
    ], M3CardVariant.outlined).width(Length.percent(100));

    auto card2 = M3Card([
        Label("5-Step Surface Container Ladder", LabelStyle.title3),
        surfaceRow,
    ], M3CardVariant.outlined).width(Length.percent(100));

    auto variantsRow = HStack(
        M3Card([
            Label("Elevated Card", LabelStyle.headline),
            Label("Blurred drop shadow", LabelStyle.caption),
        ], M3CardVariant.elevated).flexGrow(1).minWidth(160),
        M3Card([
            Label("Filled Card", LabelStyle.headline),
            Label("Tonal container fill", LabelStyle.caption),
        ], M3CardVariant.filled).flexGrow(1).minWidth(160),
        M3Card([
            Label("Outlined Card", LabelStyle.headline),
            Label("Subtle 1px outline", LabelStyle.caption),
        ], M3CardVariant.outlined).flexGrow(1).minWidth(160),
    ).spacing(12).flexWrap(FlexWrap.Wrap).width(Length.percent(100));

    return VStack(card1, card2, variantsRow)
        .spacing(16)
        .width(Length.percent(100))
        .alignItems(AlignItems.Stretch);
}

private Widget buildThemePacksPage(ref DuiApp app, MaterialDemoState st) @trusted
{
    Widget[] packCards;
    foreach (p; registeredDuiThemePacks())
    {
        const packId = p.id;
        const bool isActive = st.activePackId.value == packId;
        packCards ~= M3Card([
            HStack(
                VStack(
                    HStack(
                        Label(p.displayName, LabelStyle.headline),
                        Badge(p.sourcePackage, BadgeVariant.outline),
                        isActive ? Badge("Active", BadgeVariant.accent) : Spacer(0),
                    ).spacing(8).alignItems(AlignItems.Center),
                    Label(p.description, LabelStyle.secondary).wrap(true).width(Length.percent(100)),
                ).spacing(3).flexGrow(1).minWidth(0),
                isActive
                    ? M3FilledTonalButton("Using")
                    : M3FilledButton("Apply", () @trusted {
                        st.activePackId = packId;
                        st.swSparkle = (packId != "material-3-ripple");
                        st.applyTheme(app, false);
                    }),
            ).spacing(12).width(Length.percent(100)).alignItems(AlignItems.Center),
        ], isActive ? M3CardVariant.elevated : M3CardVariant.outlined).width(Length.percent(100));
    }

    auto header = VStack(
        Label("Registered DuiThemePack Catalog", LabelStyle.title3),
        Label("Switch live between stock DUI palettes and external dui-material packs without restarting.",
            LabelStyle.secondary).wrap(true).width(Length.percent(100)),
    ).spacing(4).width(Length.percent(100));

    Widget[] items;
    items ~= header;
    items ~= packCards;
    return VStack(items).spacing(12).width(Length.percent(100)).alignItems(AlignItems.Stretch);
}

private Widget buildDemoRoot(ref DuiApp app, MaterialDemoState st) @trusted
{
    Widget[] swatches;
    foreach (sp; seedPresets)
    {
        const preset = sp;
        const bool active = (st.seed.r == preset.color.r && st.seed.g == preset.color.g && st.seed.b == preset.color.b);
        swatches ~= swatchDot(preset.name, preset.color, active, () @trusted {
            st.seed = preset.color;
            st.seedLabel = preset.name;
            st.applyTheme(app, false);
        });
    }

    auto bar = M3AppBar("DUI Material Demo", [
        HStack(swatches).spacing(6).alignItems(AlignItems.Center),
        M3TextButton(st.swSparkle.value ? "Sparkle" : "Ripple", () @trusted {
            const next = !st.swSparkle.value;
            st.swSparkle = next;
            st.activePackId = next ? "material-3" : "material-3-ripple";
            st.applyTheme(app, false);
        }),
        M3TextButton(st.swGlow.value ? "Glow: On" : "Glow: Off", () @trusted {
            st.swGlow = !st.swGlow.value;
            app.topTintGlow.enabled = st.swGlow.value;
            app.requestRebuild();
        }),
        M3FilledTonalButton(st.isDark.value ? "Light" : "Dark", () @trusted {
            st.isDark = !st.isDark.value;
            st.applyTheme(app, false);
        }),
    ]);

    const cur = st.currentSection();
    auto rail = M3NavigationRail([
        railItem("B", "Buttons", cur == DemoSection.buttons, () @safe { st.section = 0; }),
        railItem("C", "Controls", cur == DemoSection.controls, () @safe { st.section = 1; }),
        railItem("P", "Colors", cur == DemoSection.colorsCards, () @safe { st.section = 2; }),
        railItem("T", "Themes", cur == DemoSection.themePacks, () @safe { st.section = 3; }),
    ]);

    Widget page;
    final switch (cur)
    {
    case DemoSection.buttons:
        page = buildButtonsPage(app, st);
        break;
    case DemoSection.controls:
        page = buildControlsPage(app, st);
        break;
    case DemoSection.colorsCards:
        page = buildColorsPage(app, st);
        break;
    case DemoSection.themePacks:
        page = buildThemePacksPage(app, st);
        break;
    }

    auto scroller = ScrollView(
        VStack(page).padding(20).width(Length.percent(100)).alignItems(AlignItems.Stretch)
    ).flexGrow(1).minWidth(0).height(Length.percent(100));

    auto body = HStack(rail, scroller)
        .flexGrow(1)
        .width(Length.percent(100))
        .alignItems(AlignItems.Stretch);

    return VStack(bar, body)
        .width(Length.percent(100))
        .height(Length.percent(100))
        .alignItems(AlignItems.Stretch);
}

private void printHelp() @trusted
{
    writeln("DUI Material Demo ", demoVersion, " — Interactive Material Design 3 showcase for DUI");
    writeln();
    writeln("Usage: dui-material-demo [options]");
    writeln();
    writeln("Options:");
    writeln("  --theme=light|dark   Override initial theme mode");
    writeln("  --seed=#RRGGBB       Override initial seed color");
    writeln("  --self-test          Run headless UI + layout audit across all sections");
    writeln("  --dump-shots=<dir>   Render Light/Dark PNG screenshots and exit");
    writeln("  --install-shortcut   Create Start Menu shortcut (DUI Material Demo.lnk)");
    writeln("  --remove-shortcut    Remove Start Menu shortcut (DUI Material Demo.lnk)");
    writeln("  --version            Print version and exit");
    writeln("  --help               Show this help text and exit");
}

private int runSelfTest() @trusted
{
    registerMaterial3Themes();
    writeln("DUI Material Demo ", demoVersion, " self-test (headless, 1080x740)");
    auto st = new MaterialDemoState();
    DuiApp app;
    st.bindAll(app);
    app.theme.useThemePack("material-3", st.seed, true);
    app.topTintGlow.enabled = true;
    app.topTintGlow.blendHeightPx = 150f;
    app.init((ref UiBuilder ui) @safe => buildDemoRoot(app, st), new SoftwareBackend(1080, 740));
    app.dew.resize(1080, 740);

    static immutable string[4] names = ["Buttons", "Controls", "Colors & Cards", "Theme Packs"];
    size_t layoutIssues = 0;

    foreach (dark; [false, true])
    {
        st.isDark = dark;
        st.applyTheme(app, true);
        foreach (i; 0 .. 4)
        {
            st.section = i;
            app.requestRebuild();
            app.frame();
            auto issues = auditLayout(app.dew.ui.store, app.dew.root, app.dew.list);
            const label = names[i] ~ (dark ? " (dark)" : " (light)");
            if (issues.length)
            {
                writeln("WARN  ", label, " (", app.dew.ui.store.length, " nodes, ", issues.length, " issue(s))");
                foreach (ref iss; issues)
                    writeln("      - ", iss.kind, " [", iss.nodeKind, "] \"", iss.text, "\" overflow=", iss.overflowPx, "px ", iss.detail);
                layoutIssues += issues.length;
            }
            else
            {
                writeln("ok    ", label, " (", app.dew.ui.store.length, " nodes)");
            }
        }
    }

    writeln("SELF-TEST DONE: 0 failure(s), ", layoutIssues, " layout issue(s)");
    return layoutIssues == 0 ? 0 : 1;
}

private int runDumpShots(string outDir) @trusted
{
    registerMaterial3Themes();
    if (!exists(outDir))
        mkdirRecurse(outDir);

    auto st = new MaterialDemoState();
    DuiApp app;
    st.bindAll(app);
    app.theme.useThemePack("material-3", st.seed, true);
    app.topTintGlow.enabled = true;
    app.topTintGlow.blendHeightPx = 150f;
    app.init((ref UiBuilder ui) @safe => buildDemoRoot(app, st), new SoftwareBackend(1080, 740));

    bool ok = true;
    void shoot(string name, bool dark, size_t sec, ColorRgba seed, string seedName) @trusted
    {
        st.seed = seed;
        st.seedLabel = seedName;
        st.isDark = dark;
        st.section = sec;
        st.applyTheme(app, true);
        const path = buildPath(outDir, name ~ (dark ? "-dark.png" : "-light.png"));
        static if (useWin32Host)
        {
            if (renderOffscreenPng(app, 1080, 740, path))
                writeln("wrote ", path);
            else
            {
                stderr.writeln("failed ", path);
                ok = false;
            }
        }
        else
        {
            import dew.screenshot : encodeRgbaToPng;
            app.dew.resize(1080, 740);
            app.requestRebuild();
            app.frame();
            auto sw = cast(SoftwareBackend) app.dew.backend;
            ubyte[] rgba;
            uint w, h;
            if (sw !is null && sw.captureRgba(rgba, w, h))
            {
                write(path, encodeRgbaToPng(rgba, w, h));
                writeln("wrote ", path);
            }
        }
    }

    shoot("violet",  false, 0, ColorRgba.rgb(103, 80, 164), "Violet");
    shoot("violet",  true,  0, ColorRgba.rgb(103, 80, 164), "Violet");
    shoot("cobalt",  false, 0, ColorRgba.rgb(75, 139, 255), "Cobalt");
    shoot("cobalt",  true,  0, ColorRgba.rgb(75, 139, 255), "Cobalt");
    shoot("emerald", false, 2, ColorRgba.rgb(15, 157, 88),  "Emerald");
    shoot("emerald", true,  2, ColorRgba.rgb(15, 157, 88),  "Emerald");
    shoot("rose",    false, 1, ColorRgba.rgb(233, 30, 99),  "Rose");
    shoot("rose",    true,  1, ColorRgba.rgb(233, 30, 99),  "Rose");
    return ok ? 0 : 1;
}

int main(string[] args)
{
    static if (useWin32Host)
    {
        if (args.length > 1)
            attachParentConsoleForCli();
    }

    string themeArg;
    string seedArg;
    bool selfTest;
    string dumpShotsDir;
    bool installShortcut;
    bool removeShortcut;

    foreach (arg; args[1 .. $])
    {
        if (arg == "--help" || arg == "-h") { printHelp(); return 0; }
        if (arg == "--version" || arg == "-v") { writeln("dui-material-demo ", demoVersion); return 0; }
        if (arg == "--self-test") selfTest = true;
        else if (arg == "--install-shortcut") installShortcut = true;
        else if (arg == "--remove-shortcut") removeShortcut = true;
        else if (arg.startsWith("--theme=")) themeArg = arg["--theme=".length .. $].toLower;
        else if (arg.startsWith("--seed=")) seedArg = arg["--seed=".length .. $];
        else if (arg.startsWith("--dump-shots=")) dumpShotsDir = arg["--dump-shots=".length .. $];
    }

    if (installShortcut)
    {
        static if (useWin32Host)
        {
            const ok = installStartMenuShortcut();
            writeln(ok ? "Installed Start Menu shortcut." : "Failed to install Start Menu shortcut.");
            return ok ? 0 : 1;
        }
        else
        {
            writeln("Start Menu shortcut is Windows-only.");
            return 0;
        }
    }
    if (removeShortcut)
    {
        static if (useWin32Host)
        {
            const ok = removeStartMenuShortcut();
            writeln(ok ? "Removed Start Menu shortcut." : "Failed to remove Start Menu shortcut.");
            return ok ? 0 : 1;
        }
        else
            return 0;
    }

    if (selfTest)
        return runSelfTest();
    if (dumpShotsDir.length)
        return runDumpShots(dumpShotsDir);

    registerMaterial3Themes();
    auto st = new MaterialDemoState();
    if (themeArg == "dark")
        st.isDark = true;
    else if (themeArg == "light")
        st.isDark = false;
    if (seedArg.length)
    {
        ColorRgba parsed;
        if (tryParseHexColor(seedArg, parsed))
        {
            st.seed = parsed;
            st.seedLabel = seedArg;
        }
    }

    DuiApp app;
    st.bindAll(app);
    app.theme.useThemePack("material-3", st.seed, true);
    app.theme.setMode(st.isDark.value ? ThemeMode.dark : ThemeMode.light, 0f);
    app.topTintGlow.enabled = true;
    app.topTintGlow.blendHeightPx = 150f;
    app.topTintGlow.darkAlpha = 0.20f;
    app.topTintGlow.lightAlpha = 0.14f;

    static if (useWin32Host)
    {
        app.init((ref UiBuilder ui) @safe => buildDemoRoot(app, st));
        auto host = new Win32MaterialHost(&app);
        if (!host.create("DUI Material Demo " ~ demoVersion, 1080, 740))
            return 1;
        return host.runMessageLoop();
    }
    else
    {
        writeln("DUI Material Demo ", demoVersion, " (headless build — pass --self-test or --dump-shots=<dir>)");
        return 0;
    }
}
