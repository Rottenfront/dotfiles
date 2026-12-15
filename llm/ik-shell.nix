{
  pkgs ? import (builtins.fetchTarball {
    url = "https://github.com/NixOS/nixpkgs/archive/dd3cfcafd3168dacca0c76edcb40f60247041ade.tar.gz";
    sha256 = "sha256-T8KUB70oTLD9fjeCP0yS2gNVD4FiVTParnFUtZy42oI=";
  }) { },
  vulkan ? true,
}:
let
  ik = import ./ik-package.nix { inherit pkgs vulkan; };
in
pkgs.mkShell {
  packages = [
    ik
    pkgs.cacert
  ];
  IK_LLAMA_SHELL = "1";
  LD_LIBRARY_PATH = pkgs.lib.makeLibraryPath [ pkgs.vulkan-loader ] + ":/run/opengl-driver/lib";
  shellHook = ''
    export SSL_CERT_FILE=${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt
    echo "ik_llama.cpp: ik-llama-server, ik-llama-cli, ik-llama-bench, ik-llama-quantize"
  '';
}
