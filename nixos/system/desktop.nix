{ pkgs, ... }:

{

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  security.rtkit.enable = true;
  security.pam.services.swaylock = { };
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  services.printing = {
    enable = true;
    drivers = [ pkgs.hplipWithPlugin ];
  };

  hardware.printers = {
    ensureDefaultPrinter = "HP-LaserJet-M1212nf";
    ensurePrinters = [
      {
        name = "HP-LaserJet-M1212nf";
        description = "HP LaserJet Professional M1212nf MFP";
        deviceUri = "hp:/usb/HP_LaserJet_Professional_M1212nf_MFP?serial=000000000QJ87PBLPR1a";
        model = "drv:///hp/hpcups.drv/hp-laserjet_professional_m1212nf_mfp.ppd";
      }
    ];
  };

  hardware.sane = {
    enable = true;
    extraBackends = [ pkgs.hplipWithPlugin ];
  };

  environment.systemPackages = [ pkgs.simple-scan ];

  services.getty.autologinUser = null;

  services.greetd = {
    enable = true;
    useTextGreeter = true;
    settings.default_session = {
      user = "greeter";
      command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --cmd '${pkgs.uwsm}/bin/uwsm start hyprland.desktop'";
    };
  };

  services = {
    udisks2 = {
      enable = true;
      settings."mount_options.conf".defaults.ntfs_drivers = "ntfs";
    };
    gvfs.enable = true;
  };

  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-hyprland
      xdg-desktop-portal-gtk
    ];
    config = {
      hyprland.preferred = [
        "hyprland"
        "gtk"
      ];
    };
  };

  programs.hyprland = {
    enable = true;
    withUWSM = true;
    xwayland.enable = true;
  };
  programs.thunar = {
    enable = true;
    plugins = [ pkgs.thunar-volman ];
  };
}
