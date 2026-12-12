{
  flake.wrappers.fish = {
    pkgs,
    lib,
    ...
  }: {
    tools = {
      fzf = lib.mkDefault pkgs.fzf;
      fd = lib.mkDefault pkgs.fd;
      bat = lib.mkDefault pkgs.bat;
      ns = pkgs.writeShellApplication {
        name = "ns";
        runtimeInputs = with pkgs; [fzf nix-search-tv];
        text = builtins.readFile "${pkgs.nix-search-tv.src}/nixpkgs.sh";
      };
    };
    configFile.content = ''
      source ${./src/conf.d/fzf.fish}
      source ${./src/conf.d/fifc.fish}
    '';
    plugins = with pkgs.fishPlugins; [
      fzf-fish
      fifc
    ];
  };
}
