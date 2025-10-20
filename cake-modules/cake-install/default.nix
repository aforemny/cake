{
  lib,
  options,
  ...
}:
{
  config = lib.mkIf (options._cake ? "cake-cli") {
    _cake.cake-cli.commands.install = (import <nixpkgs> { }).callPackage ./package.nix { };
  };
}
