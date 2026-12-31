pragma Singleton
import QtQuick

QtObject {
    // TokamakDark.colors and Union’s Tokamak materials.css mapped to the shell's roles.
    readonly property color frost: Qt.alpha(surface_container_high, 0.88)
    readonly property int accentWidth: 3
    readonly property int antialiasingSamples: 4
    readonly property color background: "#1e1e1e"
    readonly property int barHeight: 34
    readonly property int barPadding: 20
    readonly property int barPaddingCompact: 16
    readonly property int barWidgetHeight: 28
    readonly property int borderEmphasis: 2
    readonly property int buttonHeight: 44
    readonly property int buttonHeightLarge: 48
    readonly property int clockAngleModulus: 360
    readonly property int controlCenterWidth: 450
    readonly property int durationColor: 180
    readonly property int durationExit: 280
    readonly property int durationExpand: 220
    readonly property int durationFade: 250
    readonly property int durationFast: 150
    readonly property int durationHover: 120
    readonly property int durationInstant: 50
    readonly property int durationLong: 400
    readonly property int durationMedium: 300
    readonly property int durationMid: 380
    readonly property int durationNormal: 200
    readonly property int durationPress: 90
    readonly property int durationQuick: 100
    readonly property int durationShort: 120
    readonly property int durationSlow: 650
    readonly property color error: "#f05a5f"
    readonly property color error_container: Qt.tint(background, Qt.alpha(error, 0.20))
    readonly property int fontBody: 12
    readonly property int fontCaption: 10
    readonly property int fontDisplay: 28
    readonly property int fontHeading: 15
    readonly property int fontIcon: 16
    readonly property int fontIconLarge: 24
    readonly property int fontIconMedium: 18
    readonly property int fontLarge: 22
    readonly property int fontMedium: 14
    readonly property int fontMicro: 9
    readonly property int fontSmall: 11
    readonly property int fontTiny: 8
    readonly property int fontTitle: 20
    readonly property int iconBadgeSize: 36
    readonly property string icons: "Material Design Icons"
    readonly property color inverse_on_surface: surface_container_high
    readonly property color inverse_primary: primary
    readonly property color inverse_surface: on_surface
    readonly property real letterSpacingWide: 2
    readonly property string materialIcons: "Material Icons"
    readonly property string mono: "Cascadia Code"
    readonly property color on_background: on_surface
    readonly property color on_error: background
    readonly property color on_error_container: "#ffdcdc"
    readonly property color on_primary: "#ffffff"
    readonly property color on_primary_container: primary_fixed
    readonly property color on_primary_fixed: background
    readonly property color on_primary_fixed_variant: primary_container
    readonly property color on_secondary: background
    readonly property color on_secondary_container: secondary_fixed
    readonly property color on_secondary_fixed: background
    readonly property color on_secondary_fixed_variant: secondary_container
    readonly property color on_surface: "#eff3fa"
    readonly property color on_surface_variant: "#9ea9be"
    readonly property color on_tertiary: background
    readonly property color on_tertiary_container: tertiary_fixed
    readonly property color on_tertiary_fixed: background
    readonly property color on_tertiary_fixed_variant: tertiary_container
    readonly property real windowOpacity: 0.95
    readonly property real opacityMuted: 0.6
    readonly property real opacitySecondary: 0.7
    readonly property real opacityStrong: 0.8
    readonly property real opacitySubtle: 0.3
    readonly property color outline: Qt.tint(background, Qt.alpha(on_surface, 0.36))
    readonly property color outline_variant: Qt.tint(background, Qt.alpha(on_surface, 0.17))
    readonly property int paddingLarge: 24
    readonly property int paddingSection: 20
    readonly property color primary: "#7349e9"
    readonly property color primary_container: Qt.tint(background, Qt.alpha(primary_fixed, 0.24))
    readonly property color primary_fixed: "#ece5ff"
    readonly property color primary_fixed_dim: primary
    readonly property int radiusCard: 16
    readonly property int radiusCompact: 6
    readonly property int radiusDialog: 28
    readonly property int radiusLarge: 12
    readonly property int radiusMedium: 9
    readonly property int radiusNormal: 9
    readonly property int radiusPanel: 12
    readonly property int radiusPill: 14
    readonly property int radiusSmall: 4
    readonly property int radiusTiny: 2
    readonly property string sans: "PT Sans"
    readonly property color scrim: "#000000"
    readonly property color secondary: "#9a7bf4"
    readonly property color secondary_container: Qt.tint(background, Qt.alpha(secondary, 0.20))
    readonly property color secondary_fixed: "#e1d6ff"
    readonly property color secondary_fixed_dim: secondary
    readonly property real sectionLetterSpacing: 0.3
    readonly property color shadow: "#000000"
    readonly property int size: 13
    readonly property string sliderMono: mono
    readonly property color source_color: primary
    readonly property int spacingCompact: 6
    readonly property int spacingLarge: 12
    readonly property int spacingMedium: 10
    readonly property int spacingNormal: 8
    readonly property int spacingSection: 14
    readonly property int spacingSmall: 4
    readonly property int spacingTiny: 2
    readonly property int spacingWide: 16
    readonly property int statCardHeight: 95
    readonly property int statCardWidth: 115
    readonly property color statCritical: error
    readonly property color statCriticalEnd: Qt.darker(error, 1.25)
    readonly property int statGraphHeight: 55
    readonly property int statGraphWidth: 95
    readonly property color statWarning: "#f5a032"
    readonly property color statWarningEnd: Qt.darker(statWarning, 1.25)
    readonly property color surface: background
    readonly property color surface_bright: outline_variant
    readonly property color surface_container: "#1e1e1e"
    readonly property color surface_container_high: "#242424"
    readonly property color surface_container_highest: Qt.tint(background, Qt.alpha(on_surface, 0.12))
    readonly property color surface_container_low: "#212121"
    readonly property color surface_container_lowest: "#171717"
    readonly property color surface_dim: background
    readonly property color surface_tint: primary
    readonly property color surface_variant: outline_variant
    readonly property string symbols: "Symbols Nerd Font"
    readonly property color tertiary: "#e495dd"
    readonly property color tertiary_container: Qt.tint(background, Qt.alpha(tertiary, 0.20))
    readonly property color tertiary_fixed: "#ffd6fb"
    readonly property color tertiary_fixed_dim: tertiary
    readonly property int timerInputHeight: 50
    readonly property int timerInputWidth: 70
    readonly property string timerMono: "monospace"
    readonly property int workspaceSize: 26
}
