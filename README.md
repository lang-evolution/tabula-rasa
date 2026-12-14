# Tabula Rasa

The "clean slate" amnesiac nixos environment that starts fresh on every reboot.

It prevents "works on my machine" issues and document bloat, and provides enhanced security,
since sensitive information is stored in volatile memory (with the exception of cached nix packages)
and thus purged on shutdown.

* Base OS + editions for different devices
* Hyprland for window management
* Eww for the top bar widget
* Mako for notifications

## Organization

* `./shared.nix` - Generic configuration
* `./devices/...` - Device specific customization

## Usage

* Get a readonly lockable usb
* `lsblk` to identify the usb's device alias (like sda)
* `sudo ./bin/wipe-autopartition.sh /dev/sd?`
* `sudo ./bin/install-nixos.sh <device>` (From `./flake.nix` - `nixosConfigurations.<device>` )
