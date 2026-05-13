{
  config,
  lib,
  options,
  pkgs,
  ...
}:
{
  options._cake.cake-cli.cake-install = {
    preInstall = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
    };
  };
  config = lib.mkIf (options._cake ? "cake-cli") {
    _cake.cake-cli.commands.install = pkgs.callPackage ./package.nix {
      inherit (config._cake.cake-cli.cake-install) preInstall;
    };
  };
}
