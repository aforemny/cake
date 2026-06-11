# Usage:
#   cake-repl
#
# Options:
#   -h, --help  Show this help

eval "$(docopts -G '' -h "$(sed --quiet '/# Usage/,/^[^#]/ {s/^# //p}' "$0")" : "$@")"

nix repl -f default.nix
