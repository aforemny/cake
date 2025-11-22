# Usage:
#   cake-build <attrPath>
#
# Options:
#   -h, --help  Show this help

declare attrPath
eval "$(docopts -G '' -h "$(sed --quiet '/^# Usage:/,/^[^#]/ { s/^# //p }' "$0")" : "$@")"

cake eval --argstr attrPath "$attrPath" --expr '
{ attrPath
}:
let
  inherit (import <nixpkgs/lib>)
    getAttrFromPath
    splitString
    ;
in
getAttrFromPath (splitString "." attrPath) config.outputs
' |
jq --raw-output
