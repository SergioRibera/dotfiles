{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
let
  inherit (config.user) username osVersion;
in
{
  imports = [
    ./secrets.nix
    ./boot.nix
    ./hardware.nix
    ./networks.nix
    ./options.nix
    ./performance.nix
    ./packages.nix
    ./programs.nix
    ./security.nix
    ./services.nix
    ./audio.nix
    ./blender.nix
  ];

  environment.sessionVariables = {
    NH_FLAKE = "/etc/nixos";
    EDITOR = "nvim";
    EDITOR_READONLY = "nvim -R";
    # SUDO_PROMPT = "  ";
  }
  // lib.optionalAttrs (config.gui.enable) {
    NIXOS_OZONE_WL = "1";
    ADW_DISABLE_PORTAL = "1";
    ELECTRON_OZONE_PLATFORM_HINT = "wayland";
    QT_QPA_PLATFORM = "wayland";
    QT_WAYLAND_DISABLE_WINDOWDECORATION = "1";
    EDITOR = "neovide --fork";
    # SUDO_PROMPT = " \033[5m \033[0mPassword for %u: ";
  };

  nixpkgs.config.allowUnfree = true;
  documentation = {
    nixos.enable = false;
    doc.enable = false;
  };
  nix = rec {
    # pin the registry to avoid downloading and evaling a new nixpkgs version every time
    registry = lib.mapAttrs (_: v: { flake = v; }) inputs;
    # set the path for channels compat
    nixPath = lib.mapAttrsToList (key: value: "${key}=${value.to.path}") config.nix.registry;

    settings = {
      warn-dirty = false;
      auto-optimise-store = true;
      builders-use-substitutes = true;
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      trusted-users = [
        "root"
        "@wheel"
      ];
      nix-path = nixPath;
      extra-substituters = [
        "https://nix-community.cachix.org"
        "https://cache.sergioribera.rs/main"
        "https://blender-dlss.cachix.org"
        "https://claude-code.cachix.org"
      ];
      extra-trusted-public-keys = [
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        "main:vFI3N1JP9edRFwBwdk9ebUKTIPWK9R1ECbkdA7Q593M="
        "blender-dlss.cachix.org-1:8ihF5ekCgU4K+5sgRfvM6qz/T4AcnrtV951oL9wXm0I="
        "claude-code.cachix.org-1:YeXf2aNu7UTX8Vwrze0za1WEDS+4DuI2kVeWEE4fsRk="
      ];
      # flake-registry = "/etc/nix/registry.json";

      # for direnv GC roots
      # keep-derivations = true;
      # keep-outputs = true;
    };
  };

  system.stateVersion = osVersion;

  time.timeZone = "America/La_Paz";
  i18n.defaultLocale = "en_US.UTF-8";
  console.useXkbConfig = true;

  environment.shellAliases = config.shell.aliases;
  services.getty.autologinUser = username;
}
