{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    ayuz = {
      url = "github:Traciges/Ayuz";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    artcraft = {
      url = "github:devitek/artcraft-nixos";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    bootvine = {
      url = "git+https://codeberg.org/wvhulle/bootvine";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    wlctl = {
      url = "github:aashish-thapa/wlctl";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    cintec = {
      url = "github:PepsiCommunity/cintec";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nib = {
      url = "github:manic-systems/nib";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    zapret = {
      url = "github:novvux/zapret-discord-youtube-nix.flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    helium = {
      url = "path:/home/rtfr/dotfiles/nix-apps/helium";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    mactahoe-icons = {
      url = "github:vinceliuice/MacTahoe-icon-theme";
      flake = false;
    };

    colloid-kde = {
      url = "github:vinceliuice/Colloid-kde";
      flake = false;
    };
  };

  outputs =
    {
      nixpkgs,
      home-manager,
      ...
    }@inputs:

    let
      commonModules = home-manager: [
        inputs.zapret.nixosModules.default
        inputs.bootvine.nixosModules.default
        inputs.artcraft.nixosModules.default
        home-manager.nixosModules.home-manager
        {
          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            extraSpecialArgs = { inherit inputs; };
            users.rtfr = import ./home;
          };
        }
        ./shared.nix
      ];
      mkHost =
        nixpkgs: home-manager: modules:
        nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit inputs; };
          modules = commonModules home-manager ++ modules;
        };
    in
    {
      nixosConfigurations = {
        aorus = mkHost nixpkgs home-manager [ ./aorus.nix ];
        zenbook = mkHost nixpkgs home-manager [
          inputs.ayuz.nixosModules.default
          ./zenbook.nix
        ];
      };
    };
}
