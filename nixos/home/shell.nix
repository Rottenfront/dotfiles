{ pkgs, ... }:

{
  # Fish initialization lives in the manually linked fish/config.fish.
  home.packages = with pkgs; [
    any-nix-shell

    gdu

    unzip
    p7zip

    wget

    yazi

    btop

    bat
    eza
    fd
    fzf
    ripgrep
    jq
    yq
    zoxide

    file

    usbutils
    pciutils

    lsof

  ];
}
