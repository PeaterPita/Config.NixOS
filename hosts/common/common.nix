{
  config,
  pkgs,
  lib,
  ...
}:

{
  imports = [ ./common-programs.nix ];

  config = lib.mkMerge [
    (lib.mkIf config.system.isDesktop {
      boot = {
        plymouth = {
          enable = true;
          theme = "bgrt";
        };

        consoleLogLevel = 3;

        kernel.sysctl."kernel.sysrq" = 1;
        kernelPackages = pkgs.linuxPackages;
        kernelParams = [
          "quiet"
          "splash"
          "rd.systemd.show_status=false"
          "rd.udev.log_level=3"
        ];
        loader.systemd-boot.memtest86.enable = true;
      };

      sops.secrets."samba" = {
        sopsFile = ../../secrets/secrets.yaml;
      };

      fileSystems."/mnt/Olympus" = {
        device = "//olympus/nas";
        fsType = "cifs";
        options = [
          "credentials=${config.sops.secrets."samba".path}"
          "uid=peaterpita"
          "gid=users"
          "noauto"
          "x-systemd.automount"
          "x-systemd.mount-timeout=15s"
          "x-systemd.after=tailscaled.service"
          "nofail"
          "hard"
          "_netdev"
          "vers=3.0"
          "serverino"
          "mfsymlinks"
          "noatime"
        ];
      };

    })
    {

      boot = {
        consoleLogLevel = 3;
        kernelParams = [
          "boot.shell_on_fail"
        ];

        loader = {
          systemd-boot.enable = true;
          efi.canTouchEfiVariables = true;
          timeout = 0; # <- Make it so that the generation choice doesnt appear UNLESS key is held during boot sequence.
        };
      };

      services = {
        journald.settings.Journal = {
          SystemMaxUse = "100M";
        };

        resolved.enable = true;
        openssh = {
          enable = true;
          settings = {
            PasswordAuthentication = true;
            KbdInteractiveAuthentication = true;
          };
        };

      };

      time.timeZone = "Europe/London";
      i18n.defaultLocale = "en_GB.UTF-8";

      nixpkgs.config = {
        allowUnfree = true;
      };

      nix = {
        settings = {
          substituters = [
            "https://cache.peaterpita.com"
          ];
          trusted-public-keys = [
            "cache.peaterpita.com-1:HFufcQT6KtSMSJKFu9UCDQ2cSD6k0LmjvAMxm4KFciU="
          ];

          trusted-users = [ "peaterpita" ];
          auto-optimise-store = true;
          experimental-features = [
            "nix-command"
            "flakes"
          ];
        };

        registry.temps.to = {
          type = "git";
          url = "git+ssh://git@github.com/PeaterPita/nixtemplates.git";
        };

        gc = {
          automatic = true;
          dates = "weekly";
          options = "--delete-older-than 7d";
        };
      };
    }
  ];

}
