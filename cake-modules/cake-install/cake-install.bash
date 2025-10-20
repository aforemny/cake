# Usage:
#   cake-install <nixosConfiguration>
#
# Options:
#   -h, --help  Show this help

declare nixosConfiguration
eval "$(docopts -G '' -h "$(sed --quiet '/^# Usage:/,/^[^#]/ { s/^# //p }' "$0")" : "$@")"

target=$(
  cake eval \
    --expr config.nixosConfigurations."$nixosConfiguration".deployment.ssh |
  jq --raw-output
)
readarray -t storePaths < <(
  cake eval --expr '
  { config, ... }:
    let
      inherit (
          (import <nixpkgs/nixos/lib/eval-config.nix> {
            modules = [ config.nixosConfigurations.'"$nixosConfiguration"'.configuration ];
            inherit (config._cake.nixosConfigurations) specialArgs;
          }).config.system.build
        ) diskoScript toplevel;
    in
    [ diskoScript toplevel ]
  ' |
  jq --raw-output .[]
)
nixos-anywhere --target-host "$target" --store-paths "${storePaths[@]}"
