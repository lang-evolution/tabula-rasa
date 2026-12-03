(
  {
    config,
    pkgs,
    lib,
    system,
    ...
  }:
  {
    system.stateVersion = "27.05";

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

    # -------------------------- FILESYSTEMS

    fileSystems."/" = {
      device = "none";
      fsType = "tmpfs";
      options = [
        "size=3G"
        "mode=755"
      ]; # mode=755 so only root can write to those files
    };

    fileSystems."/home/tabula-rasa" = {
      device = "none";
      fsType = "tmpfs"; # Can be stored on normal drive or on tmpfs as well
      options = [
        "size=4G"
        "mode=777"
      ];
    };

    fileSystems."/nix" = {
      device = "/dev/disk/by-partuuid/ac7edfd6-d0ae-449c-90d1-80cf62b03a64";
      fsType = "nilfs2";
    };

    fileSystems."/boot" = {
      device = "/dev/disk/by-partuuid/dd4a77ac-5cbb-465a-b51f-4a3bbcd525d8";
      fsType = "vfat";
      options = [
        "fmask=0077"
        "dmask=0077"
      ];
    };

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
      # hostName = "85bc0dbb-e7c5-4634-92a2-c1d39936a41d";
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
      config.common = {
        default = [ "gtk" ];
      };
    };

    # Enable OpenGL
    hardware = {
      openrazer.enable = true;
      sane.enable = true;
      graphics = {
        enable = true;
        enable32Bit = true;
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
          user = "tab";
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

    boot.kernel.sysctl."net.ipv4.ip_forward" = 1;

    services.blueman.enable = true;
  }
)
