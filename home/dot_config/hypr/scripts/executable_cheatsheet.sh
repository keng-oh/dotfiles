#!/usr/bin/env bash
# ショートカットの一覧を wofi に出す(文字を打つと絞り込める)。
# - このPC: hyprctl binds の description から作るので、hyprland.lua と常に一致する
# - それ以外: ~/.config/hypr/cheatsheets/<名前>.tsv(キー<TAB>説明)。
#   ファイルを足せば選択肢に増える
set -euo pipefail

dir="$HOME/.config/hypr/cheatsheets"
pc="このPC"

# 選択履歴で並びが変わらないよう毎回消す(window-switcher.sh と同じ理由)
cache="${XDG_RUNTIME_DIR:-/tmp}/wofi-cheatsheet"
if pkill -f -- "--cache-file $cache" 2>/dev/null; then
  exit 0
fi

menu() {
  rm -f "$cache"
  wofi --dmenu --prompt "$1" --width "$2" --height "$3" --no-actions --insensitive \
    --location center --define allow_markup=false --define single_click=true \
    --cache-file "$cache"
}

pc_binds() {
  hyprctl binds -j | jq -r '
    def has($bit): (. / $bit | floor) % 2 == 1;
    .[] | select(.has_description)
    | .modmask as $m
    | ([ if $m | has(64) then "Super" else empty end,
         if $m | has(4)  then "Ctrl"  else empty end,
         if $m | has(8)  then "Alt"   else empty end,
         if $m | has(1)  then "Shift" else empty end,
         .key ] | join(" + ")) + "\t" + .description'
}

names() {
  printf '%s\n' "$pc"
  for f in "$dir"/*.tsv; do
    [ -e "$f" ] && basename "$f" .tsv
  done
}

name=${1:-$(names | menu "どのショートカット?" 360 260)} || exit 0
[ -z "$name" ] && exit 0

if [ "$name" = "$pc" ]; then
  rows=$(pc_binds)
else
  rows=$(grep -vE '^(#|$)' "$dir/$name.tsv")
fi

# 見るための一覧なので、選んでも何もしない
awk -F'\t' '{ printf "%-28s %s\n", $1, $2 }' <<<"$rows" | menu "$name" 820 720 >/dev/null || true
