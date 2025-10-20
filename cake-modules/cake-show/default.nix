{ options, lib, ... }:
{
  options._cake.show = lib.mkOption {
    type = lib.types.attrsOf (lib.types.listOf lib.types.str);
  };
  config = lib.mkIf (options._cake ? "cake-cli") {
    _cake.cake-cli.commands.show = (import <nixpkgs> { }).callPackage ./package.nix { };
  };
}
