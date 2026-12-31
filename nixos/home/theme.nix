{
  inputs,
  lib,
  pkgs,
  ...
}:

let
  mactahoe-icons = import ../packages/mactahoe-icons.nix {
    inherit pkgs inputs;
  };
  iconTheme = "MacTahoe-dark";
  colloidGtk = {
    package = pkgs.colloid-gtk-theme;
    name = "Colloid-Dark";
  };
  qtStyle = "Fusion";
  tokamakDark = "TokamakDark";
  qtAppearance = {
    icon_theme = iconTheme;
    standard_dialogs = "xdgdesktopportal";
    style = qtStyle;
    custom_palette = true;
    color_scheme_path = "${./tokamak/TokamakDark-qtct.conf}";
  };
  qtPlatformTheme = "qt5ct:qt6ct";
in
{
  gtk = {
    enable = true;
    theme = colloidGtk;
    gtk4.theme = colloidGtk;
    colorScheme = "dark";

    iconTheme = {
      package = mactahoe-icons;
      name = iconTheme;
    };

    font = {
      name = "Sofia Sans";
      size = 11;
    };
  };

  qt = {
    enable = true;

    platformTheme.name = "qtct";

    style.name = qtStyle;
    qt5ctSettings.Appearance = qtAppearance;
    qt6ctSettings.Appearance = qtAppearance;

    kde.settings.kdeglobals = {
      Icons.Theme = iconTheme;
      General.ColorScheme = tokamakDark;
      UiSettings.ColorScheme = tokamakDark;
    };
  };

  home.sessionVariables.QT_QPA_PLATFORMTHEME = lib.mkForce qtPlatformTheme;
  systemd.user.sessionVariables.QT_QPA_PLATFORMTHEME = lib.mkForce qtPlatformTheme;

  # MacTahoe uses SVG icons, including in apps whose wrappers omit QtSvg.
  home.packages = [
    (lib.getBin pkgs.libsForQt5.qtsvg)
    pkgs.qt6Packages.qtsvg
  ];

  xdg.dataFile = {
    "color-schemes/TokamakDark.colors".source = ./tokamak/TokamakDark.colors;
    "color-schemes/TokamakLight.colors".source = ./tokamak/TokamakLight.colors;
  };

  dconf.settings."org/gnome/desktop/interface" = {
    color-scheme = "prefer-dark";
    gtk-theme = colloidGtk.name;
    icon-theme = iconTheme;
  };

  home.pointerCursor = {
    enable = true;
    gtk.enable = true;
    x11.enable = true;
    size = 24;
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Ice";
  };
}
