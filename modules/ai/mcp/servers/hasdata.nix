{...}: {
  flake = {
    nixosModules.mcp = {
      sops.secrets."mcp/hasdata" = {
        sopsFile = ./secrets/claudius/hasdata.key;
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
    }: let
      apis = [
        "zillow"
        "redfin"
      ];
      url =
        "https://mcp.hasdata.com/mcp?apis="
        + lib.concatStringsSep "," apis;
    in {
      programs.mcp.servers.hasdata = {
        args = [url];
        command = let
          keyPath = osConfig.sops.secrets."mcp/hasdata".path;
        in
          lib.getExe
          (
            pkgs.writeShellScriptBin
            "hasdata-mcp-wrapped"
            ''
              exec ${lib.getExe pkgs.mcp-proxy} \
                --transport streamablehttp \
                --headers x-api-key "$(cat ${keyPath})" \
                "$@"
            ''
          );
      };
    };
  };
}
