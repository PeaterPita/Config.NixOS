{
  config,
  lib,
  ...
}:

let
  cfg = config.homelab.services.tailscale;
in

{
  options.homelab.services.tailscale = {
    enable = lib.mkEnableOption "Homelab Tailscale access";
  };

  config = lib.mkIf cfg.enable {
    sops.secrets."tailscale/auth_key".sopsFile = ../../secrets/services.yaml;

    services.tailscale = {
      enable = true;
      useRoutingFeatures = "server";
      authKeyFile = config.sops.secrets."tailscale/auth_key".path;
      extraUpFlags = [
        "--advertise-routes=192.168.0.0/24"
        "--advertise-exit-node"
      ];
    };
  };
}
