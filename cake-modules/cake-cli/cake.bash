#! /usr/bin/env bash

showHelp() {
  echo Usage:
  cake eval --expr '
lib.map lib.getExe (lib.attrValues config._cake.cake-cli.commands)
  ' |
  jq --raw-output .[] |
  while read -r path; do
    sed --quiet '/# Usage:/,/\(^#$\|^[#]\)/ { s/# //p }' "$path" |
    tail --lines +2 |
    sed 's/cake-/cake /'
  done
}

if [[ $# -eq 0 ]]; then
  showHelp
  exit 1
fi

cmd=$1; shift
exec cake-"$cmd" "$@"
