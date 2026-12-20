{
  description = "FastFlowLM packaged from the latest upstream GitHub release";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      fastflowlm = import ./default.nix { inherit pkgs; };
    in
    {
      packages.${system} = {
        default = fastflowlm;
        fastflowlm = fastflowlm;
      };

      apps.${system}.default = {
        type = "app";
        program = "${fastflowlm}/bin/flm";
      };
    };
}
