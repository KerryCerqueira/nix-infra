{config, ...}: let
  uid = config.flake.lib.constants.uids.kerry;
in {
  flake.nixosModules.kerry-panza = {
    users.users.kerry = {inherit uid;};
  };
  deployments.nixosModules.kerry-panza = ["panza"];
}
