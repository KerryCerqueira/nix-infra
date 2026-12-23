{
  flake.homeModules.antigravity = {pkgs, ...}: {
    home.packages = [pkgs.antigravity-hub];
    programs.antigravity-cli = {
      enable = true;
      enableMcpIntegration = true;
      mutableSettings = true;
    };
  };
  deployments.homeModules.antigravity = [
    "kerry-claudius"
    "erika-panza"
  ];
}
