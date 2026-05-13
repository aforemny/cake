{
  config,
  lib,
  pkgs,
  self,
  ...
}:
{
  options = {
    nixosConfigurations = lib.mkOption {
      type = lib.types.lazyAttrsOf (
        lib.types.submodule {
          options = {
            configuration = lib.mkOption {
              type = lib.types.raw;
            };
          };
        }
      );
      default = { };
    };
    _cake.nixosConfigurations.specialArgs = lib.mkOption {
      type = lib.types.attrsOf lib.types.raw;
      default = { };
    };
    outputs.nixosConfigurations = lib.mkOption {
      type = lib.types.attrsOf lib.types.raw;
      default = { };
    };
  };
  config = {
    _cake.show.nixosConfigurations = lib.mapAttrsToList (
      name: nixosConfiguration: "${name}"
    ) self.nixosConfigurations;
    outputs.nixosConfigurations = lib.mapAttrs (
      name: nixosConfiguration:
      import "${pkgs.path}/nixos/lib/eval-config.nix" {
        modules = [ nixosConfiguration.configuration ];
        inherit (config._cake.nixosConfigurations) specialArgs;
      }
    ) self.nixosConfigurations;
  };
}
