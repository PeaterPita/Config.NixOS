{
  config,
  osConfig,
  lib,
  inputs,
  pkgs,
  ...
}:

let
  cfg = config.modules.mangobar;
in
{
  options = {
    modules.mangobar.enable = lib.mkEnableOption "mangobar";
  };

  config = lib.mkIf cfg.enable {

    # TODO: Things to look into
    # Camera/Microphone Module
    # Image support, tray does something with pixmaps
    # Notification module
    # Calender Widget

    services.mangobar = {
      enable = true;
      settings = [
        {
          output = osConfig.monitors.primary.name;
          height = 34;
          modules-left = [
            "custom/power"
            "workspaces"
          ];
          modules-right = [
            "tray"
            "custom/nix"
            "network"
            "battery"
            "pulseaudio"
            "clock"
          ];

          workspaces = {
            hide-empty = true;
            pinned = [
              1
              2
              3
            ];
            on-click = "activate";
            scroll-interval = 100;
          };

          tray.icon-size = 14;

          pulseaudio = {
            on-scroll-up = "wpctl set-volume @DEFAULT_SINK@ 5%+";
            on-scroll-down = "wpctl set-volume @DEFAULT_SINK@ 5%-";
            scroll-interval = 100;
          };

          battery.format = "{icon} {percent}%";

          network = {
            format = " {ifname}";
            format-alt = "↓{down} ↑{up}";
          };

          "custom/power" = {
            format = "󰐥";
            on-click = "wlogout -b 2";
          };

          "custom/nix" = {
            exec = toString (
              pkgs.writeShellScript "nix-updates" ''

                VERSION_INFO="${inputs.nixpkgs.lib.version}"
                REV_HASH="${inputs.nixpkgs.rev}"

                if [[ -z "$REV_HASH" ]]; then 
                    echo "????????";
                    exit 0
                fi

                UPSTREAM=$(nix flake metadata --refresh --json "github:NixOS/nixpkgs/''${VERSION_INFO:0:5}" | ${pkgs.jq}/bin/jq -r '.locked.rev' || true)

                if [[ -z "$UPSTREAM" ]]; then 
                    echo "''${REV_HASH:0:7} 󰅧"
                elif [[  "$REV_HASH" != "$UPSTREAM" ]]; then 
                    echo "''${REV_HASH:0:7} 󰅖"
                else 
                    echo "''${REV_HASH:0:7} 󰄭"
                fi
              ''
            );
            format = "{}";
            interval = 3600;
          };
        }
      ];

    };

    # xdg.configFile."mangobar/style.css".source = ./style.css;

    # TODO: Remove
    xdg.configFile."mangobar/style.css".source =
      config.lib.file.mkOutOfStoreSymlink /home/peaterpita/nixos/modules/home/mangobar/style.css;
  };
}
