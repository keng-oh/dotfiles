#!/usr/bin/env bash
# wofiを常にIME-OFF状態で起動する。
# fcitx5はプログラムごとに入力状態を記憶するため、前回日本語のまま終了すると
# 次回起動時に「1文字目だけ素通り→2文字目から日本語」になる。
# 起動直後に明示的にOFFへリセットすることで毎回アルファベット開始にする。
# 日本語入力したいときは Super+Space で切替可能(切替後は普通に使える)。
# GTK_IM_MODULEを外してWayland text-input経路を使う:
# D-Bus経路だと変換候補ウィンドウの位置がfcitx5に伝わらず画面中央に大きく出るが、
# text-input経路ならHyprlandが入力欄にアンカーして表示してくれる
env -u GTK_IM_MODULE wofi --show drun &
_pid=$!
sleep 0.2
fcitx5-remote -c 2>/dev/null
wait "$_pid"
