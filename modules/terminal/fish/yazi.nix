{config, ...}: let
  wrappers = config.flake.wrappers;
in {
  flake.wrappers.yazi = {wlib, ...}: {
    imports = [wlib.wrapperModules.yazi];
  };

  flake.wrappers.fish = {pkgs, ...}: {
    tools.yazi = wrappers.yazi.wrap {inherit pkgs;};
    functionFiles.y.path = ./src/functions/y.fish;
    configFile.content = "source ${./src/conf.d/yazi.fish}";
  };
}
