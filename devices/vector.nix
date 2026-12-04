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

  hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;

  # FINDME
  # # Gpu drivers
  # hardware.nvidia = {
  #   modesetting.enable = true;
  #   open = true;
  #   nvidiaSettings = true;
  #   package = config.boot.kernelPackages.nvidiaPackages.beta;
  # };

  # 1. Force the CPU into an efficient state
  powerManagement.cpuFreqGovernor = "powersave";
  # Load nvidia driver for Xorg and Wayland
  # FINDME
  # services.xserver.videoDrivers = [ "nvidia" ];

  # hardware.bluetooth.enable = true;
  # hardware.bluetooth.powerOnBoot = true;

  # Wayland-specific env vars
  environment.sessionVariables = {
    GBM_BACKEND = "nvidia-drm";
    __GLX_VENDOR_LIBRARY_NAME = "nvidia";
    LIBVA_DRIVER_NAME = "nvidia";
  };

  # Settings to reduce fan noise ----------------------------

  # 2. Aggressively clamp the hardware performance via TLP
  services.tlp = {
    enable = true;
    settings = {
      # Prevent the Intel CPU from aggressively boosting clocks
      INTEL_GPU_MIN_FREQ_ON_AC = 300;
      INTEL_GPU_MAX_FREQ_ON_AC = 800;

      # Limit the maximum scale of CPU performance to 70%
      # This kills heat spikes completely, keeping fans silent
      CPU_MAX_PERF_ON_AC = 70;
      CPU_MAX_PERF_ON_BAT = 60;

      # Tell Intel's hardware to prioritize quiet/cool operation over performance
      CPU_ENERGY_PERF_POLICY_ON_AC = "power";
      CPU_ENERGY_PERF_POLICY_ON_BAT = "power";
    };
  };
}
