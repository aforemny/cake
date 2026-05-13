{
  config,
  lib,
  options,
  pkgs,
  ...
}:
{
  config = lib.mkIf (options._cake ? "cake-cli") {
    _cake.cake-cli.commands.deploy-ssh = pkgs.callPackage ./package.nix {
      inherit (config._cake.cake-cli.cake-deploy) postCopyClosure;
    };
  };
}
