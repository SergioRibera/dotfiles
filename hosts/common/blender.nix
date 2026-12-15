# Blender 5.3 with CUDA, OptiX and DLSS viewport denoising, prebuilt in
# blender-dlss.cachix.org, and the stdio MCP server for its "MCP" extension
{
  lib,
  config,
  pkgs,
  inputs,
  ...
}:
{
  config = lib.mkIf (config.games && config.nvim.complete) {
    environment.systemPackages = [
      inputs.blender-cuda.packages.${pkgs.stdenv.hostPlatform.system}.blender_5_3
      # localhost:9876
      pkgs.blender-mcp
    ];
  };
}
