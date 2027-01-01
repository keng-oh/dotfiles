#!/usr/bin/env bash
# 未適用のパッケージ更新(公式 + AUR)の件数を waybar 用 JSON で出力する。
# 0件のとき、調べられなかったときは空を返して非表示にする。
set -uo pipefail

list=$({ checkupdates; paru -Qua; } 2>/dev/null | grep .)
[ -z "$list" ] && { echo '{"text": ""}'; exit 0; }

count=$(wc -l <<<"$list")
tooltip=$(head -25 <<<"$list")
[ "$count" -gt 25 ] && tooltip+=$'\n'"…ほか $((count - 25)) 件"

jq -cn --arg n "$count" --arg l "$tooltip" \
  '{text: "󰚰\n\($n)", class: "pending", tooltip: ("更新 \($n) 件\n\n" + $l | @html)}'
