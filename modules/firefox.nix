{
  flake = {
    nixosModules.firefox.programs.firefox.enable = true;
    homeModules.firefox = {config, ...}: {
      programs.firefox = {
        enable = true;
        configPath = "${config.xdg.configHome}/mozilla/firefox";
      };
    };
  };
  deployments = {
    nixosModules.firefox = [
      "claudius"
      "panza"
      "sebastiao"
    ];
    homeModules.firefox = [
      "kerry"
      "erika"
      "julie"
    ];
  };
}
