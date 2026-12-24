{
  pkgs,
  inputs,
  config,
  ...
}:
{
  environment.systemPackages =
    with pkgs;
    [
      inputs.agenix.packages.${pkgs.stdenv.hostPlatform.system}.default
      # Utils
      fd
      bat
      eza
      curl
      wget
      jq
      ripgrep
      bottom

      nix-output-monitor

      # ssl
      openssl

      # Compresion
      ouch

      # Utils
      gitui
      fastfetch
    ]
    ++ pkgs.lib.optionals (config.nvim.complete) [
      inputs.claude-code.packages.${pkgs.stdenv.hostPlatform.system}.default
      gh
      python3
      wrkflw
      dive
      wormhole-rs

      # simple web server
      dufs

      # cloudflare
      cloudflared
      # nodePackages.wrangler

      # Docker
      docker-compose
    ];
}
