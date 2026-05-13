# Usage:
#   cake-install --target <target1> --expr <expr1>
#
# Options:
#   -h, --help  Show this help

declare target1
declare expr1
eval "$(docopts -G '' -h "$(sed --quiet '/^# Usage:/,/^[^#]/ { s/^# //p }' "$0")" : "$@")"

#target=$(
#  # shellcheck disable=SC2016
#  cake eval \
#    --argstr nixosConfiguration "$nixosConfiguration" \
#    --expr '
#{ nixosConfiguration }:
#config.nixosConfigurations.${nixosConfiguration}.deployment.ssh
#    ' |
#  jq --raw-output
#)
readarray -t storePaths < <(
  cake build --expr "let inherit ($expr1) diskoScript toplevel; in [ diskoScript toplevel ]"
)

runHook() {
  if declare -F "$1" >/dev/null 2>&1; then
    "$@"
  fi
}

tmp=$(mktemp -d)
readonly tmp
trap 'rm -rf "$tmp"' EXIT
nixos_anywhere_args=(
  --target-host "$target1"
  --store-paths "${storePaths[@]}"
)
runHook preInstall

nixos-anywhere "${nixos_anywhere_args[@]}"
