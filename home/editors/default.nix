{
  config,
  inputs,
  lib,
  pkgs,
  mkTheme,
  ...
}:
let
  inherit (config) shell user gui;
in
{
  imports = [ ./zed ];

  home-manager.users.${user.username} = lib.mkIf user.enableHM (
    { ... }:
    {
      # Shadow nvim's .desktop instead of rebuilding neovim to drop it
      xdg.desktopEntries.nvim = lib.mkIf (pkgs.stdenv.hostPlatform.isLinux && config.nvim.enable && gui.enable) {
        name = "Neovim";
        exec = "nvim %F";
        noDisplay = true;
      };

      programs = {
        neovim = {
          defaultEditor = config.nvim.enable;
          vimdiffAlias = config.nvim.enable;
        };
        nixvim = {
          enable = config.nvim.enable;
          # nixvim follows our nixpkgs on purpose
          nixpkgs.source = inputs.nixpkgs;
        }
        // (import ../../tools/nvim/module.nix {
          cfg = config.nvim;
          inherit
            inputs
            pkgs
            lib
            gui
            user
            shell
            ;
        });
        helix = (
          import ./helix {
            inherit
              pkgs
              gui
              lib
              mkTheme
              ;
          }
        );
      };
    }
  );
}
