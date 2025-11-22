declare lib root

# Usage:
#   cake-eval [(--argstr <name> <value>)...] --expr <expr1>
#
# Options:
#   -h, --help  Show this help

declare argstr
declare expr1
declare -a name
declare -a value
eval "$(docopts -G '' -h "$(sed --quiet '/# Usage/,/^[^#]/ {s/^# //p}' "$0")" : "$@")"

declare -a args
for i in $(seq 0 "$((argstr - 1))"); do
  args+=(--argstr "${name[$i]}" "${value[$i]}")
done
args+=(
  --read-write-mode
  --eval
  --expr
  --json
  --strict
)
nix-instantiate "${args[@]}" --expr '
let
  inherit (import '"$lib"' { topLevel = toString '"$root"'; }) config options;
in
'"$expr1"
