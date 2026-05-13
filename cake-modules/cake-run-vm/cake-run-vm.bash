# Usage:
#   cake-run-vm <nixosConfiguration>
#
# Options:
#   -h, --help  Show this help

declare nixosConfiguration
eval "$(docopts -G '' -h "$(sed --quiet '/^# Usage:/,/^[^#]/ { s/^# //p }' "$0")" : "$@")"

runHook() {
  if declare -F "$1" >/dev/null 2>&1; then
    "$@"
  fi
}

tmp=$(mktemp -d)
readonly tmp
trap 'rm -rf "$tmp"' EXIT
runHook preStart

# shellcheck disable=SC2016
"$(
cake build \
  --argstr nixosConfiguration "$nixosConfiguration" \
  --expr '
{ nixosConfiguration }: config.systems.${nixosConfiguration}.config.system.build.vm
')"/bin/run-"${nixosConfiguration}"-vm
