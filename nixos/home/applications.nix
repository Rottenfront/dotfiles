{ inputs, pkgs, ... }:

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

      cabextract

      inputs.helium.packages.${stdenv.hostPlatform.system}.default

      blender

      kdePackages.dolphin
      kdePackages.kio-extras
      kdePackages.kio-fuse
    ];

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
