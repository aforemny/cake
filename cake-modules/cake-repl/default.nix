{ pkgs, ... }:
{
  config._cake.cake-cli.commands.repl = pkgs.callPackage ./package.nix { };
}
