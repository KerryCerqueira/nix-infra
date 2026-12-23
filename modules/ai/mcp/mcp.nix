{
  config,
  lib,
  ...
}: {
  flake = {
    nixosModules =
      lib.genAttrs [
        "claudius"
      ]
      (
        _: {imports = [config.flake.nixosModules.mcp];}
      );
    homeModules.mcp = {
      config,
      pkgs,
      lib,
      ...
    }: {
      programs = {
        mcp.enable = true;
        opencode.enableMcpIntegration = true;
      };
    };
  };
  deployments = {
    homeModules.mcp = [
      "kerry-claudius"
    ];
    nixosModules.mcp = [
      "claudius"
    ];
  };
}
