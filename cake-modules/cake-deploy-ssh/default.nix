{ config, lib, ... }:
{
  options.nixosConfigurations = lib.mkOption {
    type = lib.types.lazyAttrsOf (
      lib.types.submodule {
        options.deployment = lib.mkOption {
          type = lib.types.submodule {
            options.ssh = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
            };
          };
        };
      }
    );
  };
  config._cake.cake-cli.cake-deploy.commands.ssh = (import <nixpkgs> { }).callPackage ./package.nix {
    inherit (config._cake.cake-cli.cake-deploy) postCopyClosure;
  };
}
