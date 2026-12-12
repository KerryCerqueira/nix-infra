{config, ...}: let
  wrappers = config.flake.wrappers;
in {
  flake.wrappers.bat = {wlib, ...}: {
    imports = [wlib.wrapperModules.bat];
  };

  flake.wrappers.fish = {config, pkgs, lib, ...}: {
    tools.bat = wrappers.bat.wrap {inherit pkgs;};
    env.MANPAGER = "${lib.getExe config.tools.bat} -plman";
  };
}
