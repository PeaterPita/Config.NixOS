{
  config,
  lib,
  ...
}:

let
  vars = config.homelab;
  cfg = vars.services.switches;
in

{
  options.homelab.services.switches = {
    enable = lib.mkEnableOption "Enable the switches site";
    port = lib.mkOption { default = 7032; };
    domain = lib.mkOption { default = "switches"; };
  };

  config = lib.mkIf cfg.enable {

    homelab.services.authelia.rules = [
      {
        domain = [
          "${cfg.domain}.${vars.baseDomain}"
        ];
        policy = "one_factor";
      }
    ];

    homelab.services.static-sites.ciSites.switches = {
      inherit (cfg) port;
    };
  };
}
