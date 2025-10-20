{
  pkgs ? import <nixpkgs> { },
  topLevel,
}:
let
  inherit (pkgs) lib;
  inherit
    (
      let
        self = lib.evalModules {
          modules = [ "${topLevel}/cake.nix" ];
          specialArgs = {
            self = self.config;
            root = topLevel;
          };
        };
      in
      self
    )
    config
    options
    ;
in
{
  inherit config options;
}
