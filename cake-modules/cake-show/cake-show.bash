# Usage:
#   cake show
#
# Options:
#   -h, --help  Show this help

# shellcheck disable=SC2016
cake eval --expr '
let
  lib = import <nixpkgs/lib>;
  attrNames = builtins.attrNames config;
in
lib.concatLines (
  lib.concatMap
    (attrName:
      ["- ${attrName}"]
      ++ lib.map (string: "  - ${string}") (config._cake.show.${attrName} or [])
    )
    (lib.filter (attrName: !(lib.hasPrefix "_" attrName)) attrNames))
' |
jq --raw-output
