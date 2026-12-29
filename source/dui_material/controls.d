/// Material Design 3 selection & toggle wrappers built on DUI's spring-enabled controls.
module dui_material.controls;

import dew;
import dui.controls.select : Chip, SegmentedControl;
import dui.controls.toggle : SwitchControl;
import dui.state : State;
import dui.theme_paint : hintSurface, SurfaceRole;

/// M3 toggle switch delegating to DUI's spring-animated `SwitchControl` (thumb morphs automatically under M3 theme).
Widget M3Switch(ref State!bool on, const(char)[] label = null) @trusted
{
    return SwitchControl(on, label);
}

/// M3 pill segmented button group delegating to DUI's `RectSpring`-animated `SegmentedControl`.
Widget M3SegmentedButton(const(char)[][] options, ref State!size_t selectedIndex) @trusted
{
    return SegmentedControl(options, selectedIndex);
}

/// M3 filter/assist chip (`radius = 8`).
Widget M3Chip(const(char)[] label, bool selected = false,
    ClickHandler onClick = null, ClickHandler onRemove = null) @safe
{
    return hintSurface(
        Chip(label, selected, onClick, onRemove).height(32),
        selected ? SurfaceRole.badgeAccent : SurfaceRole.badgeOutline,
        !selected,
        8f);
}
