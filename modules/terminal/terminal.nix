top @ {...}: {
  flake = {
    nixosModules.terminal = {
      config,
      pkgs,
      ...
    }: {
      imports = with top.config.flake.nixosModules; [fish];
      users.defaultUserShell = config.programs.fish.package;
    };
    homeModules.terminal = {pkgs, ...}: {
      home.packages = with pkgs; [
        git
        tldr
        dust
        fd
        ripgrep
        sshfs
        tmux
        timg
      ];
    };
  };
  deployments = {
    nixosModules.terminal = [
      "claudius"
      "napoleon"
      "panza"
      "sebastiao"
    ];
    homeModules.terminal = [
      "erika"
      "kerry"
      "jovianUser"
    ];
  };
}
