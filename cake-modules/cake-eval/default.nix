{
  config._cake.cake-cli.commands.eval = (import <nixpkgs> { }).callPackage ./package.nix { };
}
