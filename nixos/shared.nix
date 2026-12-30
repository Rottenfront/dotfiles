{ ... }:
{
  imports = [
    ./hardware-configuration.nix
    ./fonts.nix
    ./system/printer.nix
    ./system/base.nix
    ./system/desktop.nix
    ./system/gaming.nix
    ./system/development.nix
    ./system/networking.nix
  ];
}
