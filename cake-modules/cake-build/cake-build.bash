declare lib root

# Usage:
#   cake-build [(--argstr <name> <value>)...] [--expr] <attrPath>
#
# Options:
#   -h, --help  Show this help

declare argstr
declare attrPath
declare expr
declare -a name
declare -a value
eval "$(docopts -G '' -h "$(sed --quiet '/^# Usage:/,/^[^#]/ { s/^# //p }' "$0")" : "$@")"

declare -a args
for i in $(seq 0 "$((argstr - 1))"); do
  args+=(--argstr "${name[$i]}" "${value[$i]}")
done

if [[ "$expr" = true ]]; then
  nix-build "${args[@]}" --expr '
let
  inherit (import '"$lib"' { topLevel = toString '"$root"'; }) config options;
in
'"$attrPath"
else
  nix-build "${args[@]}" --argstr attrPath "$attrPath" --expr '
let
  inherit (import '"$lib"' { topLevel = toString '"$root"'; }) config options;
in
{ attrPath
}:
let
  inherit (import <nixpkgs/lib>)
    getAttrFromPath
    splitString
    ;
in
getAttrFromPath (splitString "." attrPath) config.outputs
  '
fi
