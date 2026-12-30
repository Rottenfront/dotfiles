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
  qtAppearance = {
    icon_theme = iconTheme;
    style = "kvantum";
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

    style.name = "kvantum";
    qt5ctSettings.Appearance = qtAppearance;
    qt6ctSettings.Appearance = qtAppearance;

    kvantum = {
      enable = true;
      settings.General.theme = "ColloidDark";
    };
  };

  home.sessionVariables.QT_QPA_PLATFORMTHEME = lib.mkForce qtPlatformTheme;
  systemd.user.sessionVariables.QT_QPA_PLATFORMTHEME = lib.mkForce qtPlatformTheme;

  # MacTahoe uses SVG icons, including in apps whose wrappers omit QtSvg.
  home.packages = [
    (lib.getBin pkgs.libsForQt5.qtsvg)
    pkgs.qt6Packages.qtsvg
  ];

  xdg.configFile."Kvantum/Colloid".source = "${inputs.colloid-kde}/Kvantum/Colloid";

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
