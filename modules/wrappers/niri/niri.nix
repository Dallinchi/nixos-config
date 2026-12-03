{
  self,
  inputs,
  ...
}: {
  perSystem = {lib, system, config, ...}: let
    pkgs = import inputs.nixpkgs {
        inherit system;

        config.allowUnfree = true;

        overlays = [
          self.overlays.stable-packages
        ];
      };

   
    mkMenu = menu: let
      configFile = pkgs.writeText "config.yaml"
      (pkgs.lib.generators.toYAML {} {
       anchor = "bottom-right";
       color = "#d3ebe9";
       # border = "#6c7380";
       border_width = 0;
       corner_r = 5;
       padding = 8;
       margin_bottom = -5;
       margin_right = 70;
       background = "#000000";
       rows_per_column = 5;
       column_padding = 25; # Defaults to padding
       inherit menu;
       });
    in
      pkgs.writeShellScriptBin "my-menu" ''
        exec ${pkgs.lib.getExe pkgs.wlr-which-key} ${configFile}
      '';
    
    scriptOverviewAction = pkgs.writeScriptBin "niri-overview-actions" (
      builtins.readFile ./scripts/niri-overview-actions
    ); 
    
    scriptToggleMouseLock = pkgs.writeScriptBin "niri-toggle-mouse-lock" (
      builtins.readFile ./scripts/niri-toggle-mouse-lock
    ); 
    
    # TODO: replace for noctalia v5
    ocrScreenshot = pkgs.writeScriptBin "niri-ocr-screenshot" ''
      ${pkgs.lib.getExe pkgs.hyprshot} -sm region \
      -o /home/dallinchi/Code/Projects/cli-translater \
      --filename source.png

      TEXT=$(${pkgs.lib.getExe pkgs.tesseract} \
          /home/dallinchi/Code/Projects/cli-translater/source.png \
          - quiet -no-auto | tr "\n" " ")

      TRANS=$(${pkgs.lib.getExe pkgs.translate-shell} -brief :ru "$TEXT")

      noctalia-shell ipc call toast send \
      "{\"title\":\"Перевод\",\"body\":\"$TRANS\"}"
      '';

    execOrFocus = pkgs.writeShellScriptBin "exec-or-focus" ''
      set -euo pipefail

      if [[ $# -ne 2 ]]; then
        echo "Usage: <app_id> <execute>" >&2
        exit 1
      fi

      APP_ID="$1"
      EXECUTE="$2"

      WINDOW_ID=$(niri msg -j windows | jq -r --arg app "$APP_ID" '[.[] | select(.app_id == $app)] | first | .id // empty')
      
      if [[ -z "$WINDOW_ID" ]]; then
        echo "Окно с app_id '$APP_ID' не найдено" >&2
        exec $EXECUTE
        exit 1
      fi
        niri msg action focus-window --id "$WINDOW_ID"
    '';
    
    conf =
      pkgs.writeTextFile {
        name = "niri-config.kdl";
        text = ''
        
        spawn-at-startup "sh" "-c" "wl-paste --type text --watch cliphist store"
        spawn-at-startup "sh" "-c" "wl-paste --type image --watch cliphist store"
        spawn-at-startup "yandex-music"
        spawn-at-startup "zen-twilight"
        spawn-at-startup "steam"
        spawn-at-startup "discord"
        spawn-at-startup "pavucontrol"

        input {
          keyboard {
            xkb {
              layout "us, ru"
              model "pc86"
              rules ""
              variant ""
              options "grp:alt_shift_toggle"
            }
            repeat-delay 250
            repeat-rate 65
            track-layout "window"
          }
          touchpad {
            tap
            natural-scroll
            accel-speed 0
            scroll-factor 0.400000
          }
          mouse {
            accel-speed 0
            accel-profile "flat"
          }
          warp-mouse-to-focus
          focus-follows-mouse max-scroll-amount="95%"
          disable-power-key-handling
        }

        output "DP-1" {
          transform "normal"
          position x=0 y=0
          mode "1920x1080@200.000000"
        }

        output "HDMI-A-1" {
          transform "90"
          position x=0 y=-420
          mode "1920x1080@100.000000"
        }

        screenshot-path "~/Pictures/Screenshots/%Y-%m-%d-%H%M%S.png"
        prefer-no-csd
          
        overview {
          backdrop-color "#11151c"
          workspace-shadow { off; }
        }

      layout {
        gaps 12
        struts {
          left 0
          right 0
          top 0
          bottom 0
        }
        focus-ring {
          off
          width 1
          active-color "#6c7380"
          inactive-color "#00000000"
        }
        border {
          on
          width 1
          active-color "rgba(0, 0, 0, 60%)"
          inactive-color "rgba(0, 0, 0, 60%)"
        }
        background-color "transparent"
        tab-indicator {
          place-within-column
          gap 8
          width 8
          length total-proportion=1.000000
          position "top"
          gaps-between-tabs 8
          corner-radius 8
          active-color "rgba(224, 224, 224, 100%)"
          inactive-color "rgba(224, 224, 224, 30%)"
        }
        insert-hint { color "rgba(224, 224, 224, 30%)"; }
        default-column-width { proportion 0.500000; }
        preset-column-widths {
          proportion 0.333333
          proportion 0.500000
          proportion 0.666667
        }
        preset-window-heights {
          proportion 0.333333
          proportion 0.500000
          proportion 0.666667
          proportion 1.000000
        }
        center-focused-column "never"
        always-center-single-column
      }

      cursor {
        xcursor-theme "default"
        xcursor-size 24
        hide-when-typing
        hide-after-inactive-ms 1500
      }

      hotkey-overlay { skip-at-startup; }
      environment {
        "CLUTTER_BACKEND" "wayland"
        EDITOR "nvim"
        "ELECTRON_OZONE_PLATFORM_HINT" "wayland"
        "ELM_DISPLAY" "wl"
        "GDK_BACKEND" "wayland,x11"
        "GDK_SCALE" "1"
        "MOZ_ENABLE_WAYLAND" "1"
        "NIXOS_OZONE_WL" "1"
        "QT_AUTO_SCREEN_SCALE_FACTOR" "1"
        "QT_QPA_PLATFORM" "wayland;xcb"
        "QT_SCALE_FACTOR" "1"
        "QT_WAYLAND_DISABLE_WINDOWDECORATION" "1"
        "SDL_VIDEODRIVER" "wayland,x11"
        TERMINAL "alacritty"
        "XDG_CURRENT_DESKTOP" "niri"
        "XDG_SESSION_DESKTOP" "niri"
        "XDG_SESSION_TYPE" "wayland"
        "XDG_TERMINAL_EMULATOR" "alacritty"
      }

      binds {
        Print { screenshot; }
        Alt+Print { spawn "sh" "-c" "${lib.getExe ocrScreenshot}"; }

        Super+1 { focus-workspace "media"; }
        Super+2 { focus-workspace "docs"; }
        Super+3 { focus-workspace "code"; }
        Super+4 { focus-workspace "chat"; }
        Super+5 { focus-workspace "game"; }
        Super+6 { focus-workspace "music"; }
        Super+7 { focus-workspace 7; }
        Super+8 { focus-workspace 8; }

        Super+Alt+K { spawn "sh" "-c" "playerctl play-pause"; }
        Super+Alt+N { spawn "sh" "-c" "playerctl next"; }
        Super+Alt+P { spawn "sh" "-c" "playerctl previous"; }

        Super+D { spawn "sh" "-c" "pkill wlr-which-key || ${(lib.getExe (mkMenu [
            {
              key = "d";
              desc = "Launcher";
              # cmd = "sh -c pkill rofi && niri msg action close-overview || niri msg action open-overview | rofi -config ~/.config/rofi/config-menu.rasi -show drun; niri msg action close-overview";
              cmd = "sh -c 'noctalia msg panel-open launcher'";
            }
            {
              key = "c";
              desc = "CLI | TUI";
              submenu = [
                {
                  key = "t";
                  desc = "Terminal";
                  cmd = "alacritty";
                }
                {
                  key = "c";
                  desc = "Neovim";
                  cmd = "kitty -e nvim";
                }
                {
                  key = "e";
                  desc = "Files";
                  cmd = "alacritty -e yazi";
                }
                {
                  key = "b";
                  desc = "Bluetoothctl";
                  cmd = "alacritty -T \"Bluetoothctl\" -e bluetoothctl";
                }
                {
                  key = "n";
                  desc = "Network";
                  cmd = "alacritty -T \"Nmtui\" -e nmtui";
                }
                {
                  key = "h";
                  desc = "Btop";
                  cmd = "alacritty -e btop";
                }
              ];
            }
            {
              key = "g";
              desc = "GUI";
              submenu = [
                {
                  key = "e";
                  desc = "Files";
                  cmd = "sh -c '${lib.getExe execOrFocus} org.gnome.Nautilus nautilus'";
                }
                {
                  key = "b";
                  desc = "Browser";
                  submenu = [
                    {
                      key = "b";
                      desc = "Whiteside";
                      cmd = "zen-twilight -P whiteside";
                    }
                    {
                      key = "v";
                      desc = "Darkside";
                      cmd = "zen-twilight -P darkside";
                    }
                  ];
                }
                {
                  key = "s";
                  desc = "Steam";
                  cmd = "sh -c '${lib.getExe execOrFocus} steam steam'";
                }
                {
                  key = "r";
                  desc = "Sound Control";
                  cmd = "sh -c '${lib.getExe execOrFocus} org.pulseaudio.pavucontrol pavucontrol'";
                }
                {
                  key = "o";
                  desc = "Obsidian";
                  cmd = "sh -c '${lib.getExe execOrFocus} md.Obsidian obsidian'";
                }
                {
                  key = "t";
                  desc = "Telegram";
                  cmd = "sh -c '${lib.getExe execOrFocus} org.telegram.desktop telegram'";
                }
                {
                  key = "d";
                  desc = "Discord";
                  cmd = "sh -c '${lib.getExe execOrFocus} discord discord'";
                }
                {
                  key = "c";
                  desc = "Chatterino";
                  cmd = "sh -c '${lib.getExe execOrFocus} com.chatterino. chatterino'";
                }
                {
                  key = "m";
                  desc = "Yandex Music";
                  cmd = "sh -c '${lib.getExe execOrFocus} YandexMusic yandex-music'";
                }
              ];
            }
            {
              key = "s";
              desc = "Noctalia Shell";
              submenu = [
                {
                  key = "c";
                  desc = "Control Center";
                  cmd = "noctalia msg panel-open control-center";
                }
                {
                  key = "w";
                  desc = "Wallpapers";
                  cmd = "noctalia msg panel-open wallpaper";
                }
                {
                  key = "s";
                  desc = "Settings";
                  cmd = "noctalia msg settings-open";
                }
              ];
            }

          ]))}"; }
        Super+F2 { spawn "sh" "-c" "${lib.getExe scriptToggleMouseLock}"; }
        Super+H { focus-column-left; }
        Super+F { maximize-window-to-edges; }
        Super+J { focus-window-or-workspace-down; }
        Super+K { focus-window-or-workspace-up; }
        Super+L { focus-column-right; }
        Super+Return repeat=false { spawn "kitty"; }
        Super+S { expand-column-to-available-width; }
        Super+A { maximize-column; }
        Super+V { spawn "sh" "-c" "noctalia msg panel-open clipboard"; }
        // Super+V { spawn "sh" "-c" "pkill rofi || cliphist list | rofi -config ~/.config/rofi/config-cliphist.rasi -dmenu | cliphist decode | wl-copy"; }
        // Super+Tab { spawn "sh" "-c" "pkill rofi && niri msg action close-overview || niri msg action open-overview | rofi -config ~/.config/rofi/config-menu.rasi -show window; niri msg action close-overview"; }
        Super+Tab repeat=false { toggle-overview; }

        // Super+T { spawn "sh" "-c" "notify-send 'Время' '$(date +"%H:%M:%S")'"}
        // Super+T { spawn-sh "noctalia-shell ipc call toast send \"{\\\"title\\\": \\\"Время\\\", \\\"body\\\": \\\"$(date +'%d.%m.%g | %b - %a | %H:%M:%S')\\\"}\""; }

        Super+grave { focus-monitor-next; }

        Super+Shift+A { switch-preset-window-height; }
        Super+Shift+F { fullscreen-window; }
        Super+Shift+H { consume-or-expel-window-left; }
        Super+Shift+J { move-window-down-or-to-workspace-down; }
        Super+Shift+K { move-window-up-or-to-workspace-up; }
        Super+Shift+L { consume-or-expel-window-right; }
        Super+Shift+N { spawn "sh" "-c" "niri msg output \"HDMI-A-1\" transform normal"; }
        Super+Shift+Q { close-window; }
        Super+Shift+R { switch-preset-column-width; }
        Super+Shift+Space { toggle-window-floating; }
        Super+Shift+T { switch-focus-between-floating-and-tiling; }
        Super+Shift+Tab { toggle-column-tabbed-display; }
        Super+Shift+V { spawn "sh" "-c" "niri msg output \"HDMI-A-1\" transform 90"; }
        Super+Shift+grave { move-window-to-monitor-next; }

        Super+Shift+1 { move-column-to-workspace "media"; }
        Super+Shift+2 { move-column-to-workspace "docs"; }
        Super+Shift+3 { move-column-to-workspace "code"; }
        Super+Shift+4 { move-column-to-workspace "chat"; }
        Super+Shift+5 { move-column-to-workspace "game"; }
        Super+Shift+6 { move-column-to-workspace "music"; }
        
        XF86AudioLowerVolume { spawn "sh" "-c" "pactl set-sink-volume @DEFAULT_SINK@ -5%"; }
        XF86AudioMicMute { spawn "sh" "-c" "pactl set-source-mute @DEFAULT_SOURCE@ toggle"; }
        XF86AudioMute { spawn "sh" "-c" "pactl set-sink-mute @DEFAULT_SINK@ toggle"; }
        XF86AudioNext { spawn "sh" "-c" "playerctl next"; }
        XF86AudioPlay { spawn "sh" "-c" "playerctl play-pause"; }
        XF86AudioPrev { spawn "sh" "-c" "playerctl previous"; }
        XF86AudioRaiseVolume { spawn "sh" "-c" "pactl set-sink-volume @DEFAULT_SINK@ +5%"; }
        XF86MonBrightnessDown { spawn "sh" "-c" "brightnessctl set 25%-"; }
        XF86MonBrightnessUp { spawn "sh" "-c" "brightnessctl set +25%"; }
      }
      workspace "media" { open-on-output "DP-1"; }
      workspace "docs" { open-on-output "HDMI-A-1"; }
      workspace "code" { open-on-output "DP-1"; }
      workspace "chat" { open-on-output "HDMI-A-1"; }
      workspace "game" { open-on-output "DP-1"; }
      workspace "music" { open-on-output "HDMI-A-1"; }

      window-rule {
        draw-border-with-background false
        geometry-corner-radius 5.000000 5.000000 5.000000 5.000000
        clip-to-geometry true

        opacity 0.9

        background-effect {
          xray true
          blur true
          noise 0.05
          saturation 3
        }
      }

      window-rule {
        match is-active=true
        shadow {
          on
          offset x=0 y=0
          softness 5
          spread 5
        }
      }

      window-rule {
        match app-id="zen-twilight$" title="^Картинка в картинке$"
          default-floating-position x=32 y=32 relative-to="bottom-left"
          open-floating true
      }
      
      window-rule {
        match at-startup=true
        open-focused false
      }

      window-rule {
        match app-id="Alacritty" title="Bluetoothctl"
        match app-id="Alacritty" title="Nmtui"
        match app-id="Alacritty" title="Password to enter the namespace"
        open-floating true
      }

      window-rule {
        match app-id="zen-twilight"
        open-on-workspace "media"
      }

      window-rule {
        match app-id="Alacritty"
        match app-id="kitty"
        open-on-workspace "code"
      }

      window-rule {
        match app-id="steam"
        open-on-workspace "game"
      }


      window-rule {
        match app-id="com.chatterino."
        match app-id="org.telegram.desktop"
        match app-id="discord"
        open-on-workspace "chat"
      }

      window-rule {
        match app-id="electron"
        match app-id="yandex-music"
        match app-id="YandexMusic"
        match app-id="org.pulseaudio.pavucontrol" title="Volume Control"
        open-on-workspace "music"
      }

      window-rule {
        match app-id="steam" title=r#"^notificationtoasts_\d+_desktop$"#
        default-floating-position x=0 y=0 relative-to="bottom-right"
      }

      window-rule {
        match app-id="com.chatterino"
        match app-id="discord"
        open-fullscreen true
      }

      window-rule {
        match app-id="steam" title="Steam"
        match app-id="org.pulseaudio.pavucontrol" title="Volume Control"
        match app-id="zen-twilight"
        match app-id="org.telegram.desktop"
        open-maximized true
      }

      window-rule {
        match app-id="steam" title="Список друзей"
        default-column-width { proportion 0.300000; }
      }

      window-rule {
        match is-window-cast-target=true
        focus-ring {
          active-color "rgba(224, 53, 53, 100%)"
          inactive-color "rgba(224, 53, 53, 30%)"
        }
        tab-indicator {
          active-color "rgba(224, 53, 53, 100%)"
          inactive-color "rgba(224, 53, 53, 30%)"
        }
      }

      window-rule {
        match app-id="zen-twilight"
        
        opacity 0.95
        background-effect {
          xray true
          blur true
          noise 0.04
          saturation 4
        }
      }

      
      layer-rule { geometry-corner-radius 5.000000 5.000000 5.000000 5.000000; }
      
      layer-rule {
        match namespace="waybar"
        match namespace="way-edges-widget"
        match namespace="wallpaper"
        match namespace="mpvpaper"
        place-within-backdrop true
      }

      gestures { hot-corners { off; }; }
      xwayland-satellite { path "${pkgs.lib.getExe pkgs.stable.xwayland-satellite}";}

      animations {
        slowdown 0.5
      }
        '';
      };
      
  in {

    packages.niri-dev = inputs.wrappers.lib.wrapPackage {
      inherit pkgs;
      package = pkgs.niri;

      wrapper = { exePath, ... }: ''
        #!${pkgs.bash}/bin/bash
        set -euo pipefail

        case "''${1:-}" in
          msg|validate|panic|completions|help|-v|-V|--version|--help|-h|--config|-c)
            exec "${pkgs.niri}/bin/niri" "$@"
            ;;
          *)
            export NIRI_CONFIG=${conf}
            export QT_QPA_PLATFORMTHEME=gtk3
            exec "${pkgs.niri}/bin/niri"
            ;;
        esac
      '';
    };

    packages.niri-session = inputs.wrappers.lib.wrapPackage {
      inherit pkgs;
      package = pkgs.niri;
      exePath = "${pkgs.niri}/bin/niri-session";
      binName = "wrapped-niri-session";

      env = {
        NIRI_CONFIG = "${conf}";
        QT_QPA_PLATFORMTHEME = "gtk3";
      };
    };

    packages.niri = inputs.wrappers.lib.wrapPackage {
      inherit pkgs;
      package = pkgs.niri;
      exePath = "${pkgs.niri}/bin/niri";
      binName = "wrapped-niri";

      env = {
        NIRI_CONFIG = "${conf}";
        QT_QPA_PLATFORMTHEME = "gtk3";
      };
    };

  };
}
