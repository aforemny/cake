{
  pkgs ? import <nixpkgs> { },
  topLevel,
}:
let
  inherit (pkgs) lib;
  self = lib.evalModules {
    modules = [ "${topLevel}/cake.nix" ];
    specialArgs = {
      self = self.config;
      root = topLevel;
    };
  };
in
self
