{...}: {
  flake.lib.wrapperModules.fish = {
    config,
    lib,
    pkgs,
    wlib,
    ...
  }: let
    functionsDir = "${placeholder config.outputName}/functions";
  in {
    imports = [wlib.wrapperModules.fish];
    options = {
      functionFiles = lib.mkOption {
        type = lib.types.attrsOf (wlib.types.file pkgs);
        default = {};
        example = lib.literalExpression ''
          {
            ll.path = ./src/functions/ll.fish;
            fish_greeting.content = "function fish_greeting; end";
          }
        '';
        description = ''
          Autoloaded fish functions, keyed by function name. Each entry is
          installed as `functions/<name>.fish` in the wrapper's output, and that
          directory is prepended to `fish_function_path`, so fish sources a file
          only when the function is first called or queried.
        '';
      };
      tools = lib.mkOption {
        type = lib.types.lazyAttrsOf (lib.types.package // {merge = lib.options.mergeEqualOption;});
        default = {};
      };
    };
    config = lib.mkMerge [
      {
        runtimePkgs = map (data: {
          inherit data;
          prefix = true;
        }) (lib.attrValues config.tools);
        configFile.content = lib.mkBefore (lib.concatMapStrings
          (p: "set -a fish_complete_path ${p}/share/fish/vendor_completions.d\n")
          (lib.attrValues config.tools));
      }
      (lib.mkIf (config.functionFiles != {}) {
        buildCommand.functionFiles.data = ''
          mkdir -p ${functionsDir}
          ${lib.concatStringsSep "\n" (lib.mapAttrsToList (
              name: f: "cp ${f.path} ${functionsDir}/${lib.escapeShellArg "${name}.fish"}"
            )
            config.functionFiles)}
        '';
        configFile.content = lib.mkBefore "set -p fish_function_path ${functionsDir}";
      })
    ];
  };
}
