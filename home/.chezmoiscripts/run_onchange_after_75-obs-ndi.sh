#!/usr/bin/env bash
# OBS で、メインPC(Windows)のゲーム画面を NDI で受け取るためのプラグイン。
#
# ndi-sdk は、提供元が同じURLのまま中身を新しい版に差し替えるため、AUR の登録ハッシュと
# 合わずに失敗することがある(2026-11 に 6.3.2 → 6.4.0)。そこで版を固定し、
# Internet Archive に残る公式サイトのコピーを使う。中身は makepkg がハッシュで確かめる。
#
# aur.txt に書くと、ここの失敗でほかの AUR パッケージまで入らなくなるので分けている。
# 受信用のポートは run_onchange_after_80-ufw-ndi.sh で開ける。
set -euo pipefail
[ -n "${CI:-}" ] && exit 0

if ! command -v paru >/dev/null 2>&1 || [ "$(id -u)" = "0" ]; then
  echo "!! paru が無いかroot実行のため、OBS の NDI プラグインはスキップしました" >&2
  exit 0
fi

# AUR の ndi-sdk 6.3.2.0(DistroAV 6.2 は 6.3 以上が必要)
aur_commit=24a5804d5cfa99965a45066ab8902b9002cb6687
sdk_url="https://web.archive.org/web/20260918154707id_/https://downloads.ndi.tv/SDK/NDI_SDK_Linux/Install_NDI_SDK_v6_Linux.tar.gz"

if ! pacman -Q ndi-sdk >/dev/null 2>&1; then
  echo "==> ndi-sdk: 版を固定してインストール中"
  work=$(mktemp -d)
  trap 'rm -rf "$work"' EXIT
  git clone -q https://aur.archlinux.org/ndi-sdk.git "$work/ndi-sdk"
  cd "$work/ndi-sdk"
  git checkout -q "$aur_commit"
  # PKGBUILD の source と同じ名前で置くと、makepkg はダウンロードせずにこれを使う
  pkgver=$(sed -n 's/^pkgver=//p' PKGBUILD)
  curl -fL --retry 3 -o "Install_NDI_SDK_v${pkgver}_Linux.tar.gz" "$sdk_url"
  makepkg -si --noconfirm
  cd /
fi

echo "==> distroav(OBS の NDI プラグイン)をインストール中"
paru -S --needed --noconfirm distroav
