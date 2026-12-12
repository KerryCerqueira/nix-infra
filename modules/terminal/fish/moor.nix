{config, ...}: let
  wrappers = config.flake.wrappers;
in {
  flake.wrappers.moor = {pkgs, wlib, ...}: {
    imports = [wlib.modules.default];
    package = pkgs.moor;
    # env.MOOR = "--statusbar=bold --no-linenumbers";
  };

  flake.wrappers.fish = {config, pkgs, lib, ...}: {
    tools.moor = wrappers.moor.wrap {inherit pkgs;};
    env.PAGER = lib.getExe config.tools.moor;
  };
}
