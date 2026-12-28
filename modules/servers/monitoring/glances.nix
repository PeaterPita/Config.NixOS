{
  config,
  lib,
  ...
}:

let
  cfg = config.homelab.services.monitoring.glances;
in
{
  options.homelab.services.monitoring.glances = {
    enable = lib.mkEnableOption "Enable Glances";
    port = lib.mkOption { default = 61208; };
  };

  config = lib.mkIf cfg.enable {
    services.glances = {
      enable = true;
      openFirewall = true;
      inherit (cfg) port;
      extraArgs = [
        "--webserver"
        "--disable-webui"
        "--bind"
        "0.0.0.0"
      ];
    };

  };
}
