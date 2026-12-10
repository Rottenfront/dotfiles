{
  ...
}:

{
  imports = [
    ./shared.nix
  ];

  networking.hostName = "aorus";

  # I hope it's not required on zenbook
  networking.networkmanager.wifi.powersave = false;
}
