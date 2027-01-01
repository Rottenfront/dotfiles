{ inputs, lib, ... }:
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

  # Keep the Hyprland packages, plugins, and portal on one nixpkgs snapshot.
  nixpkgs.overlays = [
    (
      _: prev:
      let
        inherit (prev.stdenv) buildPlatform hostPlatform targetPlatform;
        snapshot = inputs.nixpkgs-hypr.legacyPackages.${hostPlatform.system} or { };
      in
      lib.optionalAttrs
        (buildPlatform.config == hostPlatform.config && hostPlatform.config == targetPlatform.config)
        (
          lib.filterAttrs (
            name: _:
            (lib.hasPrefix "hypr" name && name != "hypre")
            || name == "aquamarine"
            || name == "xdg-desktop-portal-hyprland"
          ) snapshot
        )
    )
  ];
}
