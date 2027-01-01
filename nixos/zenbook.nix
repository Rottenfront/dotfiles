{
  config,
  lib,
  pkgs,
  ...
}:

let
  aic8800d80 = config.boot.kernelPackages.callPackage ./packages/aic8800d80.nix { };
in
{
  hardware.cpu.amd.ryzen-smu.enable = true;
  networking.hostName = "zenbook";

  boot.extraModulePackages = [ aic8800d80 ];
  hardware.firmware = [ aic8800d80.firmware ];

  # Eject the dongle's virtual driver disk so its firmware loader can bind.
  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="block", ENV{DEVTYPE}=="disk", ATTRS{idVendor}=="a69c", ATTRS{idProduct}=="5721", RUN+="${lib.getBin pkgs.util-linux}/bin/eject /dev/%k"
  '';

  fileSystems."/".options = [ "compress=zstd:3" ];

  security.pam.loginLimits = [
    {
      domain = "rtfr";
      type = "soft";
      item = "memlock";
      value = "unlimited";
    }
    {
      domain = "rtfr";
      type = "hard";
      item = "memlock";
      value = "unlimited";
    }
  ];

  environment.systemPackages = with pkgs; [
    ryzenadj
  ];

  services.ayuz = {
    enable = true;
    supportMyAsusKey = true;
    fnKeyMode = "function";
  };

  # Let asusd manage both platform profiles and CPU energy preferences.
  # Balanced on AC avoids the default Performance policy while allowing boost
  # when needed; Quiet remains the battery default.
  services.asusd.asusdConfig.text = ''
    (
        charge_control_end_threshold: 80,
        base_charge_control_end_threshold: 80,
        disable_nvidia_powerd_on_battery: true,
        ac_command: "",
        bat_command: "",
        platform_profile_linked_epp: true,
        platform_profile_on_battery: Quiet,
        change_platform_profile_on_battery: true,
        platform_profile_on_ac: Performance,
        change_platform_profile_on_ac: true,
        profile_quiet_epp: Power,
        profile_balanced_epp: BalancePower,
        profile_custom_epp: Performance,
        profile_performance_epp: Performance,
        ac_profile_tunings: {},
        dc_profile_tunings: {},
        armoury_settings: {},
    )
  '';
  systemd.services.asusd.restartTriggers = [
    config.environment.etc."asusd/asusd.ron".source
  ];

  services.upower.enable = true;

  home-manager.users.rtfr.systemd.user.services.zenbook-display-power = {
    Unit = {
      Description = "Switch the Zenbook panel refresh rate with AC power";
      After = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = lib.getExe (
        pkgs.writeShellApplication {
          name = "zenbook-display-power";
          runtimeInputs = [
            pkgs.coreutils
            pkgs.hyprland
            pkgs.jq
            pkgs.upower
          ];
          text = builtins.readFile ./scripts/zenbook_display_power.sh;
        }
      );
      Restart = "on-failure";
      RestartSec = 2;
    };
  };
}
