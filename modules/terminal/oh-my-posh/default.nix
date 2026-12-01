{...}: {
  flake.homeModules.oh-my-posh = {
    pkgs,
    lib,
    ...
  }: {
    programs.oh-my-posh = {
      enable = true;
      settings = builtins.fromJSON (
        builtins.readFile ./src/config.json
      );
      package =
        (pkgs.oh-my-posh.override {buildGoModule = pkgs.buildGo127Module;}).overrideAttrs
        (final: prev: {
          version = "33.2.0";
          src = pkgs.fetchFromGitHub {
            owner = "jandedobbeleer";
            repo = "oh-my-posh";
            tag = "v${final.version}";
            hash = "sha256-XpkBrQ7oEFqF0hFnnISz8BaAu/LfdICHPHmGjgGvGqI=";
          };
          vendorHash = "sha256-Oq5S3zlhryG22dM03ymEtammorrdg+TGNcml2/21OEY=";
        });
    };
  };
}
