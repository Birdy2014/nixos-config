{
  config,
  osConfig,
  lib,
  pkgs,
  ...
}:

{
  config = lib.mkIf osConfig.my.desktop.enable {
    wayland.windowManager.niri =
      let
        terminal = "foot";
        color-focused-background = config.my.theme.accent-background;
        color-focused-inactive = config.my.theme.background-primary;
        color-background-dark = config.my.theme.background-tertiary;
        color-urgent = config.my.theme.error;
        color-red = config.my.theme.red;
      in
      {
        enable = true;

        settings = {
          input = {
            focus-follows-mouse._props.max-scroll-amount = "10%";

            keyboard.xkb = {
              layout = "de";
              model = "pc101";
              options = "caps:escape";
              variant = "nodeadkeys";
            };

            touchpad = {
              tap = { };
              dwt = { };
            };
          };

          output = {
            _args = [ "PNP(AOC) U34G2G4R3 0x00001553" ];
            mode = "3440x1440@120.0";
            layout.default-column-width.proportion = 1. / 3.;
          };

          cursor.hide-after-inactive-ms = 5000;

          prefer-no-csd = { };

          overview = {
            backdrop-color = color-background-dark;
            workspace-shadow.off = { };
          };

          hotkey-overlay.skip-at-startup = { };

          screenshot-path = "${config.xdg.userDirs.pictures}/screenshots/%Y-%m-%d_%H-%M-%S.png";

          layout = {
            gaps = 10;

            focus-ring = {
              on = { };
              width = 4;
              active-color = color-focused-background;
              urgent-color = color-urgent;
            };

            tab-indicator = {
              on = { };
              active-color = color-focused-background;
              inactive-color = color-focused-inactive;
              position = "top";
              width = 8.0;
              hide-when-single-tab = { };
              place-within-column = { };
            };

            preset-column-widths._children = map (proportion: { inherit proportion; }) [
              (1. / 4.)
              (1. / 3.)
              (1. / 2.)
              (2. / 3.)
              (3. / 4.)
            ];

            default-column-width.proportion = 1. / 2.;

            struts.right = 8;

            # wallpaper is moved to backdrop by layer-rule
            background-color = "transparent";
          };

          environment = {
            _JAVA_AWT_WM_NONREPARENTING = "1";
            QT_WAYLAND_DISABLE_WINDOWDECORATION = "1";
          };

          switch-events.lid-close.spawn = [
            "${pkgs.swaylock}/bin/swaylock"
            "-f"
          ];

          gestures.hot-corners.off = { };

          _children =
            map (n: {
              workspace = {
                _args = [ "0${toString n}" ];
                open-on-output = lib.mkIf (
                  osConfig.my.desktop.screens.primary != null
                ) osConfig.my.desktop.screens.primary;
              };
            }) (lib.range 1 6)
            ++ map (rule: { window-rule = rule; }) [
              {
                clip-to-geometry = true;
                shadow = {
                  softness = 20;
                  spread = 5;
                };
              }
              {
                match._props.is-window-cast-target = true;
                shadow.color = color-red;
              }
              {
                match._props.app-id = "^thunderbird$";
                open-on-workspace = "05";
                open-maximized = true;
                open-focused = false;
              }
              {
                match._props = {
                  app-id = "^thunderbird$";
                  title = "^Verfassen: ";
                };
                open-maximized = false;
                default-column-width.proportion = 0.5;
                open-focused = true;
              }
              {
                match._props.app-id = "^vesktop$";
                open-on-workspace = "05";
                default-column-width.proportion = 1. / 2.;
                open-focused = false;
              }
              {
                match._props.app-id = "^element-desktop$";
                open-on-workspace = "05";
                default-column-width.proportion = 1. / 2.;
                open-focused = false;
              }
              {
                # x11 class
                match._props.app-id = "^steam$";
                open-on-workspace = "06";
                open-maximized = true;
              }
              {
                match._props.app-id = "^xdg-desktop-portal-gtk$";
                open-floating = true;
              }
              {
                match._props.app-id = "^org.kde.kdeconnect.handler$";
                open-floating = true;
              }
              {
                match._props.app-id = "^zoom$";
                open-floating = true;
              }
              {
                match._props.app-id = "^mpv$";
                open-floating = true;
              }
            ]
            ++ map (rule: { layer-rule = rule; }) [
              {
                match._props.namespace = "^awww-daemon$";
                place-within-backdrop = true;
              }
            ];

          binds =
            lib.mapAttrs
              (
                _: bind:
                bind
                // {
                  _props = (bind._props or { }) // {
                    allow-inhibiting = false;
                  };
                }
              )
              {
                # Moving Windows
                "Mod+H".focus-column-left = { };
                "Mod+J".focus-window-down = { };
                "Mod+K".focus-window-up = { };
                "Mod+L".focus-column-right = { };
                "Mod+Shift+H".move-column-left = { };
                "Mod+Shift+J".move-window-down = { };
                "Mod+Shift+K".move-window-up = { };
                "Mod+Shift+L".move-column-right = { };

                "Mod+Tab".focus-workspace-previous = { };

                "Mod+WheelScrollDown" = {
                  _props.cooldown-ms = 150;
                  focus-column-right = { };
                };
                "Mod+WheelScrollUp" = {
                  _props.cooldown-ms = 150;
                  focus-column-left = { };
                };
                "Mod+Shift+WheelScrollDown" = {
                  _props.cooldown-ms = 150;
                  move-column-right = { };
                };
                "Mod+Shift+WheelScrollUp" = {
                  _props.cooldown-ms = 150;
                  move-column-left = { };
                };

                # Start Applications
                "Mod+Q".close-window = { };
                "Mod+Return".spawn = [ terminal ];
                "Mod+D".spawn = [
                  "rofi"
                  "-show"
                  "combi"
                  "-terminal"
                  terminal
                  "-run-command"
                  "niri msg action spawn -- {cmd}"
                  "-run-shell-command"
                  "niri msg action spawn -- {terminal} {cmd}"
                ];
                "Mod+Ctrl+W".spawn = [ "firefox" ];
                "Mod+Ctrl+Y".spawn = [
                  "firefox"
                  "-p"
                  "persistent"
                ];
                "Mod+Ctrl+N".spawn = [
                  terminal
                  "${pkgs.lf}/bin/lf"
                ];
                "Mod+Ctrl+E".spawn = [
                  "neovide"
                  "--grid"
                  "140x60"
                ];
                "Print".screenshot-screen = [ ];
                "Shift+Print".screenshot = [ ];
                "Ctrl+Print".screenshot-window = [ ];

                # layout
                "Mod+W".toggle-column-tabbed-display = { };
                "Mod+odiaeresis".consume-or-expel-window-left = { };
                "Mod+adiaeresis".consume-or-expel-window-right = { };
                "Mod+Ctrl+H".switch-preset-column-width-back = { };
                "Mod+Ctrl+L".switch-preset-column-width = { };
                "Mod+R".expand-column-to-available-width = { };
                "Mod+Ctrl+K".set-window-height = "-5%";
                "Mod+Ctrl+J".set-window-height = "+5%";
                "Mod+C".center-column = { };
                "Mod+Shift+F".fullscreen-window = { };
                "Mod+F".maximize-column = { };
                "Mod+Space".switch-focus-between-floating-and-tiling = { };
                "Mod+Shift+Space".toggle-window-floating = { };
                "Mod+Shift+tab".toggle-overview = { };

                # workspaces
                "Mod+I".focus-workspace-up = { };
                "Mod+U".focus-workspace-down = { };
                "Mod+Shift+I".move-column-to-workspace-up = { };
                "Mod+Shift+U".move-column-to-workspace-down = { };
                "Mod+1".focus-workspace = 1;
                "Mod+2".focus-workspace = 2;
                "Mod+3".focus-workspace = 3;
                "Mod+4".focus-workspace = 4;
                "Mod+5".focus-workspace = 5;
                "Mod+6".focus-workspace = 6;
                "Mod+7".focus-workspace = 7;
                "Mod+8".focus-workspace = 8;
                "Mod+9".focus-workspace = 9;
                "Mod+0".focus-workspace = 10;
                # FIXME: Replace with `..action = move-column-to-workspace 1`... when https://github.com/sodiboo/niri-flake/pull/1078 is merged
                "Mod+Shift+1".move-column-to-workspace = 1;
                "Mod+Shift+2".move-column-to-workspace = 2;
                "Mod+Shift+3".move-column-to-workspace = 3;
                "Mod+Shift+4".move-column-to-workspace = 4;
                "Mod+Shift+5".move-column-to-workspace = 5;
                "Mod+Shift+6".move-column-to-workspace = 6;
                "Mod+Shift+7".move-column-to-workspace = 7;
                "Mod+Shift+8".move-column-to-workspace = 8;
                "Mod+Shift+9".move-column-to-workspace = 9;
                "Mod+Shift+0".move-column-to-workspace = 10;

                # monitors
                "Mod+Comma".focus-monitor-left = { };
                "Mod+Period".focus-monitor-right = { };
                "Mod+Shift+Comma".move-column-to-monitor-left = { };
                "Mod+Shift+Period".move-column-to-monitor-right = { };

                # System
                "Mod+Ctrl+Alt+Q".quit = { };
                "Mod+Ctrl+Alt+L".spawn-sh =
                  "systemctl --user --quiet start swayidle.service && pkill -SIGRTMIN+10 waybar && loginctl lock-session";
                "Mod+Ctrl+Alt+S".spawn-sh =
                  "systemctl --user --quiet start swayidle.service && pkill -SIGRTMIN+10 waybar && systemctl suspend";
                "Mod+Ctrl+Alt+P".spawn = [
                  "systemctl"
                  "poweroff"
                ];
                "Mod+Ctrl+Alt+R".spawn = [
                  "systemctl"
                  "reboot"
                ];
                "Mod+Ctrl+Alt+H".spawn-sh =
                  "systemctl --user --quiet start swayidle.service && pkill -SIGRTMIN+10 waybar && systemctl hibernate";

                # Multimedia Keys
                "Mod+M" = {
                  _props.allow-when-locked = true;
                  spawn = [
                    "${pkgs.wireplumber}/bin/wpctl"
                    "set-mute"
                    "@DEFAULT_SOURCE@"
                    "toggle"
                  ];
                };
                "XF86AudioMicMute" = {
                  _props.allow-when-locked = true;
                  spawn = [
                    "${pkgs.wireplumber}/bin/wpctl"
                    "set-mute"
                    "@DEFAULT_SOURCE@"
                    "toggle"
                  ];
                };
                "XF86AudioMute" = {
                  _props.allow-when-locked = true;
                  spawn = [
                    "${pkgs.wireplumber}/bin/wpctl"
                    "set-mute"
                    "@DEFAULT_SINK@"
                    "toggle"
                  ];
                };
                "XF86AudioLowerVolume" = {
                  _props.allow-when-locked = true;
                  spawn = [
                    "${pkgs.wireplumber}/bin/wpctl"
                    "set-volume"
                    "@DEFAULT_SINK@"
                    "1%-"
                    "--limit"
                    (toString (osConfig.my.home.max-volume / 100.0))
                  ];
                };
                "XF86AudioRaiseVolume" = {
                  _props.allow-when-locked = true;
                  spawn = [
                    "${pkgs.wireplumber}/bin/wpctl"
                    "set-volume"
                    "@DEFAULT_SINK@"
                    "1%+"
                    "--limit"
                    (toString (osConfig.my.home.max-volume / 100.0))
                  ];
                };
                "XF86AudioPlay" = {
                  _props.allow-when-locked = true;
                  spawn = [
                    "playerctl-current"
                    "play-pause"
                  ];
                };
                "XF86AudioPrev" = {
                  _props.allow-when-locked = true;
                  spawn = [
                    "playerctl-current"
                    "previous"
                  ];
                };
                "XF86AudioNext" = {
                  _props.allow-when-locked = true;
                  spawn = [
                    "playerctl-current"
                    "next"
                  ];
                };
                "XF86MonBrightnessDown" = {
                  _props.allow-when-locked = true;
                  spawn = [
                    "${pkgs.brightnessctl}/bin/brightnessctl"
                    "set"
                    "5%-"
                  ];
                };
                "XF86MonBrightnessUp" = {
                  _props.allow-when-locked = true;
                  spawn = [
                    "${pkgs.brightnessctl}/bin/brightnessctl"
                    "set"
                    "+5%"
                  ];
                };

                # misc
                "Mod+Shift+Z".toggle-keyboard-shortcuts-inhibit = { };
                "Mod+Alt+1".spawn-sh =
                  "niri msg action set-window-width 3440; niri msg action set-window-height 1440";
                "Mod+Alt+2".spawn-sh =
                  "niri msg action set-window-width 2560; niri msg action set-window-height 1080";
                "Mod+Alt+3".spawn-sh =
                  "niri msg action set-window-width 2560; niri msg action set-window-height 1440";
                "Mod+Alt+4".spawn-sh =
                  "niri msg action set-window-width 1920; niri msg action set-window-height 1080";
                "Mod+Alt+5".spawn-sh =
                  "niri msg action set-window-width 1280; niri msg action set-window-height 720";
              };
        };
      };

    xdg.portal = {
      enable = true;
      extraPortals = with pkgs; [
        xdg-desktop-portal-gnome
        xdg-desktop-portal-gtk
        kdePackages.xdg-desktop-portal-kde
      ];
      config.niri = {
        default = [
          "gnome"
          "gtk"
        ];
        "org.freedesktop.impl.portal.Inhibit" = "none";
        "org.freedesktop.impl.portal.Access" = "gtk";
        "org.freedesktop.impl.portal.Notification" = "gtk";
        "org.freedesktop.impl.portal.Secret" = "gnome-keyring";
        "org.freedesktop.impl.portal.FileChooser" = "gtk";
        "org.freedesktop.impl.portal.Settings" = "kde";
      };
    };

    services.swayidle = {
      enable = true;
      timeouts =
        let
          niri = lib.getExe config.wayland.windowManager.niri.package;
        in
        [
          {
            timeout = 10;
            command = "${pkgs.procps}/bin/pidof swaylock && ${niri} msg action power-off-monitors";
            resumeCommand = "${pkgs.procps}/bin/pidof swaylock && ${niri} msg action power-on-monitors && ${pkgs.systemd}/bin/systemctl --user restart wlsunset.service";
          }
          {
            timeout = 600;
            command = "${niri} msg action power-off-monitors";
            resumeCommand = "${niri} msg action power-on-monitors && ${pkgs.systemd}/bin/systemctl --user restart wlsunset.service";
          }
          {
            timeout = 605;
            command = "${pkgs.swaylock}/bin/swaylock -f";
          }
        ];
      events = {
        before-sleep = "${pkgs.swaylock}/bin/swaylock -f";
        lock = "${pkgs.swaylock}/bin/swaylock -f";
      };
    };

    services.awww.enable = true;

    systemd.user.services.niri-process-adjustments = {
      Unit = {
        Description = "Adjust nice and oom_score_adj for niri";
        After = "niri.service";
      };
      Install.WantedBy = [ "graphical-session.target" ];
      Service = {
        ExecStart = pkgs.writeShellScript "start-niri-process-adjustments.sh" ''
          sleep 5 # The script fails on zilpzalp when run immediately
          pid="$(${lib.getExe' pkgs.procps "pidof"} -s niri)"
          ${lib.getExe' pkgs.util-linux "renice"} -n -10 -p $pid
          ${lib.getExe' pkgs.util-linux "choom"} -n 100 -p $pid
        '';
      };
    };
  };
}
