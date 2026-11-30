{
  config,
  lib,
  modulesPath,
  ...
}:

{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
  ];

  boot.kernel.sysctl."net.ipv4.ip_forward" = 1;

  # Bootloader.
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.systemd-boot.enable = lib.mkForce true;

  boot.initrd.availableKernelModules = [
    "vmd"
    "xhci_pci"
    "thunderbolt"
    "nvme"
    "usb_storage"
    "usbhid"
    "sd_mod"
    "rtsx_pci_sdmmc"
  ];

  boot.initrd.kernelModules = [ ];
  boot.kernelModules = [
    "kvm-intel"
    "nvidia"
    "nvidia-modeset"
    "nvidia-uvm"
    "nvidia-drm"
  ];

  boot.extraModulePackages = [ ];
  boot.tmp.useTmpfs = true;

  boot.kernelParams = [
    "pcie_aspm=off"
    "button.lid_init_state=open"
    "video=efifb"
    "video=vesafb"
    "nvidia-drm.modeset=1"
  ];

  # fileSystems."/" = {
  #   device = "/dev/mapper/nixos_data_project";
  #   fsType = "ext4";
  # };

  fileSystems."/nix" = {
    device = "/dev/disk/by-label/tr_nix";
    fsType = "ext4";
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-label/tr_boot";
    fsType = "vfat";
    options = [
      "fmask=0077"
      "dmask=0077"
    ];
  };

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
}
