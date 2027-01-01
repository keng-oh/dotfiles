#!/usr/bin/env bash
# 縦バーに住む猫。CPU 使用率・温度・時刻で様子が変わる。
#   引数なし … waybar 用の JSON を1回出力する
#   talk     … 一言しゃべる(通知)
set -euo pipefail

if [ "${1:-}" = talk ]; then
  lines=(
    "にゃーん。"
    "そろそろ休憩しない?"
    "水、飲んだ?"
    "コミットした? push はまだだよ?"
    "そのバグ、昨日の自分が入れたにゃ。"
    "背中、丸まってるよ。猫より。"
    "make lint、通した?"
    "なでてもいいよ。"
  )
  notify-send -a cat -t 4000 "ฅ^•ﻌ•^ฅ" "${lines[RANDOM % ${#lines[@]}]}"
  exit 0
fi

# CPU 使用率は前回実行時からの差分で出す
state="${XDG_RUNTIME_DIR:-/tmp}/waybar-cat"
read -r _ user nice system idle iowait irq softirq steal _ </proc/stat
total=$((user + nice + system + idle + iowait + irq + softirq + steal))
rest=$((idle + iowait))
prev_total=0 prev_rest=0 frame=0
[ -r "$state" ] && read -r prev_total prev_rest frame <"$state"
frame=$((1 - frame))
echo "$total $rest $frame" >"$state"
delta=$((total - prev_total))
cpu=0
[ "$delta" -gt 0 ] && cpu=$((100 * (delta - (rest - prev_rest)) / delta))

temp=0
for f in /sys/devices/platform/coretemp.0/hwmon/hwmon*/temp1_input; do
  [ -r "$f" ] && temp=$(($(<"$f") / 1000))
done
hour=$((10#$(date +%H)))

ears=' /\_/\ '
if [ "$temp" -ge 85 ]; then
  class=hot face='( x.x )' feet=' ~~~~~ ' mood="あつい…"
elif [ "$cpu" -ge 50 ]; then
  class=busy face='( >.< )' mood="全力疾走中!"
  if [ "$frame" -eq 0 ]; then feet=' / > \ '; else feet=' \ < / '; fi
elif [ "$hour" -lt 6 ]; then
  class=sleepy face='( =.= )' mood="もう寝ようよ…"
  if [ "$frame" -eq 0 ]; then feet='    z  '; else feet='   z Z '; fi
elif [ "$cpu" -lt 10 ]; then
  class=sleep face='( -.- )' mood="すやすや"
  if [ "$frame" -eq 0 ]; then feet='    z  '; else feet='   z Z '; fi
else
  class=awake face='( o.o )' feet=' > ^ < ' mood="ごきげん"
fi

jq -cn --arg t "$ears"$'\n'"$face"$'\n'"$feet" --arg c "$class" \
  --arg m "$mood"$'\n'"CPU ${cpu}% / ${temp}°C" \
  '{text: ($t | @html), class: $c, tooltip: $m}'
