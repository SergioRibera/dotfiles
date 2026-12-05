{
  pkgs,
  lib,
  config,
  ...
}:
{
  fonts = lib.mkIf (config.gui.enable || pkgs.stdenv.buildPlatform.isDarwin) {
    fontDir.enable = true;
    # DejaVu Sans ships monochrome emoji glyphs and won the fallback over Noto Color
    # Emoji, so terminals drew plain emoji; put the color font right after each default
    fontconfig.defaultFonts = lib.mkIf (!pkgs.stdenv.buildPlatform.isDarwin) {
      monospace = [
        "DejaVu Sans Mono"
        "Noto Color Emoji"
      ];
      sansSerif = [
        "DejaVu Sans"
        "Noto Color Emoji"
      ];
      serif = [
        "DejaVu Serif"
        "Noto Color Emoji"
      ];
    };
    packages = with pkgs; [
      # Default fonts
      dejavu_fonts
      gyre-fonts
      unifont

      noto-fonts
      noto-fonts-color-emoji
      noto-fonts-cjk-sans
      noto-fonts-lgc-plus

      nerd-fonts.caskaydia-mono
      nerd-fonts.fira-code
      nerd-fonts.ubuntu-mono
    ];
  };
}
