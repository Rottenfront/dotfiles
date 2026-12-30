{ pkgs, ... }:

{
  users.groups.plugdev = { };

  environment.systemPackages = [ pkgs.vial ];

  services.udev = {
    packages = [
      pkgs.usb-blaster-udev-rules
      pkgs.vial
    ];

    extraRules = ''
      # fix for webhid
      SUBSYSTEM=="hidraw", TAG+="uaccess"
      # Keep the active seat user's ACL effective after the packaged Vial rule.
      SUBSYSTEM=="hidraw", KERNEL=="hidraw*", ATTRS{serial}=="*vial:f64c2b3c*", MODE="0660"
    '';
  };

  virtualisation.docker.enable = true;

  programs.nix-ld = {
    enable = true;

    libraries = with pkgs; [
      # List by default
      zlib
      zstd
      stdenv.cc.cc
      curl
      openssl
      attr
      libssh
      bzip2
      libxml2
      acl
      libsodium
      util-linux
      xz
      systemd
    ];
  };

}
