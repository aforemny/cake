{
  config,
  lib,
  options,
  pkgs,
  ...
}:
{
  options._cake.cake-cli.cake-deploy = {
    commands = lib.mkOption {
      type = lib.types.attrsOf lib.types.package;
      default = { };
    };
    top = lib.mkOption {
      type = lib.types.package;
      default = pkgs.symlinkJoin {
        name = "cake-deploy-commands";
        paths = lib.attrValues config._cake.cake-cli.cake-deploy.commands;
      };
    };
    postCopyClosure = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
    };
  };
  config = lib.mkIf (options._cake ? "cake-cli") {
    _cake.cake-cli.commands.deploy = pkgs.callPackage ./package.nix {
      cake-deploy-commands = config._cake.cake-cli.cake-deploy.top;
    };
  };
}
