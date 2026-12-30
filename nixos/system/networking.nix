{ pkgs, ... }:

{
  networking.networkmanager.enable = true;

  services.openssh.enable = true;

  programs.amnezia-vpn.enable = true;
  programs.throne = {
    enable = true;
    tunMode.enable = true;
  };

  services.zapret-discord-youtube = {
    enable = true;
    strategy = "general_alt12.bat";
  };
}
