# Usage:
#   cake-deploy-ssh [--boot | --test] <nixosConfiguration>
#
# Options:
#   -h, --help  Show this help

declare nixosConfiguration
declare boot
declare test
eval "$(docopts -G '' -h "$(sed --quiet '/^# Usage:/,/^[^#]/ { s/^# //p }' "$0")" : "$@")"

system=$(
  cake build \
    nixosConfigurations."$nixosConfiguration".config.system.build.toplevel
)
target=$(
  # shellcheck disable=SC2016
  cake eval \
    --argstr nixosConfiguration "$nixosConfiguration" \
    --expr '
    { nixosConfiguration
    }:
    config.nixosConfigurations.${nixosConfiguration}.deployment.ssh
    ' |
  jq --raw-output
)

nix-copy-closure --to "$target" "$system"

runHook() {
  if declare -F "$1" >/dev/null 2>&1; then
    "$@"
  fi
}

runHook postCopyClosure

if [[ ! "$test" = true ]]; then
  ssh "$target" nix-env --profile /nix/var/nix/profiles/system --set "$system"
fi
# shellcheck disable=SC2029
ssh "$target" "$system"/bin/switch-to-configuration "$(
  if [[ "$boot" = true ]]; then
    echo boot
  elif [[ "$test" = true ]]; then
    echo test
  else
    echo switch
  fi
)"
