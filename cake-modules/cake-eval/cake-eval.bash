declare root

# Usage:
#   cake-eval --expr <expr1>
#
# Options:
#   -h, --help  Show this help

declare expr1
eval "$(docopts -G '' -h "$(sed --quiet '/# Usage/,/^[^#]/ {s/^# //p}' "$0")" : "$@")"

# shellcheck disable=SC2016
nix-instantiate --read-write-mode --eval --expr --json --strict '
let
  inherit (import <nixpkgs> {}) pkgs lib;
  inherit (
    let
      self = lib.evalModules {
        modules = [ '"$root"'/cake.nix ];
        specialArgs = {
          self = self.config;
          root = '"$root"';
        };
      };
    in
    self
  ) config options;
in
if builtins.isFunction ('"$expr1"')
  then ('"$expr1"') { inherit config options; }
  else '"$expr1"
