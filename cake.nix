{ self, ... }:
{
  imports = [
    ./cake-modules/cake-build
    ./cake-modules/cake-cli
    ./cake-modules/cake-deploy
    ./cake-modules/cake-deploy-ssh
    ./cake-modules/cake-eval
    ./cake-modules/cake-install
    ./cake-modules/cake-show
    ./cake-modules/nixos-configurations
    ./cake-modules/nixos-profiles
    ./cake-modules/overlays
    ./cake-modules/sources-npins
  ];
  nixosConfigurations = {
    duet = {
      configuration = import ./nixos-configurations/duet/configuration.nix;
      deployment.ssh = "root@192.168.178.175";
    };
    r410 = {
      configuration = import ./nixos-configurations/r410/configuration.nix;
      deployment.ssh = "root@192.168.178.185";
    };
  };
}
