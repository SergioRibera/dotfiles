{
  inputs,
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (config) gui user wm;
  niriEnabled = (builtins.elem "niri" wm.actives);

  wallpapers = "Pictures/Wallpapers";

  myPluginsSrc = pkgs.fetchFromGitHub {
    owner = "SergioRibera";
    repo = "my-dms-plugins";
    rev = "53be2300b2e8eba09b3800e057ce973ff0504d6d";
    sha256 = "sha256-M+1m+5E+vsRMTFOWtJ+vNxJ4K28D/iCNYe5RSe9arQk=";
  };
  pluginFromRepo =
    name:
    pkgs.runCommandLocal "dms-plugin-${name}" { } ''
      cp -r ${myPluginsSrc}/${name} $out
    '';
in
{
  systemd.user.services.niri-flake-polkit.enable = !(gui.enable && niriEnabled);

  environment.sessionVariables = {
    QT_QPA_PLATFORMTHEME = "gtk3";
    QT_QPA_PLATFORMTHEME_QT6 = "gtk3";
  };

  home-manager.users.${user.username} = lib.mkIf (user.enableHM) (
    { config, lib, ... }:
    {
      imports = [
        inputs.dms.homeModules.dank-material-shell
      ]
      ++ lib.optionals niriEnabled [
        inputs.dms.homeModules.niri
      ];

      # A path that outlives updates of the input; DMS remembers it
      home.file.${wallpapers}.source = inputs.wallpapers;

      # Only a starting point: DMS owns the file from then on. To keep a change
      # for new machines, copy it back over ./settings.json
      home.activation.seedDmsSettings = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        TARGET=${config.home.homeDirectory}/.config/DankMaterialShell/settings.json
        if [ ! -e "$TARGET" ]; then
          run install -Dm644 ${./settings.json} "$TARGET"
        fi
      '';

      # DMS keeps the wallpaper and its folder in its state, not in the settings
      home.activation.dmsWallpapers = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
        for STATE in \
          ${config.home.homeDirectory}/.local/state/DankMaterialShell/session.json \
          ${config.home.homeDirectory}/.cache/DankMaterialShell/cache.json
        do
          if [ -e "$STATE" ] && grep -q '/nix/store/[^/"]*-source' "$STATE"; then
            run sed -i 's#/nix/store/[^/"]*-source#${config.home.homeDirectory}/${wallpapers}#g' "$STATE"
          fi
        done
      '';

      programs.dank-material-shell = {
        enable = gui.enable;

        enableSystemMonitoring = false;
        enableVPN = true;
        enableDynamicTheming = true;
        enableAudioWavelength = true;
        enableCalendarEvents = true;

        niri.includes.enable = false;

        plugins = {
          DockerManager = {
            src = pkgs.fetchFromGitHub {
              owner = "LuckShiba";
              repo = "DmsDockerManager";
              rev = "v1.4.0";
              sha256 = "sha256-6S78NAbcrHifUe+UMtHS9+dyR/eE/SCs0R6H0oeaERo=";
            };
          };
          Ansync.src = pluginFromRepo "Ansync";
          BluetoothBatteryBadges.src = pluginFromRepo "BluetoothBatteryBadges";
          DankFerricast.src = pluginFromRepo "DankFerricast";
        };
      };
    }
  );
}
