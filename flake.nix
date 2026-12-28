{
  description = "NixOS + niri, black and white";

  inputs = {
    # nixpkgs and stylix are both on the 26.11 release; to upgrade NixOS, change
    # both numbers together
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    stylix = {
      url = "github:nix-community/stylix/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Newer versions of single apps, listed in configuration.nix
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    # Knows which package has which command, for comma (`, cowsay hi`)
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, stylix, nix-index-database, ... }@inputs:
    let
      host = dir: nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs; };
        modules = [
          stylix.nixosModules.stylix
          nix-index-database.nixosModules.default
          ./configuration.nix
          ./theme.nix
          dir
        ];
      };
    in {
      # The names have to match networking.hostName, so `rebuild` finds them by itself
      nixosConfigurations.nixos = host ./hosts/laptop;
      nixosConfigurations.pc = host ./hosts/pc;
    };
}
