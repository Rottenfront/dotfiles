{
  ...
}:

{
  imports = [
    ./applications.nix
    ./fastfetch.nix
    ./programming/mod.nix
    ./shell/mod.nix
    ./shell.nix
    ./theme.nix
    ./gaming.nix
  ];

  home.username = "rtfr";
  home.homeDirectory = "/home/rtfr";

  home.stateVersion = "27.05";

  programs.home-manager.enable = true;
}
