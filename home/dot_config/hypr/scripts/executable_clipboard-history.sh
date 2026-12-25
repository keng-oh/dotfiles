#!/usr/bin/env bash
# クリップボード履歴を一覧から選び、直前のウィンドウへ貼り付ける。
#
# 以前は wtype で1文字ずつ打ち込んでいたが、改行がEnterとして送られる・画像を
# 貼れない・長文が遅いという問題があるため、貼り付けキーを送る方式にしている。
set -euo pipefail

# wofiは選択履歴をキャッシュして、よく選んだ項目を先頭へ繰り上げる。
# 新しい順の並びが崩れるので毎回消す(window-switcher.sh と同じ理由)
cache="${XDG_RUNTIME_DIR:-/tmp}/wofi-clipboard-history"

# 既に開いていれば閉じるだけ(トグル)
if pkill -f -- "--cache-file $cache" 2>/dev/null; then
  exit 0
fi
rm -f "$cache"

# allow_markup を切らないと、< や & を含む履歴がマークアップとして解釈される。
# Escで閉じたときは何もしない(クリップボードを空で上書きしない)
selected=$(cliphist list | env GTK_IM_MODULE=gtk-im-context-simple wofi \
  --dmenu \
  --prompt "clipboard" \
  --width 720 \
  --no-actions \
  --define allow_markup=false \
  --cache-file "$cache") || exit 0
[ -z "$selected" ] && exit 0

# 復号は1回だけにする。コピーした時点で履歴に登録し直されてIDが変わるため、
# 同じ項目をもう一度decodeすると「id not found」になる
content=$(mktemp -p "${XDG_RUNTIME_DIR:-/tmp}")
trap 'rm -f "$content"' EXIT
printf '%s' "$selected" | cliphist decode >"$content"

# テキストは型を明示する。wl-copyの自動判定に任せると、内容によっては
# テキストとして貼れない型になることがある
if [[ "${selected#*$'\t'}" == "[[ binary data "* ]]; then
  wl-copy <"$content"
else
  wl-copy --type text/plain <"$content"
  # Shift+Insertは、端末ではPRIMARYを貼る(WezTerm、VSCodeの統合ターミナル)。
  # どちらを読むアプリでも同じ内容になるよう両方に入れる
  wl-copy --primary --type text/plain <"$content"
fi

# wofiが閉じて元のウィンドウへフォーカスが戻るのを待つ
sleep 0.2

# Ctrl+Vは端末で効かず、Ctrl+Shift+Vは端末以外で効かないことがあるため、
# 両方で通じるShift+Insertを使う
hyprctl dispatch 'hl.dsp.send_shortcut({ mods = "SHIFT", key = "Insert" })' >/dev/null
