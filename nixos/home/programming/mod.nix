{
  config,
  inputs,
  pkgs,
  ...
}:

{
  imports = [
    ./cc.nix
    ./fpga.nix
    ./haskell.nix
    ./latex.nix
    ./ocaml.nix
  ];

  home.sessionVariables = {
    PYTHONSTARTUP = "${config.home.homeDirectory}/.pythonrc.py";
  };

  home.file.".pythonrc.py".text = ''
    from math import *
  '';

  xdg.dataFile."nvim/site/pack/home-manager/start/mini.icons".source = pkgs.vimPlugins.mini-icons;

  home.packages = with pkgs; [
    automake

    (python314.withPackages (
      ps: with ps; [
        numpy
        scipy
        matplotlib
      ]
    ))
    nodejs

    rustup
    rustPlatform.bindgenHook

    odin

    # programming tools
    lua-language-server
    pyright
    tree-sitter # parser generation for nvim-treesitter
    nixfmt
    inputs.nib.packages.${stdenv.hostPlatform.system}.default
    vscode-json-languageserver

    codex
  ];

  programs = {
    gh.enable = true;
    git = {
      enable = true;
      settings = {
        user = {
          email = "rottenfront@atomicmail.io";
          name = "Andre Rottenfront";
        };
      };
    };

    zed-editor = {
      enable = true;
      userSettings = {
        buffer_font_size = 12;
        buffer_font_family = "Cascadia Code NF";
        features = {
          copilot = false;
        };
        telemetry = {
          metrics = false;
        };
        ui_font_size = 14;
        ui_font_family = "Sofia Sans";
        vim_mode = false;
      };
    };
  };
}
