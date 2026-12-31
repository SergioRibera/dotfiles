{
  lib,
  config,
  pkgs,
  ...
}:
let
  inherit (config)
    games
    shell
    user
    gui
    age
    ;
  inherit (age) secrets;
  inherit (pkgs.stdenv.buildPlatform) isLinux;
in
{
  programs = {
    fish.enable = shell.name == "fish";
    dconf.enable = (isLinux && gui.enable);
    virt-manager.enable = (isLinux && gui.enable);
    xwayland.enable = (isLinux && gui.enable);
    appimage = {
      enable = (isLinux && gui.enable);
      # The kernel hands every AppImage to appimage-run, so they open by themselves
      binfmt = (isLinux && gui.enable);
      # Proton (Epic launcher AppImage) dlopens the host gnutls for Windows TLS
      # (schannel); without it every HTTPS call from the game fails with curl 35
      package = pkgs.appimage-run.override {
        extraPkgs = pkgs: [ pkgs.gnutls ];
      };
    };
    nh = lib.mkIf user.enableHM {
      enable = true;
      flake = "/etc/nixos";
    };
    direnv = lib.mkIf user.enableHM {
      enable = true;
      silent = true;
      nix-direnv.enable = true;
      loadInNixShell = true;
    };
    ssh = lib.mkIf (secrets ? github) {
      extraConfig = ''
        AddKeysToAgent yes
        Host github.com
            IdentityFile ${secrets.github.path}
        Host gitlab.com
            IdentityFile ${secrets.github.path}
      '';
    };
    steam = {
      enable = games;
      gamescopeSession.enable = games;
    };
    gamemode.enable = games;
    sendling = lib.mkIf (isLinux && gui.enable) {
      enable = true;
      openFirewall = true;
      # The receiver port fixed in Sendling's settings
      port = 7251;
    };
    # The broker and the MCP bridge to what the installed apps can do
    app-actions.enable = isLinux && gui.enable;
    ferricast = lib.mkIf (isLinux && gui.enable) {
      enable = true;
      openFirewall = true;
      miracast.capabilities = true;
    };
  };
}
