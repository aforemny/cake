{
  config,
  lib,
  options,
  pkgs,
  ...
}:
{
  options._cake.cake-cli.cake-run-vm = {
    preStart = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
    };
  };

  config = lib.mkIf (options._cake ? "cake-cli") {
    _cake.cake-cli.commands.run-vm = pkgs.callPackage ./package.nix {
      inherit (config._cake.cake-cli.cake-run-vm) preStart;
    };
  };
}
