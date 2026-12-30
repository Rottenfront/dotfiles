{
  pkgs,
  ...
}:

{
  imports = [
    ./hyprland.nix
    ./vicinae.nix
    ./xdg.nix
  ];
}
