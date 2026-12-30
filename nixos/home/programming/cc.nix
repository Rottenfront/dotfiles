{
  inputs,
  config,
  lib,
  pkgs,
  ...
}:

{
  home.packages = with pkgs; [
    (lib.hiPrio clang)
    (lib.lowPrio gcc)

    clang-tools # clangd, clang-tidy, other utilities

    # build systems
    pkg-config
    cmake

    alsa-lib
    libxkbcommon
    wayland
    libx11
    libxcursor
    libxi
    libxrandr
    libxcb
    vulkan-loader
    libGL
    fontconfig
    freetype
    openssl
  ];
}
