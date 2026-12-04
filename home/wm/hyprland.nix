{
  inputs,
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (config)
    user
    gui
    terminal
    wm
    ;
  isLinux = pkgs.stdenv.buildPlatform.isLinux;
  osd =
    cmd: plus: value:
    "dms ipc call ${cmd} ${if plus then "increment" else "decrement"} ${value}";
  dms-ipc = cmd: action: "dms ipc call ${cmd} ${if action == null then "toggle" else action}";
  mkRotation =
    r:
    if r == "left" then
      1
    else if r == "right" then
      3
    else if r == "inverted" then
      2
    else
      0;
in
{
  home-manager.users.${user.username} = lib.mkIf user.enableHM {
    wayland.windowManager.hyprland = lib.mkIf (isLinux && gui.enable) {
      enable = builtins.elem "hyprland" wm.actives;
      xwayland.enable = true;
      settings = {
        monitor = (
          builtins.map (
            o:
            "${o.name},${o.resolution.x}x${o.resolution.y}@${o.frequency},${o.position.x}x${o.position.y},${o.scale},transform,${mkRotation o.rotation}"
          ) wm.screens
        );
        workspace = (builtins.map (o: "${o.name},10") wm.screens);
        exec-once = [
          "dbus-update-activation-environment --all --systemd"
        ];
        env = [
          "XCURSOR_SIZE,24"
          "PATH,$HOME/.local/bin:$PATH"
        ];

        input = {
          kb_layout = "us";
          kb_variant = "altgr-intl";
          kb_model = "";
          kb_options = "";
          kb_rules = "";
          follow_mouse = true;
          numlock_by_default = true;
          scroll_method = "on_button_down";
          scroll_button = 274;
          touchpad = lib.mkIf gui.touchpad {
            natural_scroll = true;
            middle_button_emulation = true;
          };
          sensitivity = 0; # -1.0 - 1.0, 0 means no modification.
        };

        general = {
          # See https://wiki.hyprland.org/Configuring/Variables/ for more
          gaps_in = 3;
          gaps_out = 5;
          border_size = 0;
          layout = "dwindle";
        };

        misc = {
          disable_hyprland_logo = true;
          animate_manual_resizes = true;
          animate_mouse_windowdragging = true;
        };

        decoration = {
          # See https://wiki.hyprland.org/Configuring/Variables/ for more
          rounding = 5;
          drop_shadow = false;
          blur = {
            size = 10;
            passes = 2;
            noise = 0.0150;
          };
        };

        animations = {
          enabled = true;
          # Some default animations, see https://wiki.hyprland.org/Configuring/Animations/ for more
          bezier = "myBezier, 0.05, 0.9, 0.1, 1.05";
          animation = [
            "windows, 1, 7, myBezier"
            "windowsOut, 1, 7, default, popin 80%"
            "border, 1, 10, default"
            "borderangle, 1, 8, default"
            "fade, 1, 7, default"
            "workspaces, 1, 6, default"
          ];
        };

        plugin = {
          overview = {
            showEmptyWorkspace = true;
          };
        };

        windowrule = [
          #
          # Implementation
          #
          "float,zoom"

          "float,thunar"
          "float,dolphin"
          "float,sirula"

          #
          # Sbbw
          #
          # "float,^*sbbw*$"
          # "pin,^*sbbw*$"
          # "noblur,^*sbbw*$"
          # "noanim,^*sbbw*$"
          # "nofocus,^*sbbw*$"
          # "noshadow,^*sbbw*$"
          # "noborder,^*sbbw*$"
          #
          # Screen Share
          #
          "opacity 0.0 override 0.0 override,class:^(xwaylandvideobridge)$"
          "noanim,class:^(xwaylandvideobridge)$"
          "nofocus,class:^(xwaylandvideobridge)$"
          "noinitialfocus,class:^(xwaylandvideobridge)$"
          "noblur,class:^(google-chrome)$"
        ];

        dwindle = {
          # See https://wiki.hyprland.org/Configuring/Dwindle-Layout/ for more
          pseudotile = true; # master switch for pseudotiling. Enabling is bound to mainMod + P in the keybinds section below
          preserve_split = true; # you probably want this
        };

        master = {
          # See https://wiki.hyprland.org/Configuring/Master-Layout/ for more
          new_is_master = true;
        };

        gestures = {
          # See https://wiki.hyprland.org/Configuring/Variables/ for more
          workspace_swipe = true;
        };

        # Example binds, see https://wiki.hyprland.org/Configuring/Binds/ for more
        # l -> locked, will also work when an input inhibitor (e.g. a lockscreen) is active.
        # r -> release, will trigger on release of a key.
        # e -> repeat, will repeat when held.
        # n -> non-consuming, key/mouse events will be passed to the active window in addition to triggering the dispatcher.
        # m -> mouse, see below
        # t -> transparent, cannot be shadowed by other binds.
        # i -> ignore mods, will ignore modifiers.
        bindel = [
          #
          # Volume keybinds
          #
          ",XF86AudioRaiseVolume,exec,${osd "audio" true}"
          ",XF86AudioLowerVolume,exec,${osd "audio" false}"
          #
          # Brightness keys
          #
          ",XF86MonBrightnessUp,exec,${osd "brightness" true}"
          ",XF86MonBrightnessDown,exec,${osd "brightness" false}"
        ];

        # Move/resize windows with mainMod + LMB/RMB and dragging
        bindm = [
          "SUPER,mouse:272,movewindow"
          "SUPER,mouse:273,resizewindow"
        ];

        bind = [
          #
          # WM Keybinds
          #
          "SUPER,F,togglefloating,"
          "SUPER_SHIFT,F,fullscreen,"
          "SUPER,T,pseudo,"
          "SUPER,W,killactive,"
          #
          # DMS
          #
          "SUPER,Tab,exec,${dms-ipc "spotlight"}"
          "SUPER,P,exec,${dms-ipc "powermenu"}"
          "SUPER,V,exec,${dms-ipc "clipboard"}"
          "SUPER,N,exec,${dms-ipc "notepad"}"
          "SUPER,C,exec,dms color pick -a"
          "SUPER,I,exec,${dms-ipc "settings" "focusOrToggle"}"
          "SUPER_ALT,L,exec,${dms-ipc "lock" "lock"}"
          #
          # Custom Exec Keybinds
          #
          "SUPER,Return,exec,${lib.concatStringsSep " " (terminal.command ++ terminal.shell)}"
          "SUPER_SHIFT,Return,exec,${lib.concatStringsSep " " (terminal.command ++ terminal.privShell)}"

          "SUPER,E,exec,nautilus"
          "SUPER,S,exec,${inputs.sss.packages.${pkgs.stdenv.hostPlatform.system}.default}/bin/sss --area -o raw | wl-copy"
          "SUPER_SHIFT,S,exec,${inputs.sss.packages.${pkgs.stdenv.hostPlatform.system}.default}/bin/sss --area -o \"$HOME/Pictures/Screenshot/$(date '+%Y-%m-%d-%H%M%S')_sss.png\""
          "SUPER,ALT_S,exec,hyprshot --clipboard-only -m region"
          "SUPER_SHIFT,ALT_S,exec,hyprshot -m region -o ~/Pictures/Screenshot"

          "SUPER,C,exec,dms color pick -a"
          "SUPER,Period,exec,simplemoji --show-recent --recent-type mixed -t medium-light -soc 'wl-copy'"
          #
          # Windows Navigations
          #
          "SUPER,H,movefocus,l"
          "SUPER,L,movefocus,r"
          "SUPER,K,movefocus,u"
          "SUPER,J,movefocus,d"
          "SUPER_SHIFT,H,movewindow,l"
          "SUPER_SHIFT,L,movewindow,r"
          "SUPER_SHIFT,K,movewindow,u"
          "SUPER_SHIFT,J,movewindow,d"
          #
          # Workspace Navigations
          #
          "SUPER,1,workspace,1"
          "SUPER,2,workspace,2"
          "SUPER,3,workspace,3"
          "SUPER,4,workspace,4"
          "SUPER,5,workspace,5"
          "SUPER,6,workspace,6"
          "SUPER,7,workspace,7"
          "SUPER,8,workspace,8"
          "SUPER,9,workspace,9"
          "SUPER,0,workspace,10"

          "SUPER_SHIFT,1,movetoworkspacesilent,1"
          "SUPER_SHIFT,2,movetoworkspacesilent,2"
          "SUPER_SHIFT,3,movetoworkspacesilent,3"
          "SUPER_SHIFT,4,movetoworkspacesilent,4"
          "SUPER_SHIFT,5,movetoworkspacesilent,5"
          "SUPER_SHIFT,6,movetoworkspacesilent,6"
          "SUPER_SHIFT,7,movetoworkspacesilent,7"
          "SUPER_SHIFT,8,movetoworkspacesilent,8"
          "SUPER_SHIFT,9,movetoworkspacesilent,9"
          "SUPER_SHIFT,0,movetoworkspacesilent,10"

          ",XF86AudioMute,exec,${osd "audio" "mute"}"
          ",XF86AudioMicMute,exec,${osd "audio" "micmute"}"
        ];
      };
    };
  };
}
