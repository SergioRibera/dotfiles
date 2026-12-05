# Easy Anti-Cheat Linux v2 (Fortnite) only trusts boot chains and kernel modules signed
# by keys on Epic's well-known list. The `eac` specialisation boots openSUSE
# Tumbleweed's signed kernel + KMPs unmodified, with the NixOS initrd and userspace on
# top. Based on neoney/nixus (MIT): https://tangled.org/neoney.tngl.sh/nixus
#
# Off by default; enable with `eac.enable = true;`. Daily boot keeps Secure Boot off and
# its own kernel. To play: add the openSUSE CA to the firmware db (`sbctl enroll-keys
# --microsoft --custom` from Setup Mode, or the firmware's "append to db" with
# opensuse-ca.der), turn Secure Boot and IOMMU on, and pick the "eac" boot entry.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  sources = import ./sources.nix;
  misc = pkgs.callPackage ./misc.nix { inherit sources; };
  kernel = pkgs.callPackage ./kernel.nix {
    inherit sources;
    inherit (misc) opensuseCA;
    kmps = [
      "nvidia"
      "v4l2loopback"
    ];
    # Otherwise callPackage fills it from `pkgs.kernelPatches`.
    kernelPatches = [ ];
  };
  # The prebuilt kernel has no source tree: userspace tools built from it come from
  # the default kernel set instead.
  eacKernelPackages = (pkgs.linuxPackagesFor kernel).extend (
    _: _: {
      inherit (pkgs.linuxPackages) cpupower perf;
    }
  );

  esp = config.boot.loader.efi.efiSysMountPoint;
  sdboot = "${misc.opensuseSystemdBoot}/systemd-bootx64.efi";

  # bootctl installs nixpkgs' unsigned systemd-boot; swap in openSUSE's signed build
  # (same 262.2 release). Unsigned entries still boot while Secure Boot is off.
  # EFI/BOOT/BOOTX64.EFI keeps nixpkgs' build as an escape hatch from the firmware menu.
  installSignedSystemdBoot = pkgs.writeShellApplication {
    name = "install-opensuse-systemd-boot";
    runtimeInputs = with pkgs; [
      coreutils
      diffutils
      gnugrep
    ];
    text = ''
      dest=${esp}/EFI/systemd/systemd-bootx64.efi
      grep -qa 'LoaderInfo: systemd-boot' "$dest" 2>/dev/null || exit 0
      cmp -s ${sdboot} "$dest" && exit 0
      cp ${sdboot} "$dest.tmp"
      mv "$dest.tmp" "$dest"
      sync -f "$dest"
    '';
  };

  eacServiceLibs = with pkgs; [
    systemd
    stdenv.cc.cc.lib
  ];
in
{
  options.eac.enable = lib.mkEnableOption "the `eac` specialisation (openSUSE-signed kernel for Easy Anti-Cheat Linux v2)";

  config = lib.mkIf config.eac.enable {
    boot.loader.systemd-boot.extraInstallCommands = lib.getExe installSignedSystemdBoot;

    # sbctl enrolls regular files from keys/custom/db with `enroll-keys --custom`;
    # it skips symlinks, so the CA is copied.
    systemd.tmpfiles.rules = [
      "d /var/lib/sbctl/keys/custom/db 0700 root root -"
      "C+ /var/lib/sbctl/keys/custom/db/opensuse-secureboot-ca.der - - - - ${misc.opensuseCA}/opensuse-ca.der"
    ];
    environment.systemPackages = [ pkgs.sbctl ];

    specialisation.eac.configuration =
      { config, ... }:
      {
        system.nixos.tags = [ "eac" ];

        assertions = [
          {
            assertion = config.hardware.nvidia.package.version == sources.kmps.nvidia.version;
            message = "eac: nvidia userspace ${config.hardware.nvidia.package.version} != openSUSE KMP ${sources.kmps.nvidia.version}";
          }
        ];

        boot.kernelPackages = lib.mkForce eacKernelPackages;
        # Only openSUSE-signed modules load: nixpkgs' r8125/v4l2loopback/nvidia are dropped,
        # the KMPs provide nvidia + v4l2loopback and in-tree r8169 drives the RTL8125.
        boot.extraModulePackages = lib.mkForce [ ];
        boot.kernelPatches = lib.mkForce [ ];
        boot.blacklistedKernelModules = lib.mkForce [
          "amdgpu"
          "radeon"
        ];
        boot.kernelParams = [
          "lockdown=integrity"
          "iommu.passthrough=0"
          "amd_iommu=on"
          "module.sig_enforce=1"
          "sysctl.kernel.kexec_load_disabled=1"
        ];
        security.lsm = lib.mkBefore [ "lockdown" ];

        # Same 620.73.04 as the KMP; .open is never built (extraModulePackages is forced empty).
        hardware.nvidia.package = lib.mkForce eacKernelPackages.nvidiaPackages.production;

        systemd.tmpfiles.rules = [
          "d /usr/local/bin 0755 root root -"
          # Epic's installer writes its units and a sockets.target drop-in here and fails
          # if the directory is missing; the units declared below take precedence.
          "d /usr/lib/systemd/system/sockets.target.d 0755 root root -"
        ];

        programs.nix-ld = {
          enable = true;
          libraries = eacServiceLibs;
        };

        # NixOS does not read /usr/lib/systemd/system, where Epic's installer writes
        # these units; this is the unit text embedded in easyanticheat_eos_setup.
        systemd.sockets.easyanticheat_eos = {
          description = "Easy Anti-Cheat (Epic Online Services) - starts the anti-cheat service when a protected game launches";
          documentation = [ "https://easy.ac" ];
          wantedBy = [ "sockets.target" ];
          socketConfig.ListenSequentialPacket = "@easyanticheat_eos";
        };
        systemd.services.easyanticheat_eos = {
          description = "Easy Anti-Cheat (Epic Online Services)";
          documentation = [ "https://easy.ac" ];
          requires = [ "easyanticheat_eos.socket" ];
          startLimitIntervalSec = 10;
          startLimitBurst = 20;
          unitConfig.ConditionPathExists = "/usr/local/bin/easyanticheat_eos";
          environment = {
            EAC_MODE_SERVICE = "1";
            NIX_LD = "/run/current-system/sw/share/nix-ld/lib/ld.so";
            NIX_LD_LIBRARY_PATH = lib.makeLibraryPath eacServiceLibs;
          };
          serviceConfig = {
            ExecStart = "/usr/local/bin/easyanticheat_eos";
            Type = "notify";
            NotifyAccess = "main";
            NonBlocking = true;
            TimeoutStartSec = 10;
          };
        };
      };
  };
}
