# Roblox development: Studio through Vinegar (Wine), Blender for models, Luau tooling
# for editing the game as files synced by Rojo, and Sober (Flatpak) to play.
# Only on hosts that game and have the full dev setup.
{
  lib,
  config,
  pkgs,
  ...
}:
let
  enable = config.games && config.nvim.complete;
in
{
  config = lib.mkIf enable {
    services.flatpak = {
      enable = true;
      # nix-flatpak ships flathub as the default remote
      packages = [ "org.vinegarhq.Sober" ];
    };

    environment.systemPackages = with pkgs; [
      # Roblox Studio under Wine
      vinegar
      # Modeling; the cached build has no CUDA (Cycles renders on CPU, EEVEE on GPU)
      blender

      # Files <-> Studio sync and Luau tooling
      rojo
      luau
      luau-lsp
      selene
      stylua
      wally
      lune
    ];
  };
}
