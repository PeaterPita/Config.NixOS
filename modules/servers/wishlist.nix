#######################################
#           GitHub / Docs             #
# https://github.com/cmintey/wishlist #
#######################################

(import ../../utils/mkService.nix) {
  name = "wishlist";
  port = 4439;
  domain = "wishlist";

  routing = {
    enable = true;
    protected = false;
  };

  homepage = {
    group = "Utility";
    description = "Gift Wishlisting";
  };

  extraConfig =
    {
      cfg,
      vars,
      config,
      ...
    }:
    {
      systemd.tmpfiles.rules = [
        "d /var/lib/wishlist 0750 1000 1000 -"
        "d /var/lib/wishlist/uploads 0750 1000 1000 -"
        "d /var/lib/wishlist/data 0750 1000 1000 -"
      ];

      homelab.services.authelia.oidc = [
        {
          client_id = "wishlist";
          client_name = "wishlist";
          client_secret = "$pbkdf2-sha512$310000$FBRMfZy1Vo4AN5Na/lTioA$6.e42tq2ffc/xsGapTRa6GTBF53pnlNJqVwFRctUybUz/fMqpfawuctMirgtet4/jvhS8Dmq3UzY847jy1I0Xw";
          public = false;
          authorization_policy = "one_factor";
          grant_types = [ "authorization_code" ];
          redirect_uris = [
            "https://${cfg.domain}.${vars.baseDomain}/login"
          ];
          scopes = [
            "openid"
            "profile"
            "email"
            "groups"
          ];
          token_endpoint_auth_method = "client_secret_post";
        }
      ];

      sops = {
        secrets."wishlist/oidc_secret" = { };
        templates."wishlist.env".content = ''
          OIDC_CLIENT_SECRET=${config.sops.placeholder."wishlist/oidc_secret"} 
        '';
      };

      homelab.services.backup = {
        dbFiles.wishlist = "/var/lib/wishlist/prod.db";
        paths = [ "/var/lib/wishlist/uploads" ];
      };

      virtualisation = {
        containers.enable = true;
        podman = {
          enable = true;
          dockerCompat = true;
        };
        oci-containers = {
          backend = "podman";
          containers.wishlist = {
            image = "ghcr.io/cmintey/wishlist:latest";
            ports = [ "${toString cfg.port}:3280" ];
            volumes = [
              "/var/lib/wishlist/uploads:/usr/src/app/uploads"
              "/var/lib/wishlist/data:/usr/src/app/data"
            ];
            environment = {
              ORIGIN = "https://${cfg.domain}.${vars.baseDomain}";
              DEFAULT_CURRENCY = "GBP";

              ## OIDC ##
              OIDC_ENABLE = "true";
              OIDC_DISCOVERY_URL = "https://auth.${vars.baseDomain}/.well-known/openid-configuration";
              OIDC_CLIENT_ID = "wishlist";
              OIDC_PROVIDER_NAME = "Authelia";
              OIDC_AUTO_REDIRECT = "true";
              OIDC_AUTO_REGISTER = "true";
              OIDC_ENABLE_SYNC = "true";
              OIDC_DISABLE_EMAIL_VERIFICATION = "true";

              SECURITY_DISABLE_PASSWORD_LOGIN = "true";
              ENABLE_SIGNUP = "false";
            };
            environmentFiles = [ config.sops.templates."wishlist.env".path ];
          };
        };
      };
    };
}
