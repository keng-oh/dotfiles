#!/bin/sh
# OBS の NDI(distroav)で、メインPCの映像を受け取るための ufw の許可。
#
# ポートは DistroAV の導入ガイドのとおり(5353 は送信元を自動で見つける mDNS)。
# https://github.com/DistroAV/DistroAV/wiki/1.-Installation
# 持ち出した先の Wi-Fi では開けたくないので、有線(eth0)のプライベートアドレスに限る。
set -eu
[ -n "${CI:-}" ] && exit 0

if ! command -v ufw >/dev/null 2>&1; then
  echo "!! ufw が無いため、NDI のポート許可はスキップしました" >&2
  exit 0
fi

iface=eth0
lan=192.168.0.0/16
ports=5959:5969,6960:6970,7960:7970

echo "==> ufw: NDI の受信を許可($iface のみ)"
# 同じ規則が既にあれば、ufw は何も追加しない
sudo ufw allow in on "$iface" from "$lan" to any port 5353 proto udp comment 'NDI mDNS'
sudo ufw allow in on "$iface" from "$lan" to any port "$ports" proto tcp comment 'NDI'
sudo ufw allow in on "$iface" from "$lan" to any port "$ports" proto udp comment 'NDI'
