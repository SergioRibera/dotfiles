{
  config,
  pkgs,
  inputs,
  ...
}:
{
  imports = [
    ./hardware-configuration.nix
  ];

  services.ansync = {
    enable = true;
    user = config.user.username;
    package = inputs.ansync.packages.${pkgs.stdenv.hostPlatform.system}.default;
  };
  # Prioritize performance over efficiency
  powerManagement.cpuFreqGovernor = "performance";

  ia = {
    enable = true;
    service = true;
  };
  games = true;
  server-network = true;
  git.enable = true;
  sshKeys = true;
  audio = true;
  bluetooth = true;
  gui = {
    enable = true;
    touchpad = true;
  };

  nvim = {
    enable = true;
    neovide = true;
    complete = true;
  };

  terminal = {
    name = "alacritty";
    command = [
      "alacritty"
      "-e"
    ];
  };
  shell = {
    name = "nushell";
    command = [ "nu" ];
    privSession = [
      "nu"
      "--no-history"
    ];
  };

  user = {
    enableHM = true;
    browser = "firefox";
    groups = [
      "wheel"
      "video"
      "audio"
      "docker"
      "libvirtd"
      "networkmanager"
      "adbusers"
      "input"
      "dialout"
      "wpa_supplicant"
    ];
  };

  services.xserver.videoDrivers = pkgs.lib.optionals (
    pkgs.stdenv.buildPlatform.isLinux && config.gui.enable
  ) [ "nvidia" ];

  # Ethernet
  boot.extraModulePackages = with config.boot.kernelPackages; [ r8125 ];
  boot.blacklistedKernelModules = [
    "r8169"
    "amdgpu"
    "radeon"
  ];

  environment = {
    systemPackages = with pkgs; [
      libva-utils
      vulkan-tools
    ];
    variables = {
      # NVD_BACKEND = "direct";
      LIBVA_DRIVER_NAME = "nvidia";
    };
  };
  boot = {
    initrd.kernelModules = [ "nvidia" ];
    kernelParams = [
      "rcutree.gp_init_delay=1"
      "mt7925e.disable_aspm=1"
      "nvidia_drm.modeset=1"
      "nvidia_drm.fbdev=1"
      "module_blacklist=amdgpu,radeon"
      "pcie_aspm=off"
      # EAC Linux v2 boot requirements (checked on the cmdline)
      "lockdown=integrity"
      "sysctl.kernel.kexec_load_disabled=1"
      "iommu.passthrough=0"
    ];
    kernelPatches = [
      {
        name = "mt7925-bt-slpprot-fix";
        patch = ./mt7925-bt-slpprot.patch;
      }
      {
        # nixpkgs kernels ship without the lockdown LSM.
        # MODULE_SIG stays off: lockdown would otherwise reject the unsigned nvidia/r8125 modules.
        name = "lockdown-lsm";
        patch = null;
        structuredExtraConfig = with pkgs.lib.kernel; {
          SECURITY_LOCKDOWN_LSM = yes;
          SECURITY_LOCKDOWN_LSM_EARLY = yes;
        };
      }
    ];
  };
  security.lsm = pkgs.lib.mkBefore [ "lockdown" ];
  hardware = {
    nvidia-container-toolkit.enable = true;
    nvidia = {
      modesetting.enable = true;
      nvidiaPersistenced = false;
      powerManagement = {
        enable = true;
        finegrained = false;
      };
      forceFullCompositionPipeline = false;
      # Open modules are required for EAC v2 (only signed nvidia build is open).
      # 595.71.05 open had GSP RPC failures (rpcSendMessage 0x0000000f /
      # API_GPU_ATTACHED_SANITY_CHECK) → compositor freeze; retrying on 620.
      open = true;
      package = config.boot.kernelPackages.nvidiaPackages.production;
    };
    graphics = {
      enable = true;
      enable32Bit = true;
      extraPackages = with pkgs; [
        nvidia-vaapi-driver
        libva
        vulkan-loader
        vulkan-validation-layers
      ];
      extraPackages32 = with pkgs.pkgsi686Linux; [
        libva
      ];
    };
  };

  wm.actives = [
    "niri"
  ];
  wm.screens =
    let
      height = 1080;
    in
    [
      {
        name = "DP-2";
        rotation = "left";
      }
      {
        name = "DP-1";
        position.x = height;
      }
      {
        name = "DP-3";
        position = {
          x = height;
          y = height;
        };
      }
      {
        name = "HDMI-A-1";
        position.x = 3000;
        rotation = "right";
      }
    ];
}
