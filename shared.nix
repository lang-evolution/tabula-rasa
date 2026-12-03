(
  {
    config,
    pkgs,
    lib,
    system,
    ...
  }:
  {
    # TODO set this based on warnings
    # system.stateVersion = "26.05";
    
    # -------------------------- LOCALIZATION

    # Select internationalisation properties.
    i18n.defaultLocale = "en_US.UTF-8";
    services.automatic-timezoned.enable = true;

    
    # -------------------------- PACKAGES

    environment.systemPackages = with pkgs; [
      brightnessctl
      chromium
      cryptsetup
      eww
      ffmpeg_6
      file-roller
      firefox
      fuse3
      git
      helix
      htop
      hyprland
      hyprlauncher
      hyprpaper
      inetutils
      inotify-tools
      kitty
      mako
      nil
      p7zip
      pciutils
      python3
      rclone
      ripgrep
      sbctl
      thunar
      udev
      wget
      wl-clipboard
    ];


    # -------------------------- USER

    users.users.tabula-rasa = {
      createHome = true;
      isNormalUser = true;
      extraGroups = [
        "audio"
        "dfu_utils"
        "docker"
        "jackaudio"
        "lp"
        "networkmanager"
        "scanner"
        "video"
        "wheel"
        "wireshark"
      ];
      initialPassword = "blankslate";
    };



    # -------------------------- NIX

    nixpkgs.hostPlatform = lib.mkDefault system;

    nix.settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      substituters = [
        "https://cache.nixos.org/"
      ];
      trusted-public-keys = [
        "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPSg4ndgN7CFOA"
        "hydra.iohk.io:f/Ea+s+dFdK+Ko0PQ0MDT5iBDBuxc+MGUo8KctK7cPY"
      ];
    };

    virtualisation.docker.enable = true;



    # -------------------------- NETWORK

    networking = {
      hostName = "tabula-rasa";
      firewall = {
        allowedTCPPorts = [ ];
        checkReversePath = false;
        enable = true;
      };
      networkmanager.enable = true;
    };


    
    # -------------------------- PRINTING

    services.ipp-usb.enable = true;
    services.printing = {
      enable = true;
      drivers = with pkgs; [
        cups-filters
        cups-browsed
        hplip
      ];
      startWhenNeeded = false;
    };


    
    # -------------------------- SOUND

    # PipeWire is the modern sound server that works well on Wayland.
    security.rtkit.enable = true;

    services.xserver = {
      enable = true;
      displayManager.lightdm.enable = false;
      # Configure keymap in X11
      xkb = {
        layout = "us";
        variant = "";
      };
    };

    # --- XDG Portals ---
    # XDG portals are essential for Wayland applications to interact
    # with the desktop environment (e.g., file dialogs, screenshots).
    xdg.portal = {
      enable = true;
      wlr.enable = true; # Enable the wlroots-specific portal implementation
      # Add other portals as needed, e.g., for GTK or KDE.
      extraPortals = with pkgs; [
        xdg-desktop-portal-hyprland
      ];
    };

    # ------------------------------------ GPU Section

    # Enable OpenGL
    hardware = {
      openrazer.enable = true;
      sane.enable = true;
      graphics = {
        enable = true;
        enable32Bit = true;
      };
      nvidia = {
        modesetting.enable = true;
        open = true;
        nvidiaSettings = true;
        package = config.boot.kernelPackages.nvidiaPackages.beta;
      };
    };

    programs = {
      fuse.userAllowOther = true;
      ssh.startAgent = true;
      nix-ld.enable = true;
      nix-ld.libraries = with pkgs; [
        vulkan-tools
        vulkan-loader
        vulkan-validation-layers
        vulkan-headers
      ];
    };

    services.chrony.enable = true;

    services.greetd = {
      enable = true;
      settings = {
        # Configure the initial session for autologin
        default_session = {
          command = "${pkgs.hyprland}/bin/start-hyprland";
          user = "tabula-rasa";
        };
      };
    };

    # Sound
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      # Disable due to env var conflict: LD_LIBRARY_PATH
      # If you use JACK applications, you can also enable this:
      # jack.enable = true;
    };

    # Wayland-specific env vars
    environment.sessionVariables = {
      WLR_NO_HARDWARE_CURSORS = "1"; # fixes invisible cursor
      NIXOS_OZONE_WL = "1"; # Electron apps on Wayland
      GBM_BACKEND = "nvidia-drm";
      __GLX_VENDOR_LIBRARY_NAME = "nvidia";
      LIBVA_DRIVER_NAME = "nvidia";
    };

    # Fonts
    fonts = {
      packages = with pkgs; [
        nerd-fonts.fira-code
        fira-code-symbols
      ];
      fontDir.enable = true;
      fontconfig = {
        defaultFonts = {
          monospace = [ "FiraCode Nerd Font Mono" ];
        };
      };
    };

    # 1. Force the CPU into an efficient state
    powerManagement.cpuFreqGovernor = "powersave";
    # Load nvidia driver for Xorg and Wayland
    services.xserver.videoDrivers = [ "nvidia" ];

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

    hardware.bluetooth.enable = true;
    hardware.bluetooth.powerOnBoot = true;
    hardware.enableRedistributableFirmware = true; # Required for some USB chips

    services.blueman.enable = true;
  }
)
