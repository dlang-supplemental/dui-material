/// Native Win32 ClearType DIB/GDI host for `dui-material-demo`.
/// Supports `Win32FramePacer` animation loop (live `InkSparkle` / spring controls),
/// DWM frame chrome sync, HiDPI scaling, offscreen ClearType PNG dumps, and silent Start Menu shortcuts.
module dui_material_demo.win32_host;

version (Windows):

import core.sys.windows.windows;
import dew;
import dui;
import dui.window.font_defaults : loadDuiDefaultFonts;
import dui.window.frame_chrome : syncNativeWindowFrame;
import dui.window.frame_pacer : Win32FramePacer, WM_APP_FRAME_TICK;
import dui.window.win32_host_backend : DuiWin32DibBackend, initDuiWin32Measure, setDuiWin32MeasureScale;
import dui.window.win32_startup : prepareDuiWin32Host;
import std.algorithm : max;
import std.conv : to;
import std.file : thisExePath;
import std.path : dirName;
import std.string : replace;
import std.utf : toUTF16z;

private enum UINT WM_DPICHANGED_ = 0x02E0;
private enum UINT RDW_INVALIDATE_ = 0x0001;
private enum UINT RDW_NOERASE_ = 0x0020;
private enum UINT RDW_UPDATENOW_ = 0x0100;

pragma(lib, "user32");
pragma(lib, "gdi32");
pragma(lib, "advapi32");
pragma(lib, "shell32");
pragma(lib, "ole32");
pragma(lib, "dwmapi");

private extern (Windows) nothrow @nogc
{
    BOOL AttachConsole(DWORD);
    UINT GetDpiForWindow(HWND);
    BOOL SetProcessDpiAwarenessContext(void*);
    BOOL RedrawWindow(HWND, const(RECT)*, HRGN, UINT);
}

/// Attach to parent console when invoked with CLI args from a terminal.
void attachParentConsoleForCli() @trusted nothrow
{
    enum DWORD ATTACH_PARENT_PROCESS_ = 0xFFFFFFFF;
    AttachConsole(ATTACH_PARENT_PROCESS_);
}

/// Create Start Menu shortcut (`$SMPROGRAMS\DUI Material Demo.lnk`) silently.
bool installStartMenuShortcut() @trusted nothrow
{
    try
    {
        import std.process : Config, execute;
        const exe = thisExePath();
        const workDir = dirName(exe);
        const script =
            "$ws = New-Object -ComObject WScript.Shell; "
            ~ "$lnk = $ws.CreateShortcut((Join-Path ([Environment]::GetFolderPath('Programs')) 'DUI Material Demo.lnk')); "
            ~ "$lnk.TargetPath = '" ~ exe.replace("'", "''") ~ "'; "
            ~ "$lnk.WorkingDirectory = '" ~ workDir.replace("'", "''") ~ "'; "
            ~ "$lnk.Description = 'Interactive Material Design 3 theme pack showcase for DUI'; "
            ~ "$lnk.Save()";
        auto res = execute(["powershell.exe", "-NoProfile", "-NonInteractive", "-WindowStyle", "Hidden", "-Command", script],
            null, Config.suppressConsole);
        return res.status == 0;
    }
    catch (Exception)
    {
        return false;
    }
}

/// Remove Start Menu shortcut (`$SMPROGRAMS\DUI Material Demo.lnk`) silently.
bool removeStartMenuShortcut() @trusted nothrow
{
    try
    {
        import std.process : Config, execute;
        const script = "$p = Join-Path ([Environment]::GetFolderPath('Programs')) 'DUI Material Demo.lnk'; if (Test-Path $p) { Remove-Item -Force $p }";
        auto res = execute(["powershell.exe", "-NoProfile", "-NonInteractive", "-WindowStyle", "Hidden", "-Command", script],
            null, Config.suppressConsole);
        return res.status == 0;
    }
    catch (Exception)
    {
        return false;
    }
}

private __gshared Win32MaterialHost[HWND] gHosts;

/// Native Win32 host with live frame pacer for `InkSparkle` ripples and spring controls.
final class Win32MaterialHost
{
    DuiApp* app;
    HWND hwnd;
    DuiWin32DibBackend gdi;
    Win32FramePacer pacer;
    float scale = 1.0f;
    bool buttonHeld;

    this(DuiApp* app) @trusted
    {
        this.app = app;
        initDuiWin32Measure();
        gdi = new DuiWin32DibBackend();
        pacer = new Win32FramePacer();
    }

    bool create(string title, int logicalW, int logicalH) @trusted
    {
        SetProcessDpiAwarenessContext(cast(void*) -4); // PER_MONITOR_AWARE_V2
        auto hInst = GetModuleHandleW(null);
        const clsName = "DlangSupplementalDuiMaterialDemoWindow"w;
        WNDCLASSW wc;
        wc.lpfnWndProc = &matWndProc;
        wc.hInstance = hInst;
        wc.lpszClassName = clsName.ptr;
        wc.hCursor = LoadCursorW(null, IDC_ARROW);
        wc.hIcon = LoadIconW(null, IDI_APPLICATION);
        RegisterClassW(&wc);

        hwnd = CreateWindowExW(0, clsName.ptr, title.toUTF16z,
            WS_OVERLAPPEDWINDOW, CW_USEDEFAULT, CW_USEDEFAULT, logicalW, logicalH,
            null, null, hInst, null);
        if (hwnd is null)
            return false;

        gHosts[hwnd] = this;

        const dpi = GetDpiForWindow(hwnd);
        scale = dpi > 0 ? cast(float) dpi / 96.0f : 1.0f;
        setDuiWin32MeasureScale(scale);

        RECT rc;
        GetClientRect(hwnd, &rc);
        const pw = max(1, rc.right - rc.left);
        const ph = max(1, rc.bottom - rc.top);

        // Remember active theme pack before prepareDuiWin32Host (which sets neutral fonts).
        const savedPack = app.theme.activePackId;
        const savedSeed = app.theme.activeSeedColor;
        const savedMode = app.theme.mode;
        prepareDuiWin32Host(*app);
        app.theme.useThemePack(savedPack, savedSeed, true);
        app.theme.setMode(savedMode, 0f);

        app.dew.syncFromFramebuffer(pw, ph, ScaleFactor.uniform(scale));
        app.dew.backend = gdi;
        gdi.translucentBackdrop = false;
        gdi.clearColor = app.theme.targetTokens().colors.windowBackground;
        syncNativeWindowFrame(cast(void*) hwnd, app.theme);

        pacer.attach(cast(void*) hwnd);
        ShowWindow(hwnd, SW_SHOWNORMAL);
        UpdateWindow(hwnd);
        pacer.setActive(app.hasActiveAnimations());
        return true;
    }

    void invalidate() @trusted nothrow
    {
        if (hwnd !is null)
            InvalidateRect(hwnd, null, FALSE);
    }

    int runMessageLoop() @trusted
    {
        MSG msg;
        while (GetMessageW(&msg, null, 0, 0) > 0)
        {
            TranslateMessage(&msg);
            DispatchMessageW(&msg);
        }
        return cast(int) msg.wParam;
    }

    LRESULT handle(UINT msg, WPARAM wp, LPARAM lp) @trusted
    {
        switch (msg)
        {
        case WM_ERASEBKGND:
            return 1;
        case WM_PAINT:
            {
                PAINTSTRUCT ps;
                auto dc = BeginPaint(hwnd, &ps);
                scope (exit) EndPaint(hwnd, &ps);
                gdi.clearColor = app.theme.current.colors.windowBackground;
                gdi.target = dc;
                app.frame(0);
                gdi.target = null;
                syncNativeWindowFrame(cast(void*) hwnd, app.theme);
                pacer.setActive(app.hasActiveAnimations());
            }
            return 0;
        case WM_APP_FRAME_TICK:
            pacer.acknowledgeTick();
            if (app.tickAnimations() || app.hasActiveAnimations())
                invalidate();
            else
                pacer.setActive(false);
            return 0;
        case WM_SIZE:
            if (wp != SIZE_MINIMIZED)
            {
                RECT rc;
                GetClientRect(hwnd, &rc);
                const pw = max(1, rc.right - rc.left);
                const ph = max(1, rc.bottom - rc.top);
                setDuiWin32MeasureScale(scale);
                app.dew.syncFromFramebuffer(pw, ph, ScaleFactor.uniform(scale));
                app.requestRebuild();
                RedrawWindow(hwnd, null, null, RDW_INVALIDATE_ | RDW_UPDATENOW_ | RDW_NOERASE_);
            }
            return 0;
        case WM_DPICHANGED_:
            scale = HIWORD(wp) / 96.0f;
            setDuiWin32MeasureScale(scale);
            invalidate();
            return 0;
        case WM_MOUSEMOVE:
            app.pointer(mouseMove(cast(short) LOWORD(lp) / scale, cast(short) HIWORD(lp) / scale, buttonHeld));
            invalidate();
            pacer.setActive(app.hasActiveAnimations());
            return 0;
        case WM_LBUTTONDOWN:
            SetCapture(hwnd);
            buttonHeld = true;
            app.pointer(mouseDown(cast(short) LOWORD(lp) / scale, cast(short) HIWORD(lp) / scale));
            invalidate();
            pacer.setActive(app.hasActiveAnimations());
            return 0;
        case WM_LBUTTONUP:
            ReleaseCapture();
            buttonHeld = false;
            app.pointer(mouseUp(cast(short) LOWORD(lp) / scale, cast(short) HIWORD(lp) / scale));
            invalidate();
            pacer.setActive(app.hasActiveAnimations());
            return 0;
        case WM_MOUSEWHEEL:
            {
                const delta = cast(short) HIWORD(wp);
                WheelEvent we;
                POINT pt = POINT(cast(short) LOWORD(lp), cast(short) HIWORD(lp));
                ScreenToClient(hwnd, &pt);
                we.x = pt.x / scale;
                we.y = pt.y / scale;
                we.dy = delta / 120.0f;
                app.wheel(we);
                invalidate();
                pacer.setActive(app.hasActiveAnimations());
            }
            return 0;
        case WM_CHAR:
            {
                if ((GetKeyState(VK_CONTROL) & 0x8000) != 0)
                    return 0;
                const wc = cast(wchar) wp;
                if (wc < 32 || wc == 127)
                    return 0;
                app.textInput(textInput(to!string(cast(dchar) wc)));
                invalidate();
            }
            return 0;
        case WM_KEYDOWN:
            {
                string keyName;
                switch (wp)
                {
                case VK_BACK: keyName = "Backspace"; break;
                case VK_DELETE: keyName = "Delete"; break;
                case VK_LEFT: keyName = "ArrowLeft"; break;
                case VK_RIGHT: keyName = "ArrowRight"; break;
                case VK_HOME: keyName = "Home"; break;
                case VK_END: keyName = "End"; break;
                case VK_TAB: keyName = "Tab"; break;
                case VK_RETURN: keyName = "Enter"; break;
                case VK_ESCAPE: keyName = "Escape"; break;
                default: break;
                }
                if (keyName.length)
                {
                    KeyEvent ev;
                    ev.key = keyName;
                    ev.phase = KeyPhase.Down;
                    ev.shift = (GetKeyState(VK_SHIFT) & 0x8000) != 0;
                    ev.ctrl = (GetKeyState(VK_CONTROL) & 0x8000) != 0;
                    app.key(ev);
                    invalidate();
                    return 0;
                }
            }
            break;
        case WM_DESTROY:
            pacer.stop();
            if (gdi !is null)
            {
                gdi.shutdown();
                gdi = null;
            }
            gHosts.remove(hwnd);
            PostQuitMessage(0);
            return 0;
        default:
            break;
        }
        return DefWindowProcW(hwnd, msg, wp, lp);
    }
}

/// Render an offscreen ClearType PNG screenshot via `DuiWin32DibBackend` (for `--dump-shots`).
bool renderOffscreenPng(ref DuiApp app, uint w, uint h, string outPath) @trusted
{
    loadDuiDefaultFonts();
    initDuiWin32Measure();
    setDuiWin32MeasureScale(1.0f);
    auto dib = new DuiWin32DibBackend();
    dib.translucentBackdrop = false;
    scope (exit) dib.shutdown();
    auto prev = app.dew.backend;
    app.dew.backend = dib;
    scope (exit) app.dew.backend = prev;
    app.dew.setContentScale(ScaleFactor.uniform(1.0f));
    app.dew.resize(w, h);
    app.requestRebuild();
    app.frame(0);
    app.snapAnimations();
    app.requestRebuild();
    app.frame(0);
    return dib.writePng(outPath);
}

private extern (Windows) LRESULT matWndProc(HWND hwnd, UINT msg, WPARAM wp, LPARAM lp) nothrow
{
    try
    {
        if (auto p = hwnd in gHosts)
            return (*p).handle(msg, wp, lp);
    }
    catch (Throwable)
    {
    }
    return DefWindowProcW(hwnd, msg, wp, lp);
}
