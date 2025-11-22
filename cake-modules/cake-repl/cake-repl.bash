declare lib root

# Usage:
#   cake-repl
#
# Options:
#   -h, --help  Show this help

eval "$(docopts -G '' -h "$(sed --quiet '/# Usage/,/^[^#]/ {s/^# //p}' "$0")" : "$@")"

# shellcheck disable=SC2016
nix repl --argstr topLevel "$root" --file "$lib"
