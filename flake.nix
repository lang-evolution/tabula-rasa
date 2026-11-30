{
  description = "Tabula Rasa - Amnesiac OS for the MSI Vector 17HX Laptop";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
  };

  outputs =
    {
      self,
      nixpkgs,
      ...
    }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config = {
          allowUnfree = true;
        };
      };
    in
    {
      nixosConfigurations.vector = nixpkgs.lib.nixosSystem {
        system = system;
        pkgs = pkgs;
        modules = [
          ./hardware_configuration.nix
          ./base.nix
        ];
      };
    };
}

