{config, ...}: let
  wrappers = config.flake.wrappers;
in {
  flake.wrappers.fish = {pkgs, ...}: {
    tools.oh-my-posh = wrappers.oh-my-posh.wrap {inherit pkgs;};
    configFile.content = "source ${./src/conf.d/oh-my-posh.fish}";
  };
}
