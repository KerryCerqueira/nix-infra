{config,...}: {
  flake.nixosModules.fish = {pkgs, ...}: {
    programs.fish = {
      enable = true;
      package = config.flake.wrappers.fish.wrap {inherit pkgs;};
    };
  };
}
