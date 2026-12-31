{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:

let
  dolphinGlobalView = "${config.xdg.dataHome}/dolphin/view_properties/global";
in
{
  home.packages =
    with pkgs;
    let
      mediaTools = [
        ffmpeg
        flac
        cuetools
        shntool
        kid3-cli
        imagemagick
      ];
    in
    mediaTools
    ++ [
      (inputs.cintec.packages.${stdenv.hostPlatform.system}.default.overrideAttrs (old: {
        doCheck = false;
      }))
      pwvucontrol
      easyeffects

      bluetui
      inputs.wlctl.packages.${stdenv.hostPlatform.system}.default
      thronectl

      qbittorrent

      discord
      telegram-desktop

      rnote

      codex
      chatgpt

      cabextract

      inputs.helium.packages.${stdenv.hostPlatform.system}.default

      blender

      kdePackages.dolphin
      kdePackages.kio-extras
      kdePackages.kio-fuse
    ];

  qt.kde.settings.dolphinrc = {
    General.GlobalViewProps = true;
    DetailsMode = {
      IconSize = 16;
      PreviewSize = 16;
    };
  };

  home.activation.dolphinView = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    dolphinViewDir=${lib.escapeShellArg dolphinGlobalView}
    dolphinViewFile="$dolphinViewDir/.directory"
    run mkdir -p "$dolphinViewDir"

    # Dolphin can store the global view in an extended attribute.
    if ! ${lib.getExe pkgs.gnugrep} -Eq '^\[(Dolphin|Settings)\]' "$dolphinViewFile" 2>/dev/null &&
      dolphinSavedView="$("${lib.getBin pkgs.attr}/bin/getfattr" --only-values -n 'user.kde.fm.viewproperties#1' "$dolphinViewDir" 2>/dev/null)" &&
      [[ -n "$dolphinSavedView" ]]; then
      run ${pkgs.runtimeShell} -c 'printf "\n%s\n" "$1" >> "$2"' bash "$dolphinSavedView" "$dolphinViewFile"
    fi

    # ViewMode=1 selects Details.
    run ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$dolphinViewFile" --group Dolphin --key ViewMode 1
  '';

  programs = {
    chromium.enable = true;
    firefox.enable = true;
    thunderbird.enable = true;

    ghostty = {
      enable = true;
      enableFishIntegration = true;
      installBatSyntax = true;
      systemd.enable = true;
      settings = {
        font-family = "Cascadia Code NF";
        font-feature = "-calt -liga -dlig";
        font-size = 10;
        theme = "Patina Dark";
        background-opacity = 0.95;
        background-opacity-cells = true;
      };
    };

    mpv.enable = true;
    imv.enable = true;
    zathura = {
      enable = true;
      package = pkgs.zathura.override {
        plugins = with pkgs.zathuraPkgs; [
          zathura_pdf_mupdf
          zathura_djvu
        ];
      };

      options = {
        selection-clipboard = "clipboard";
      };
    };
  };
}
