# KENG's dotfiles

chezmoi による開発環境設定

対応環境:

- デスクトップ: Arch Linux (CachyOS) + Hyprland(pacman / paru)
- サーバー: Debian / Ubuntu 系(apt + mise。デスクトップ用の設定は配置されない)

## セットアップ(新規マシン)

```bash
curl -fsSL https://raw.githubusercontent.com/keng-oh/dotfiles/master/init.sh | bash
```

`init.sh` は以下を自動実行します:

1. git / chezmoi のインストール
2. このリポジトリを `~/repos/dotfiles` にクローン
3. chezmoi のソースディレクトリ設定
4. `chezmoi apply`(パッケージ一括インストール・セットアップスクリプト・設定配置)
5. デフォルトシェルを zsh に設定

完了後、再ログインすると Hyprland セッション + zsh が有効になります。

残る手動ステップ:

1. 1Password ログイン(SSH エージェント)
2. `make switch`(初回applyは1Password未ログインで一部失敗するため)
3. `tailscale up`
4. `gh auth login`
5. 各アプリのログイン
6. `systemctl --user enable --now rclone-gdrive.service`(Google Drive マウント)
7. `systemctl --user enable --now ntfy-client.service`(スマホ通知の購読)

## 日常的な使い方

```bash
make switch    # 設定を適用(= chezmoi apply)
make diff      # 適用される差分を確認(= chezmoi diff)
make update    # リポジトリ + パッケージ更新(paru または apt + mise)
make doctor    # chezmoi の状態診断
make lint      # シェルスクリプトの検査(shellcheck が必要)
```

エイリアス: `cza`(apply) / `czd`(diff) / `dots`(ソースディレクトリへ移動) / `update`(paru -Syu)

## ディレクトリ構成

```
dotfiles/
├── init.sh                      # 初回セットアップスクリプト
├── Makefile                     # 日常操作用
├── .chezmoiroot                 # chezmoi ソースを home/ に指定
├── home/                        # chezmoi ソース(~ に展開される)
│   ├── dot_zshrc                # zsh 設定
│   ├── dot_zshenv.tmpl          # 環境変数(デスクトップ用は CachyOS 分岐)
│   ├── private_dot_ssh/         # SSH 設定と公開鍵(秘密鍵は 1Password)
│   ├── .chezmoiscripts/         # セットアップスクリプト(run_once / run_onchange)
│   └── dot_config/
│       ├── packages/            # パッケージリスト(pacman.txt / aur.txt / apt.txt)
│       ├── hypr/                # Hyprland・hypridle・電源メニュー・壁紙
│       ├── waybar/ wofi/ swaync/  # デスクトップ UI
│       ├── wezterm/ zellij/     # ターミナル
│       ├── fcitx5/              # 日本語入力
│       └── git/ gtk-3.0/ gtk-4.0/ bat/ ...
└── wallpapers/                  # 壁紙
```

## パッケージ管理

- 公式リポジトリ(CachyOS 含む)→ `home/dot_config/packages/pacman.txt`
- AUR のみ → `home/dot_config/packages/aur.txt`
- Debian / Ubuntu 系 → `home/dot_config/packages/apt.txt`(apt に無いものは `home/dot_config/mise/config.toml`)
- リストに追記して `make switch` すると自動でインストールされる
  (Arch 系では、未導入のものがあるときだけシステム全体の更新も行う)
- Tailscale は公式スクリプト経由(`run_once_after_20-tailscale.sh`)
- OBS の NDI プラグインは版を固定するため専用スクリプト(`run_onchange_after_75-obs-ndi.sh`)

## キーバインド(Hyprland)

| キー                      | 動作                             |
| ------------------------- | -------------------------------- |
| `SUPER + Return`          | WezTerm                          |
| `SUPER + R`               | wofi(アプリランチャー)           |
| `SUPER + B`               | Chrome                           |
| `SUPER + Q`               | ウィンドウを閉じる               |
| `SUPER + F`               | フルスクリーン                   |
| `SUPER + V`               | クリップボード履歴               |
| `SUPER + H/J/K/L`         | フォーカス移動                   |
| `SUPER + SHIFT + H/J/K/L` | ウィンドウ移動                   |
| `SUPER + ALT + H/J/K/L`   | ウィンドウリサイズ               |
| `SUPER + 1〜0`            | ワークスペース切替               |
| `SUPER + SHIFT + 1〜0`    | ウィンドウをワークスペースへ移動 |
| `SUPER + CTRL + H/L`      | ウィンドウを前後のワークスペースへ移動 |
| `Print`                   | スクリーンショット(範囲選択)     |
