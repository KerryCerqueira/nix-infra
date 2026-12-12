{inputs, ...}: let
  sops-common.sops = {
    age.sshKeyPaths = ["/etc/ssh/ssh_host_ed25519_key"];
  };
in {
  flake.nixosModules = {
    sops-unstable.imports = [
      sops-common
      inputs.sops-nix.nixosModules.sops
    ];
    sops-stable.imports = [
      sops-common
      inputs.sops-nix-stable.nixosModules.sops
    ];
    panza = {lib, ...}: {
      sops.age.keyFile = lib.mkForce "/etc/age/panza.age";
    };
  };
  deployments.nixosModules = {
    sops-unstable = [
      "napoleon"
      "sebastiao"
    ];
    sops-stable = [
      "claudius"
      "mushu"
      "panza"
    ];
  };
}
