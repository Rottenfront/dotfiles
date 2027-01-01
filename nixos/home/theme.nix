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
  tokamakPalette = import ./tokamak/palette.nix { inherit lib; };
  tokamakGtk = pkgs.callPackage ../packages/tokamak-gtk.nix { palette = tokamakPalette; };
  mactahoeKde = pkgs.fetchzip {
    url = "https://codeload.github.com/vinceliuice/MacTahoe-kde/tar.gz/cbf6a1f71b591d143184855d62f6272ce533e7c3";
    hash = "sha256-atdHgr9pCfg/VE8GGWF+4MZu6nRmVCz9TiylVATAwzs=";
  };
  mactahoePalette = import ./tokamak/palette.nix {
    inherit lib;
    # This file mirrors the color scheme from the same revision as the Kvantum assets.
    colorFile = ./mactahoe/MacTahoeDark.colors;
  };
  gtkTheme = {
    package = tokamakGtk;
    name = tokamakGtk.themeName;
  };
  qtTheme = "MacTahoeDark";
  qtStyle = "kvantum";
  qtAppearance = {
    icon_theme = iconTheme;
    standard_dialogs = "xdgdesktopportal";
    style = qtStyle;
  };
  qtPlatformTheme = "qt5ct:qt6ct";

  # Home Manager updates individual KConfig keys. Clear keys specific to the old scheme.
  colorGroups = lib.filterAttrs (
    group: _: lib.hasPrefix "Colors:" group || lib.hasPrefix "ColorEffects:" group || group == "KDE"
  );
  kdePalette = lib.recursiveUpdate (lib.mapAttrsRecursive (_: _: null) (
    colorGroups tokamakPalette.settings
  )) (colorGroups mactahoePalette.settings // { inherit (mactahoePalette.settings) WM; });
in
{
  gtk = {
    enable = true;
    theme = gtkTheme;
    gtk4.theme = gtkTheme;
    colorScheme = "dark";

    iconTheme = {
      package = mactahoe-icons;
      name = iconTheme;
    };

    font = {
      name = "Sans";
      size = 11;
    };
  };

  qt = {
    enable = true;

    platformTheme.name = "qtct";

    style.name = qtStyle;
    qt5ctSettings.Appearance = qtAppearance;
    qt6ctSettings.Appearance = qtAppearance;

    kvantum = {
      enable = true;
      settings.General.theme = qtTheme;
    };

    kde.settings.kdeglobals = kdePalette // {
      Icons.Theme = iconTheme;
      General = {
        ColorScheme = qtTheme;
        TintFactor = null;
      };
      UiSettings.ColorScheme = qtTheme;
    };
  };

  home.sessionVariables.QT_QPA_PLATFORMTHEME = lib.mkForce qtPlatformTheme;
  systemd.user.sessionVariables.QT_QPA_PLATFORMTHEME = lib.mkForce qtPlatformTheme;

  # MacTahoe uses SVG icons, including in apps whose wrappers omit QtSvg.
  home.packages = [
    (lib.getBin pkgs.libsForQt5.qtsvg)
    pkgs.qt6Packages.qtsvg
  ];

  xdg.configFile."Kvantum/MacTahoe".source = "${mactahoeKde}/Kvantum/MacTahoe";
  xdg.dataFile = {
    "color-schemes/MacTahoeDark.colors".source = ./mactahoe/MacTahoeDark.colors;
    "color-schemes/TokamakDark.colors".source = ./tokamak/TokamakDark.colors;
    "color-schemes/TokamakLight.colors".source = ./tokamak/TokamakLight.colors;
  };

  dconf.settings."org/gnome/desktop/interface" = {
    color-scheme = "prefer-dark";
    gtk-theme = gtkTheme.name;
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
