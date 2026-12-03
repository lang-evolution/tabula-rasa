device_flake_dir=$1
flake_path=${BASH_SOURCE[0]%/*}/../

# Hardcoded identifiers
PART_BOOT=dd4a77ac-5cbb-465a-b51f-4a3bbcd525d8
PART_NIX=ac7edfd6-d0ae-449c-90d1-80cf62b03a64

# Do not exit if these fail
umount -q /dev/disk/by-partuuid/$PART_BOOT
umount -q /dev/disk/by-partuuid/$PART_NIX

# Enable exit on failure
set -ex

root_dir=/tmp/`uuidgen`

# Make unique tmp root
mkdir -p $root_dir/{boot,nix}
mount /dev/disk/by-partuuid/$PART_NIX $root_dir/nix
mount /dev/disk/by-partuuid/$PART_BOOT $root_dir/boot

nixos-install --root $root_dir --flake $flake_path#$device
