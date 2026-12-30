{
  pkgs,
  lib,
  ...
}:

{
  home.sessionVariables = {
    # Home profiles do not run the OCaml library setup hooks used by nix-shell.
    OCAMLPATH = lib.makeSearchPath "lib/ocaml/${pkgs.ocaml.version}/site-lib" (
      lib.closePropagation [ pkgs.ocamlPackages.alcotest ]
    );
  };

  home.packages = with pkgs; [
    ocaml
    dune_3
    ocamlPackages.findlib
    ocamlPackages.alcotest
    ocamlPackages.ocaml-lsp
  ];
}
