{
  description = "Tabula Rasa - Vector 17HX Edition";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
  };

  outputs =
    {
      nixpkgs,
      ...
    }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };
    in
    {
      nixosConfigurations.tabula-rasa = nixpkgs.lib.nixosSystem {
        system = system;
        pkgs = pkgs;
        modules = [ ../shared.nix ./device.nix ];
      };
    };
}
