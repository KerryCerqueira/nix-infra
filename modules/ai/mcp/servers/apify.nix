{...}: {
  flake = {
    nixosModules.mcp = {
      sops.secrets."mcp/apify" = {
        sopsFile = ./secrets/claudius/apify.key;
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
      programs.mcp.servers.apify = {
        args = [
          "--transport=streamablehttp"
          "https://mcp.apify.com"
        ];
        command = let
          keyPath = osConfig.sops.secrets."mcp/apify".path;
        in
          lib.getExe
          (
            pkgs.writeShellScriptBin
            "apify-mcp-wrapped"
            ''
              export API_ACCESS_TOKEN="$(cat ${keyPath})"
              exec ${lib.getExe pkgs.mcp-proxy} "$@"
            ''
          );
      };
    };
  };
}
