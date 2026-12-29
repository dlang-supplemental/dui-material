/// Material Design 3 button wrappers built on DUI's `Widget` + `ThemePaintHints`.
module dui_material.buttons;

import dew;
import dui.controls.button : StyledButton;
import dui.theme : ButtonVariant;
import dui.theme_paint : hintButton, hintCenteredText, hintSurface, SurfaceRole;

/// High-emphasis filled pill button (primary action).
Widget M3FilledButton(const(char)[] label, ClickHandler onClick = null, bool disabled = false) @safe
{
    return StyledButton(label, ButtonVariant.accent, onClick, disabled).height(40);
}

/// Medium-emphasis tonal filled button (`secondaryContainer`).
Widget M3FilledTonalButton(const(char)[] label, ClickHandler onClick = null, bool disabled = false) @safe
{
    return StyledButton(label, ButtonVariant.secondary, onClick, disabled, true).height(40);
}

/// Medium-emphasis outlined pill button.
Widget M3OutlinedButton(const(char)[] label, ClickHandler onClick = null, bool disabled = false) @safe
{
    return StyledButton(label, ButtonVariant.bordered, onClick, disabled).height(40);
}

/// Low-emphasis text button.
Widget M3TextButton(const(char)[] label, ClickHandler onClick = null, bool disabled = false) @safe
{
    return StyledButton(label, ButtonVariant.plain, onClick, disabled).height(40);
}

/// Elevated pill button with subtle drop shadow.
Widget M3ElevatedButton(const(char)[] label, ClickHandler onClick = null, bool disabled = false) @safe
{
    auto b = StyledButton(label, ButtonVariant.bordered, onClick, disabled).height(40);
    return hintSurface(b, SurfaceRole.card, false, 20f);
}

/// Circular 40×40 icon button.
Widget M3IconButton(const(char)[] glyph, ClickHandler onClick = null, bool disabled = false) @safe
{
    auto b = StyledButton(glyph, ButtonVariant.plain, onClick, disabled).width(40).height(40);
    return hintCenteredText(hintSurface(b, SurfaceRole.listRow, false, 20f));
}

/// Standard 56×56 Floating Action Button (`radius = 16`).
Widget M3Fab(const(char)[] glyph, ClickHandler onClick = null) @safe
{
    auto b = StyledButton(glyph, ButtonVariant.accent, onClick).width(56).height(56);
    return hintCenteredText(hintSurface(hintButton(b, ButtonVariant.accent), SurfaceRole.badgeAccent, false, 16f));
}

/// Extended Floating Action Button with text label (`height = 56`, `radius = 16`).
Widget M3ExtendedFab(const(char)[] label, ClickHandler onClick = null) @safe
{
    auto b = StyledButton(label, ButtonVariant.accent, onClick).height(56).paddingXY(20, 0);
    return hintSurface(hintButton(b, ButtonVariant.accent), SurfaceRole.badgeAccent, false, 16f);
}
