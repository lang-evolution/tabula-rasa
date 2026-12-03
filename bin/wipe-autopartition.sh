#! /usr/bin/env nix-shell
#! nix-shell -i bash -p util-linux

# WARNING - CAN CAUSE IRREVERSIBLE DATA LOSS

set -ex

disk=$1

# Hardcoded identifiers
PART0=dd4a77ac-5cbb-465a-b51f-4a3bbcd525d8
PART1=ac7edfd6-d0ae-449c-90d1-80cf62b03a64

# Resize partitions
echo -e "size=128M,type=uefi,uuid=$PART0,bootable\nsize=+,type=linux,uuid=$PART1" | sfdisk --wipe always $disk

# Let the sync work
sleep 2

# Format partitions
sudo mkfs.vfat /dev/disk/by-partuuid/$PART0
sudo mkfs.ext4 /dev/disk/by-partuuid/$PART1


echo "$disk has been successfully partitioned!"
