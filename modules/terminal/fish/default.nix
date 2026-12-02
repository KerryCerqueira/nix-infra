{...}: {
  flake.nixosModules.fish = {
    programs.fish.enable = true;
  };
  flake.homeModules.fish = {pkgs, ...}: {
    xdg.configFile = {
      "fish/conf.d/" = {
        source = ./src/conf.d;
        recursive = true;
      };
      "fish/functions/" = {
        source = ./src/functions;
        recursive = true;
      };
    };
    home.packages = [
      pkgs.any-nix-shell
      pkgs.zoxide
      (pkgs.writeShellApplication {
        name = "ns";
        runtimeInputs = with pkgs; [fzf nix-search-tv];
        text = builtins.readFile "${pkgs.nix-search-tv.src}/nixpkgs.sh";
      })
    ];
    programs.fish = {
      enable = true;
      plugins = with pkgs.fishPlugins; [
        {
          name = "forgit";
          src = forgit.src;
        }
        {
          name = "fzf-fish";
          src = fzf-fish.src;
        }
        {
          name = "sponge";
          src = sponge.src;
        }
        {
          name = "puffer";
          src = puffer.src;
        }
        {
          name = "fifc";
          src = fifc.src;
        }
      ];
      interactiveShellInit =
        # fish
        ''
          ${pkgs.any-nix-shell}/bin/any-nix-shell fish | source
        '';
    };
  };
}
