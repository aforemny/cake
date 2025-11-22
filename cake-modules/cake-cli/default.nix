{ config, lib, ... }:
{
  options._cake.cake-cli = {
    commands = lib.mkOption {
      type = lib.types.attrsOf lib.types.package;
      default = { };
    };
    top = lib.mkOption {
      type = lib.types.package;
      default = (import <nixpkgs> { }).symlinkJoin {
        name = "cake-commands";
        paths = lib.attrValues config._cake.cake-cli.commands;
      };
    };
  };
  config.overlays.cake-cli = (
    self: super: {
      cake-cli = self.callPackage ./package.nix { };
    }
  );
}
