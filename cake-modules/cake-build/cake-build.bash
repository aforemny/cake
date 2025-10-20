# Usage:
#   cake-build <nixosConfiguration>
#
# Options:
#   -h, --help  Show this help

declare nixosConfiguration
eval "$(docopts -G '' -h "$(sed --quiet '/^# Usage:/,/^[^#]/ { s/^# //p }' "$0")" : "$@")"

cake eval --expr '
{ config, ... }:
  (import <nixpkgs/nixos/lib/eval-config.nix> {
    modules = [ config.nixosConfigurations.'"$nixosConfiguration"'.configuration ];
    inherit (config._cake.nixosConfigurations) specialArgs;
  }).config.system.build.toplevel
' | jq --raw-output
