# Attempt to instantiate the next NixOS build generation
# based on the flake config at /tabula-rasa/flake.nix
set -e
nix-channel --update
sudo nixos-rebuild switch --flake /tabula-rasa#tabula-rasa
