{
  flake.modules.home.shell = {config, lib, ...}: {
    programs = {
      zellij = {
        enable = true;
        enableFishIntegration = true;

        settings = {
          theme_dir = "${config.xdg.configHome}/zellij/themes";

          show_startup_tips = false;
          default_layout = "compact";
          pane_frames = false;

        };

        extraConfig = ''
          keybinds {
            unbind "Alt Left"
            unbind "Alt Down"
            unbind "Alt Up"
            unbind "Alt Right" 

            locked {
            bind "Alt h" { MoveFocusOrTab "Left"; }
            bind "Alt j" { MoveFocus "Down"; }
            bind "Alt k" { MoveFocus "Up"; }
            bind "Alt l" { MoveFocusOrTab "Right"; }
            }
          }
        '';

        themes.stylix = {
          themes = with config.lib.stylix.colors.withHashtag; {
            default = {
              ribbon_selected = {
                background = lib.mkForce base0C;
              };
              table_title = {
                base = lib.mkForce base0C;
              };
              frame_selected = {
                base = lib.mkForce base0C;
              };
            };
          };
        };
      };
    };
  };
}
