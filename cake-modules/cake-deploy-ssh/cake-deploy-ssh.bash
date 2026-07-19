# Usage:
#   cake-deploy-ssh [--boot | --test] --target <target1> --expr <expr1>
#
# Options:
#   -h, --help  Show this help

declare boot
declare test
declare target1
declare expr1
eval "$(docopts -G '' -h "$(sed --quiet '/^# Usage:/,/^[^#]/ { s/^# //p }' "$0")" : "$@")"

system=$(cake build --expr "$expr1")

nix-copy-closure --to "$target1" "$system"

runHook() {
  if declare -F "$1" >/dev/null 2>&1; then
    "$@"
  fi
}

runHook postCopyClosure

if [[ "$test" != true ]]; then
  ssh "$target1" nix-env --profile /nix/var/nix/profiles/system --set "$system"
fi
# shellcheck disable=SC2029
ssh "$target1" "$system"/bin/switch-to-configuration "$(
  if [[ "$boot" = true ]]; then
    echo boot
  elif [[ "$test" = true ]]; then
    echo test
  else
    echo switch
  fi
)"
