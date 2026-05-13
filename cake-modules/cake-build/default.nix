{ pkgs, ... }:
{
  config._cake.cake-cli.commands.build = pkgs.callPackage ./package.nix { };
}
