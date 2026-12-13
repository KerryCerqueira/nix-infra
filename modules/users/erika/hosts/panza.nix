{config, ...}: let
  uid = config.flake.lib.constants.uids.erika;
in {
  flake.nixosModules.erika-panza = {
    users.users.erika = {inherit uid;};
  };
  deployments.nixosModules.erika-panza = ["panza"];
}
