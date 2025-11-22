{
  pkgs ? import sources.nixpkgs { },
  sources ? import ./npins,
}:
let
  inherit (pkgs) lib;
  cake-cli = pkgs.callPackage ./cake-modules/cake-cli/package.nix {
    cake-commands =
      (import ./cake-modules/cake-cli/lib.nix {
        inherit pkgs;
        topLevel = ./.;
      }).config._cake.cake-cli.top;
  };
  treefmt-nix = (import sources.treefmt-nix).mkWrapper pkgs {
    projectRootFile = "cake.nix";
    programs = {
      nixfmt.enable = true;
      shellcheck.enable = true;
    };
  };
in
pkgs.mkShell {
  buildInputs = with pkgs; [
    cake-cli
    treefmt-nix
  ];
}
