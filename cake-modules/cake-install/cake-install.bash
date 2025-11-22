# Usage:
#   cake-install <nixosConfiguration>
#
# Options:
#   -h, --help  Show this help

declare nixosConfiguration
eval "$(docopts -G '' -h "$(sed --quiet '/^# Usage:/,/^[^#]/ { s/^# //p }' "$0")" : "$@")"

target=$(
  # shellcheck disable=SC2016
  cake eval \
    --argstr nixosConfiguration "$nixosConfiguration" \
    --expr '
{ nixosConfiguration }:
config.nixosConfigurations.${nixosConfiguration}.deployment.ssh
    ' |
  jq --raw-output
)
readarray -t storePaths < <(
  # shellcheck disable=SC2016
  cake eval \
    --argstr nixosConfiguration "$nixosConfiguration" \
    --expr '
{ nixosConfiguration }:
let
  inherit (
    config.outputs.nixosConfigurations.${nixosConfiguration}.config.system.build
  ) diskoScript toplevel;
in
[ diskoScript toplevel ]
  ' |
  jq --raw-output .[]
)
nixos-anywhere --target-host "$target" --store-paths "${storePaths[@]}"
