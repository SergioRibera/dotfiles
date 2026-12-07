# Roblox development: Studio through Vinegar (Wine), Blender for models, Luau tooling
# for editing the game as files synced by Rojo, and Sober (Flatpak) to play.
# Only on hosts that game and have the full dev setup.
{
  lib,
  config,
  pkgs,
  inputs,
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
      # Modeling: Blender 5.3 with CUDA, OptiX and DLSS viewport denoising,
      # prebuilt in blender-dlss.cachix.org
      inputs.blender-cuda.packages.${pkgs.stdenv.hostPlatform.system}.blender_5_3
      # stdio MCP server for the Blender "MCP" extension (localhost:9876)
      blender-mcp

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
