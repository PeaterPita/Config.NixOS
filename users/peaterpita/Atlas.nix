{
  inputs,
  pkgs,
  ...
}:
{

  imports = [
    inputs.cue.homeManagerModules.cue
  ];

  home.packages = with pkgs; [
    parsec-bin
    typescript
    obsidian
    inkscape
    intellij-idea
  ];

  services.cue = {
    enable = false;
    config = {
      timer = {
        ms = 20;
      };
    };
  };

  modules = {
    mango.enable = true;

    misc.ripping.enable = true;
    malware.enable = true;

    zsh.enable = true;
    nixvim.enable = true;
    foot.enable = true;
    feishin.enable = true;
    direnv.enable = true;
    syncthing.enable = true;
    discord.enable = true;
    zathura.enable = true;
    mpv.enable = true;
    firefox.enable = true;
    zen.enable = true;
    scrcpy.enable = true;
    dolphin.enable = true;

    gaming = {
      enable = true;
      prism.enable = true;
      vintagestory.enable = true;
    };

    # misc = {
    #   videoediting.enable = true;
    # art.enable = true;
    #   research.enable = true;
    # };
  };
}
