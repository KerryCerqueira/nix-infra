{inputs, ...}: {
  flake.nixosModules = {
    filesystem-unstable.imports = [inputs.disko.nixosModules.disko];
    filesystem-stable.imports = [inputs.disko-stable.nixosModules.disko];
  };
  deployments.nixosModules = {
    filesystem-unstable = [
      "napoleon"
      "sebastiao"
    ];
    filesystem-stable = [
      "claudius"
      "mushu"
      "panza"
    ];
  };
}
