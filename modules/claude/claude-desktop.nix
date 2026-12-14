{moduleWithSystem, ...}: {
  flake.homeModules.claude-desktop = moduleWithSystem (
    perSystem @ {
      inputs',
      config,
    }: {
      pkgs,
      lib,
      config,
      ...
    }: let
      claude-desktop = inputs'.claude-desktop.packages.default.override {
        inherit (perSystem.config.packages) gnome-portal-bridge;
      };
      claude-desktop-exe = lib.getExe claude-desktop;
      kbPath =
        "org/gnome/settings-daemon/plugins/media-keys/"
        + "custom-keybindings/claude-desktop";
      mcpServers =
        lib.mapAttrs (
          name: server:
            lib.hm.mcp.transformMcpServer {
              inherit server;
              exclude = ["enabled"];
              extraTransforms = [
                (lib.hm.mcp.wrapEnvFilesCommand {inherit pkgs name;})
              ];
            }
        )
        (lib.filterAttrs
          (_: server: lib.hm.mcp.resolveEnabled server != false)
          config.programs.mcp.servers);
    in {
      home.packages = [claude-desktop];
      home.activation.claudeDesktopConfig = lib.hm.dag.entryAfter ["linkGeneration"] (
        lib.hm.generators.mkImpureConfigMerger {
          inherit pkgs;
          path = "${config.xdg.configHome}/Claude/claude_desktop_config.json";
          staticSettings =
            (pkgs.formats.json {}).generate
            "claude-desktop-config.json"
            {inherit mcpServers;};
          format = "json";
          empty = "{}";
          mode = "600";
          jqOperation = ''
            if ($dynamic | type) == "object" and ($static | type) == "object"
            then $dynamic + $static
            else error("expected JSON objects")
            end
          '';
        }
      );
      dconf.settings = {
        ${kbPath} = {
          name = "Claude Desktop";
          binding = "<Control><Alt>space";
          command = "${claude-desktop-exe} --toggle";
        };
        "org/gnome/settings-daemon/plugins/media-keys".custom-keybindings = [
          "/${kbPath}/"
        ];
      };
    }
  );
  deployments = {
    nixosModules.nix-ld = [
      "claudius"
      "panza"
      "sebastiao"
    ];
    homeModules.claude-desktop = [
      "erika-panza"
      "kerry-claudius"
      "kerry-sebastiao"
    ];
  };
}
