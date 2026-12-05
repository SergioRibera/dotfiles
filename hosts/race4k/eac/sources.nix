# Pinned openSUSE Tumbleweed packages, all signed by the openSUSE Secure Boot CA.
# KMPs must match the kernel release exactly, and the nvidia KMP must match
# `hardware.nvidia.package.version` (checked in ./default.nix).
#
# The live repo rotates fast and /history keeps ~4 weeks of snapshots, so the
# snapshot URL goes first and the live repo second; past that window the files
# only survive in the store / binary cache.
let
  snapshot = "20261203";
  mirrors = file: [
    "https://download.opensuse.org/history/${snapshot}/tumbleweed/repo/oss/x86_64/${file}"
    "https://download.opensuse.org/tumbleweed/repo/oss/x86_64/${file}"
  ];
in
{
  inherit snapshot;

  kernel = {
    version = "7.3.7";
    modDirVersion = "7.3.7-1-default";
    configFile = ./kernel-7.3.7-1-default.config;
    rpm = {
      urls = mirrors "kernel-default-7.3.7-1.1.x86_64.rpm";
      hash = "sha256-rzTrJPPTmngeekJbvsuPhP4r0C8mvjOgWnUcUka3lNA=";
    };
  };

  # Out-of-tree modules built and signed by openSUSE for exactly this kernel.
  kmps = {
    nvidia = {
      version = "620.73.04";
      urls = mirrors "nvidia-open-driver-G07-signed-kmp-default-620.73.04_k7.3.7_1-1.1.x86_64.rpm";
      hash = "sha256-BV9lH/jFVvfX0VczPna1WOUhK7E5opBrmJvVosz1y7Q=";
    };
    v4l2loopback = {
      version = "0.15.4";
      urls = mirrors "v4l2loopback-kmp-default-0.15.4_k7.3.7_1-2.23.x86_64.rpm";
      hash = "sha256-viTnJKP7Ln38G8IuW2YGXMGPzKlr1H1eXjso8q6hjLc=";
    };
  };

  systemd-boot = {
    version = "262.2";
    urls = mirrors "systemd-boot-262.2-1.1.x86_64.rpm";
    hash = "sha256-F6vccWNWIgQv2NtSSXL2o+eEGJynFUG05Ib+3+nmyU4=";
  };

  # Only used to extract the openSUSE Secure Boot CA certificate.
  shim = {
    urls = mirrors "shim-16.1-4.2.x86_64.rpm";
    hash = "sha256-MzjEV2ecSBuI6AcM5yF9ns49SjWQy0Sk51z9ogOBuVw=";
  };
}
