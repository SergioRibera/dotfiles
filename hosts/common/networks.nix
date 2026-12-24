{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
{
  networking = {
    useDHCP = lib.mkForce false;
    networkmanager = {
      enable = true;
      dns = "systemd-resolved";
      connectionConfig = {
        "ipv4.ignore-auto-dns" = true;
        "ipv6.ignore-auto-dns" = true;
      };
      unmanaged = [
        "lo"
        "docker0"
        "virbr0"
      ];
      wifi = {
        backend = "wpa_supplicant";
        powersave = false;
      };
    };
    # wireless.iwd = {
    #   enable = true;
    #   settings = {
    #     General.AddressRandomization = "once";
    #     General.AddressRandomizationRange = "full";
    #     WiFiDisplayR2.WFDSubelements = "000600111c4400c8";
    #   };
    # };
    # mdns + miracast (rtsp signaling + wfd p2p)
    firewall.allowedUDPPorts = [ 5353 7236 ];
    firewall.allowedTCPPorts = [ 7236 7250 ];
  };

  services.resolved.enable = true;

  # Mesh VPN on every installed device; flake-modules/isos.nix turns it off for images
  services.acequia = {
    enable = lib.mkDefault true;
    # The app only where there is a desktop
    package = lib.mkIf (
      !config.gui.enable
    ) inputs.acequia.packages.${pkgs.stdenv.hostPlatform.system}.acequia-node;
  };

  services.cloudflared = {
    enable = config.server-network;
    tunnels = {
      "0c3f67a9-326d-4318-8dcb-865ece218b2f" = {
        credentialsFile = config.age.secrets.cftun01.path;
        default = "http_status:404";
      };
    };
  };
  services.openssh.settings.Macs = [
    "hmac-sha2-512-etm@openssh.com"
    "hmac-sha2-256-etm@openssh.com"
    "umac-128-etm@openssh.com"
    "hmac-sha2-256"
  ];
}
