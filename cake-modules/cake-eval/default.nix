{ pkgs, ... }:
{
  config._cake.cake-cli.commands.eval = pkgs.callPackage ./package.nix { };
}
