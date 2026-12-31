{...}: {
  flake = {
    nixosModules.mcp = {
      sops.secrets."mcp/brightdata" = {
        sopsFile = ./secrets/claudius/brightdata.key;
        format = "binary";
        owner = "kerry";
        mode = "0400";
      };
    };
    homeModules.mcp = {
      osConfig,
      pkgs,
      lib,
      ...
    }: {
      programs.mcp.servers.brightdata = {
        args = ["--transport=streamablehttp"];
        command = let
          keyPath = osConfig.sops.secrets."mcp/brightdata".path;
        in
          lib.getExe
          (
            pkgs.writeShellScriptBin
            "brightdata-mcp-wrapped"
            ''
              exec ${lib.getExe pkgs.mcp-proxy} "$@" \
                "https://mcp.brightdata.com/mcp?token=$(cat ${keyPath})"
            ''
          );
      };
    };
  };
}
