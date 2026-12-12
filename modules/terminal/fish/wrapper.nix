{config, ...}: {
  flake.wrappers.fish = {
    wlib,
    pkgs,
    lib,
    ...
  }: {
    imports = [config.flake.lib.wrapperModules.fish];
    configFile.content = ''
      status is-interactive; and ${lib.getExe pkgs.any-nix-shell} fish | source
      source ${./src/conf.d/bindings.fish}
    '';
    flags."--no-config" = false;
    functionFiles = {
      "fish_greeting".path = ./src/functions/fish_greeting.fish;
      "fish_user_key_bindings".path = ./src/functions/fish_user_key_bindings.fish;
    };
    plugins = with pkgs.fishPlugins; [
      forgit
      sponge
      puffer
    ];
  };
}
