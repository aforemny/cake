{
  config._cake.cake-cli.commands.repl = (import <nixpkgs> { }).callPackage ./package.nix { };
}
