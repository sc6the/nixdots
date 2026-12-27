{
  description = "NixOS + niri, black and white";

  # Both on the 26.11 release; to upgrade NixOS, change both numbers together
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    stylix = {
      url = "github:nix-community/stylix/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, stylix, ... }: {
    # The name has to match networking.hostName, so `rebuild` finds it by itself
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      modules = [
        stylix.nixosModules.stylix
        ./configuration.nix
        ./theme.nix
      ];
    };
  };
}
