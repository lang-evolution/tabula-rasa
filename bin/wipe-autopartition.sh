#! /usr/bin/env nix-shell
#! nix-shell -i bash -p util-linux

# WARNING - CAN CAUSE IRREVERSIBLE DATA LOSS

set -ex

disk=$1

p0=`uuidgen`

# Resize partitions
echo -e "size=128M,type=uefi,uuid=$p0,bootable\nsize=+,type=linux,name=tr_start" | sfdisk --wipe always $disk

# echo -e 'size=10M, type=L\n size=10M, type=L\n size=+\n' | sfdisk $disk
# sudo mkfs.vfat 

echo uuid $p0
