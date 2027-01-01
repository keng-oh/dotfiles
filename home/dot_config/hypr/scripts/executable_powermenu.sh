#!/usr/bin/env bash
# 電源メニュー。上バー右端の電源ボタンのすぐ下に、小さなポップアップで出す。
# もう一度ボタンを押すか、外側をクリックすると閉じる(後者は hyprland.lua 側の処理)。
set -euo pipefail

# 共通の style.css に、このメニューだけの差分(power-style.css)を重ねたもの
style="${XDG_RUNTIME_DIR:-/tmp}/wofi-powermenu.css"

# 選択履歴で並びが変わらないよう毎回消す(window-switcher.sh と同じ理由)
cache="${XDG_RUNTIME_DIR:-/tmp}/wofi-powermenu"
rm -f "$cache"

# 既に開いていれば閉じるだけ(トグル)
if pkill -f -- "--style $style" 2>/dev/null; then
  exit 0
fi
# 開いている間にボタンを押すと、先に hyprland.lua が「外側クリック」として閉じ、
# 直後にこのスクリプトが呼ばれて開き直してしまう。閉じた直後(400ms以内)は開かない
closed="${XDG_RUNTIME_DIR:-/tmp}/wofi-powermenu.closed"
if [ -s "$closed" ] && [ $(($(date +%s%3N) - $(<"$closed"))) -lt 400 ]; then
  exit 0
fi
cat "$HOME/.config/wofi/style.css" "$HOME/.config/wofi/power-style.css" >"$style"

items=(
  "󰌾  ロック"
  "󰍃  ログアウト"
  "󰒲  スリープ"
  "󰜉  再起動"
  "󰐥  シャットダウン"
)

# wofi の位置は、縦バーなどが確保した幅を除いた領域が基準になる。
# メインモニターでも電源ボタンの真下に来るよう、右側の確保幅だけ戻す
reserved=$(hyprctl monitors -j | jq -r 'first(.[] | select(.focused) | .reserved[2]) // 0')

# Esc や外側クリックで閉じたときは空になる(終了コードは 0 のこともある)
selected=$(printf '%s\n' "${items[@]}" | wofi \
  --dmenu \
  --width 210 \
  --lines "${#items[@]}" \
  --no-actions \
  --location top_right \
  --xoffset "$((reserved - 14))" \
  --yoffset 4 \
  --define hide_search=true \
  --define single_click=true \
  --cache-file "$cache" \
  --style "$style") || true

if [ -z "$selected" ]; then
  date +%s%3N >"$closed"
  exit 0
fi

case "$selected" in
  *ロック) hyprlock ;;
  *ログアウト) hyprctl dispatch 'hl.dsp.exit()' ;;
  *スリープ) systemctl suspend ;;
  *再起動) systemctl reboot ;;
  *シャットダウン) systemctl poweroff ;;
esac
