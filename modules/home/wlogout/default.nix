{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.modules.wlogout;
in
{
  options = {
    modules.wlogout.enable = lib.mkEnableOption "wlogout";
  };

  config = lib.mkIf cfg.enable {
    modules.matugen.templates."wlogout" = {
      outputPath = "~/.config/wlogout/matugen.css";
      text = ''
        @define-color background {{colors.surface.default.hex}};

        @define-color surface {{colors.surface_container.default.hex}};
        @define-color surface_hover {{colors.surface_container_high.default.hex}};

        @define-color foreground {{colors.on_surface.default.hex}};
        @define-color muted {{colors.on_surface_variant.default.hex}};

        @define-color border {{colors.outline_variant.default.hex}};

        @define-color accent {{colors.primary.default.hex}};
        @define-color accent_container {{colors.primary_container.default.hex}};
        @define-color on_accent_container {{colors.on_primary_container.default.hex}};

        @define-color danger {{colors.error.default.hex}};
        @define-color danger_container {{colors.error_container.default.hex}};
        @define-color on_danger_container {{colors.on_error_container.default.hex}};
      '';
    };

    programs.wlogout = {
      enable = true;
      layout = [
        {
          label = "shutdown";
          text = "Shutdown";
          action = "systemctl poweroff";
        }
        {
          label = "lock";
          text = "Lock";
          action = "loginctl lock-session";
        }
        {
          label = "restart";
          text = "Restart";
          action = "systemctl reboot";
        }
        {
          label = "logout";
          text = "Logout";
          action = "loginctl terminate-user $USER";
        }
      ];

      style =
        let
          icons = "${pkgs.wlogout}/share/wlogout/assets";
        in
        ''
           @import url("file://${config.home.homeDirectory}/.config/wlogout/matugen.css");

          * {
              background-image: none;
              box-shadow: none;
              text-shadow: none;
          }

          window {
              background-color: alpha(@background, 0.8);
          }

          button {
              color: @foreground;
              background-color: @surface;

              background-repeat: no-repeat;
              background-position: center;
              background-size: 25%;

              border: 1px solid @border;
              border-radius: 18px;

              margin: 8px;

              font-family: "Monocraft";
              font-size: 24px;

              transition: 0.3s;
          }



          button:hover {
              background-color: @surface_hover;
              border-color: @accent;
          }

          #shutdown:hover {
              background-color: @danger_container;
              border-color: @danger;
              color: @on_danger_container;
          }

          #shutdown {
              background-image: image(url("${icons}/shutdown.svg"), url("${icons}/../icons/shutdown.png"));
          }
          #lock {
              background-image: image(url("${icons}/lock.svg"), url("${icons}/../icons/lock.png"));
          }
          #logout {
              background-image: image(url("${icons}/logout.svg"), url("${icons}/../icons/logout.png"));
          }
          #restart {
              background-image: image(url("${icons}/reboot.svg"), url("${icons}/../icons/reboot.png"));
          }
        '';
    };
  };
}
