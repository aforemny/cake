# Usage:
#   cake-deploy [--boot | --test] <nixosConfiguration>
#
# Options:
#   -h, --help  Show this help

declare nixosConfiguration
declare boot
declare test
eval "$(docopts -G '' -h "$(sed --quiet '/^# Usage:/,/^[^#]/ { s/^# //p }' "$0")" : "$@")"

args=()
if [[ "$boot" = true ]]; then
  args+=(--boot)
fi
if [[ "$test" = true ]]; then
  args+=(--test)
fi

# shellcheck disable=SC2016
cake eval \
  --argstr nixosConfiguration "$nixosConfiguration" \
  --expr '
{ nixosConfiguration }:
let
  inherit (import <nixpkgs/lib>) escapeShellArg mapAttrsToList;
in
mapAttrsToList
  (name: value: "${escapeShellArg name} ${escapeShellArg value}")
  config.nixosConfigurations.${nixosConfiguration}.deployment
' |
jq --raw-output .[] |
while IFS=' ' read -r cmd _; do
  if cake-deploy-"$cmd" "${args[@]}" "$nixosConfiguration"; then
    exit 0
  fi
done

exit 1
