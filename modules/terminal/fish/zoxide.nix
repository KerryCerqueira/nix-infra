{
  flake.wrappers.fish = {
    pkgs,
    lib,
    ...
  }: {
    tools.zoxide = pkgs.zoxide;
    tools.fzf = lib.mkDefault pkgs.fzf;
    configFile.content = "source ${./src/conf.d/zoxide.fish}";
  };
}
