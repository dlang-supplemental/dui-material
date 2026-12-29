/// Material Design 3 surface & navigation wrappers (`M3Card`, `M3AppBar`, `M3NavigationRail`).
module dui_material.surfaces;

import dew;
import dui.display.text : Label;
import dui.theme : LabelStyle;
import dui.theme_paint : hintSurface, SurfaceRole;

enum M3CardVariant : ubyte
{
    elevated,
    filled,
    outlined,
}

/// Material 3 card container (`radius = 16`).
Widget M3Card(Widget[] children, M3CardVariant variant = M3CardVariant.elevated) @safe
{
    auto box = VStack(children).spacing(8).padding(16);
    final switch (variant)
    {
    case M3CardVariant.elevated:
        return hintSurface(box, SurfaceRole.card, false, 16f);
    case M3CardVariant.filled:
        return hintSurface(box, SurfaceRole.muted, false, 16f);
    case M3CardVariant.outlined:
        return hintSurface(box, SurfaceRole.card, true, 16f);
    }
}

/// Material 3 top app bar (`height = 56`).
Widget M3AppBar(const(char)[] title, Widget[] trailing = null) @safe
{
    Widget[] items;
    items ~= Label(title, LabelStyle.title2).flexGrow(1);
    foreach (t; trailing)
        items ~= t;
    return hintSurface(
        HStack(items).spacing(8).paddingXY(16, 0).height(56).width(Length.percent(100))
            .alignItems(AlignItems.Center),
        SurfaceRole.toolbar,
        false,
        0f);
}

/// Material 3 slim vertical navigation rail (`width = 76`).
Widget M3NavigationRail(Widget[] destinations) @safe
{
    return hintSurface(
        VStack(destinations).spacing(8).paddingXY(8, 12).width(76).height(Length.percent(100))
            .alignItems(AlignItems.Center),
        SurfaceRole.sidebar,
        false,
        0f);
}
