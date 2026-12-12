#!/usr/bin/env bash

set -uo pipefail

cfg_dir="$(dirname "$(realpath "$0")")/cfg"

case "$(uname -s)" in
  "Linux")  ddnet_dir="$HOME/.local/share/ddnet" ;;
  "Darwin") ddnet_dir="$HOME/Library/Application Support/DDNet" ;;
esac

for file in "settings_ddnet.cfg" "settings_tclient.cfg"; do
    declared_file="$cfg_dir/$file"
    live_file="$ddnet_dir/$file"

    diff -u --color=always \
      --label "declared/$file" --label "live/$file" \
      <(sort "$declared_file") <(sort "$live_file")
done
