{config, ...}: let
  wrappers = config.flake.wrappers;
in {
  flake.wrappers.eza = {
    lib,
    wlib,
    ...
  }: {
    imports = [wlib.wrapperModules.eza];
    # env.EZA_CONFIG_DIR = lib.mkForce "${./src}";
  };

  flake.wrappers.fish = {
    pkgs,
    lib,
    ...
  }: {
    tools.eza = wrappers.eza.wrap {inherit pkgs;};
    tools.moor = lib.mkDefault pkgs.moor;
    configFile.content = "source ${./src/conf.d/eza.fish}";
  };
}
