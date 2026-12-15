{
  pkgs ? import (builtins.fetchTarball {
    url = "https://github.com/NixOS/nixpkgs/archive/dd3cfcafd3168dacca0c76edcb40f60247041ade.tar.gz";
    sha256 = "sha256-T8KUB70oTLD9fjeCP0yS2gNVD4FiVTParnFUtZy42oI=";
  }) { },
}:
let
  packages = import ./packages.nix { inherit pkgs; };
in
pkgs.mkShell {
  packages = [
    packages.llamaZest
    pkgs.vulkan-tools
    pkgs.cacert
  ];
  QWEN_ZEST_SHELL = "1";
  # XRT locates its driver relative to this Debian multiarch layout.
  LD_LIBRARY_PATH =
    "${packages.xrt}/usr/lib/x86_64-linux-gnu:"
    + pkgs.lib.makeLibraryPath [ pkgs.vulkan-loader ]
    + ":/run/opengl-driver/lib";
  shellHook = ''
    export SSL_CERT_FILE=${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt
    echo "llama.cpp + Zest: run ./llm/run-qwen4.sh (first run downloads ~27.7 GB)."
  '';
}
