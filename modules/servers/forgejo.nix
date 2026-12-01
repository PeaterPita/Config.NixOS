(import ../../utils/mkService.nix) {
  name = "forgejo";
  port = 8832;
  domain = "git";

  routing = {
    protected = true;
    healthPath = "/";
  };

  homepage = {
    name = "forgejo";
    group = "Apps";
    description = "Local Git Server";
  };

  extraConfig =
    {
      vars,
      pkgs,
      cfg,
      ...
    }:
    {

      ## TODO: Remove authelia rules for forgejo after setting up
      homelab.services.authelia.rules = [
        {
          domain = [
            "${cfg.domain}.${vars.baseDomain}"
          ];
          policy = "one_factor";
          subject = [
            "group:admin"
          ];
        }
      ];

      networking.firewall.allowedTCPPorts = [ 2222 ];

      services.forgejo = {
        enable = true;
        database.type = "postgres";
        lfs.enable = true;

        #################################################################
        # For all configuration options:                                #
        # https://forgejo.org/docs/latest/admin/config-cheat-sheet/#top #
        #################################################################

        settings = {

          DEFAULT = {
            APP_NAME = "G";
            APP_SLOGAN = "T";
          };

          server = {
            DOMAIN = "${cfg.domain}.${vars.baseDomain}";
            ROOT_URL = "https://${cfg.domain}.${vars.baseDomain}/";
            HTTP_PORT = cfg.port;

            START_SSH_SERVER = true;
            SSH_DOMAIN = "${cfg.domain}.${vars.baseDomain}";
            SSH_USER = "git";
            BUILTIN_SSH_SERVER_USER = "git";
            SSH_PORT = 22;
            SSH_LISTEN_PORT = 2222;
          };
          repository = {
            USE_COMPACT_SSH_URI = false;
            DEFAULT_PRIVATE = "private";
            DISABLE_STARS = true;
            DISABLE_FORKS = true;
            DEFAULT_BRANCH = "master";
          };

          ui = {
            SHOW_USER_EMAIL = false;
          };

          markdown = {
            ENABLE_HARD_LINE_BREAK_IN_COMMENTS = false;
          };

          security = {
            INSTALL_LOCK = true;
          };

          openid = {
            ENABLE_OPENID_SIGNIN = true;
          };

          oauth2_client = {
            ENABLE_AUTO_REGISTRATION = true;
          };

          service = {
            DISABLE_REGISTRATION = true;
            ENABLE_BASIC_AUTHENTICATION = false;
            ENABLE_INTERNAL_SIGNIN = false;
            DEFAULT_KEEP_EMAIL_PRIVATE = true;
            ALLOW_ONLY_EXTERNAL_REGISTRATION = true;
          };

          api.ENABLE_SWAGGER = false;
          actions.ENABLED = false;

          other = {
            SHOW_FOOTER_VERSION = false;
            SHOW_FOOTER_TEMPLATE_LOAD_TIME = false;
            SHOW_FOOTER_POWERED_BY = false;
            ENABLE_FEED = false;
          };
        };
      };
    };
}
