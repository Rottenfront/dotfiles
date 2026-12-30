{ pkgs, ... }:

{
  boot.kernelModules = [ "ntsync" ];

  programs.steam = {
    enable = true;
    protontricks.enable = true;

    package = pkgs.steam.override {
      extraEnv = {
        PROTON_NO_NTSYNC = "0";
        PROTON_USE_NTSYNC = "1";
        PROTON_NATIVE_WAYLAND = "1";
        MANGOHUD = "1";
      };
    };
  };
  programs.gamemode.enable = true;
  programs.gamescope.enable = true;
}
