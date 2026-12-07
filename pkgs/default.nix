final: prev: {
  # Nvim Extra Plugins
  nvim-codeshot = prev.callPackage ./nvim/codeshot.nix { };

  # Utils
  simple-commits = prev.callPackage ./simple-commits { };
  simplemoji = prev.callPackage ./simplemoji { };
  blender-mcp = prev.callPackage ./blender-mcp { };

  firefoxAddons = prev.callPackage ./firefox-addons { };

  # Real overlay
  openldap = prev.openldap.overrideAttrs (old: {
    doCheck = !prev.stdenv.hostPlatform.isi686;
  });
}
