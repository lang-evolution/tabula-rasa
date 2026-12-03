# Display commands and exit immediatly if a command fails
set -ex

device_flake_dir=$1

# Hardcoded identifiers
PART0=dd4a77ac-5cbb-465a-b51f-4a3bbcd525d8
PART1=ac7edfd6-d0ae-449c-90d1-80cf62b03a64

umount -q /dev/disk/by-partuuid/$PART0 || echo
umount -q /dev/disk/by-partuuid/$PART1 || echo

tmp_dir=/tmp/`uuidgen`

(
  # Make unique tmp folder
  mkdir -p $tmp_dir
  cd $tmp_dir

  mount /dev/disk/by-partuuid/$PART1 $tmp_dir
  mkdir -p $tmp_dir/boot
  mount /dev/disk/by-partuuid/$PART0 $tmp_dir/boot
)

nixos-install --root $tmp_dir --flake $device_flake_dir#tabula-rasa
