{ pkgs, ... }:

{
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
}
