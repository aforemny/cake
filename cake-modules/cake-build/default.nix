{
  config._cake.cake-cli.commands.build = (import <nixpkgs> { }).callPackage ./package.nix { };
}
