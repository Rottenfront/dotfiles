{
  inputs,
  config,
  lib,
  pkgs,
  ...
}:

{
  home.packages =
    let
      haskell = pkgs.haskell.packages.ghc9103;
      devPackages = ps: [
        ps.parsec
        ps.pretty-simple
      ];
      # Use the packaged Hoogle executable with the GHC 9.10 documentation.
      haskellWithHoogle = haskell.extend (
        _: _: {
          inherit (pkgs.haskellPackages) hoogle;
        }
      );
    in
    [
      # the compiler and documentation search
      (haskell.ghcWithPackages devPackages)
      (haskellWithHoogle.hoogleWithPackages devPackages)
      # toolchain
      pkgs.cabal-install
      # language server
      haskell.haskell-language-server
      # metadata generator for hls
      haskell.implicit-hie
      # formatter
      pkgs.fourmolu
      # tags and debugger
      haskell.fast-tags
      haskell.ghci-dap
      # Adapter 0.0.42 predates the hie-bios 0.21 target argument.
      # (pkgs.haskell.lib.compose.overrideCabal (old: {
      #   postPatch = (old.postPatch or "") + ''
      #     substituteInPlace src/Haskell/Debug/Adapter/State/Init/Launch.hs \
      #       --replace-fail 'HIE.getCompilerOptions startup_file HIE.LoadFile cradle' \
      #       'HIE.getCompilerOptions (HIE.TargetWithContext startup_file []) HIE.LoadFile cradle'
      #   '';
      # }) haskell.haskell-debug-adapter)
      # parser utilities
      haskell.BNFC
      haskell.alex
      haskell.happy
    ];
}
