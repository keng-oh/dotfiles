#!/usr/bin/env bash
# AI とのチャットを、今の画面に重ねて出し入れする(特殊ワークスペースを使う)。
# 使い方: ai-toggle.sh desktop | code
set -euo pipefail

case "${1:-desktop}" in
  desktop) ws=ai;      class=com.anthropic.Claude; cmd=(claude-desktop) ;;
  code)    ws=ai-code; class=ai-code;              cmd=(wezterm start --always-new-process --class ai-code --cwd "$HOME" -- claude) ;;
  *) echo "使い方: $0 desktop|code" >&2; exit 2 ;;
esac

# 「アドレス ワークスペース名」を返す。無ければ空
find_window() {
  hyprctl clients -j | jq -r --arg c "$class" \
    'first(.[] | select(.class == $c)) | "\(.address) \(.workspace.name)"'
}

win=$(find_window)
if [ -z "$win" ]; then
  setsid -f "${cmd[@]}" >/dev/null 2>&1
  # 起動を最大20秒待つ
  for _ in $(seq 100); do
    sleep 0.2
    win=$(find_window)
    [ -n "$win" ] && break
  done
  if [ -z "$win" ]; then
    notify-send "AIチャット" "${cmd[0]} のウィンドウが開きませんでした"
    exit 1
  fi
fi

read -r addr current <<<"$win"
if [ "$current" != "special:$ws" ]; then
  hyprctl dispatch "hl.dsp.window.move({ workspace = \"special:$ws\", window = \"address:$addr\", follow = false })" >/dev/null
  # 移動だけで表示された場合は、下の切り替えで隠してしまわないよう終える
  if hyprctl monitors -j | jq -e --arg w "special:$ws" 'any(.[]; .specialWorkspace.name == $w)' >/dev/null; then
    exit 0
  fi
fi
hyprctl dispatch "hl.dsp.workspace.toggle_special(\"$ws\")" >/dev/null
