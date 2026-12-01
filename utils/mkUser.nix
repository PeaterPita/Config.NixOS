{
  inputs,
  lib,
  utils,
  hostname,
  user,
}:

{
  users.users.${user} = {
    isNormalUser = true;
    description = "${user} (mkUser)";
    extraGroups = [
      "wheel"
      "i2c"
      "wireshark"
      "power"
      "networkManager"
      "libvirtd"
    ];
  };

  home-manager.users.${user} = lib.mkMerge (
    [
      {
        home.username = user;
        home.homeDirectory = "/home/${user}";
        home.stateVersion = "25.05";
        home.enableNixpkgsReleaseCheck = false;
        xdg.mimeApps.enable = true;
      }
      ../users/${user} # Default user config. Applies to all machines that  user is present on
      (utils.importIfExists ../users/${user}/${hostname}.nix) # Per host user config. Only applies to that user on that host.

      ## TODO: Move flake imports into their respective modules
      inputs.nixvim.homeModules.nixvim
      inputs.mango.hmModules.mango
      inputs.mangobar.homeManagerModules.default
      inputs.zen-browser.homeModules.beta
    ]
    ++ builtins.filter (
      path:
      let
        bn = baseNameOf path;
      in
      bn == "default.nix" || bn == "${hostname}.nix"
    ) (utils.filesFromDirRec ../modules/home)
  );
}
