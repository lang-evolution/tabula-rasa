#! /usr/bin/env nix-shell
#! nix-shell -i bash -p util-linux nilfs-utils parted

# WARNING - CAN CAUSE IRREVERSIBLE DATA LOSS

disk=$1

# Hardcoded identifiers
PART_BOOT=dd4a77ac-5cbb-465a-b51f-4a3bbcd525d8
PART_NIX=ac7edfd6-d0ae-449c-90d1-80cf62b03a64

# Do not exit if these fail
umount -q /dev/disk/by-partuuid/$PART_BOOT
umount -q /dev/disk/by-partuuid/$PART_NIX

set -ex

# Resize partitions
echo -e "size=128M,type=uefi,uuid=$PART_BOOT,bootable\nsize=+,type=linux,uuid=$PART_NIX" | sfdisk --wipe always $disk

# Let the sync work
sleep 2

# Format partitions without safety checks
mkfs.fat -F 32 -I /dev/disk/by-partuuid/$PART_BOOT
mkfs.nilfs2 -f /dev/disk/by-partuuid/$PART_NIX

# Set flags
parted $disk set 1 boot on
parted $disk set 1 esp on


echo "$disk has been successfully partitioned!"
