# dotfiles プロジェクト

chezmoi によるマルチ環境の開発環境設定リポジトリ。実際に配布しているのは現状2系統:

- **デスクトップ**: Arch Linux (CachyOS) + Hyprland — パッケージは pacman / paru
- **サーバー**: Debian / Ubuntu 系 (Proxmox VE ホストなど) — パッケージは apt、
  apt に無いものは mise

環境の判定は `.chezmoi.osRelease.id` が `cachyos` かどうかで行う。
(以前は Nix + Home Manager 管理。移行中の手順は `MIGRATION.md` 参照)

**単一OSを前提にしないこと。** 詳細は「実行環境の前提」を参照。

**このリポジトリは公開されている。** 詳細は「公開リポジトリである前提」を参照。

## 公開リポジトリである前提

このリポジトリは GitHub 上の **PUBLIC リポジトリ** (`keng-oh/dotfiles`)。
コミットした内容は全世界から見え、`git push` した後は履歴に永久に残る
(後から削除してもフォークやキャッシュからは消えない)。

### 絶対にコミットしないもの

秘密鍵、APIトークン、パスワード、`.env`、認証情報を含む設定ファイル。
秘密鍵は 1Password に置き、マシン上にもリポジトリにも存在させない。

### コミット前にユーザーへ確認するもの

**秘密ではないが、公開する必要もない識別子**。判断はユーザーのものなので、
勝手に入れず、何がどう露出するかを説明した上で確認する:

- ホスト名・IPアドレス・Tailscale の tailnet ID や MagicDNS 名
- ユーザー名、マシンのシリアル番号やサービスタグ
- `chrome://gpu` や `journalctl` などの生ダンプ(意図しない情報が紛れ込みやすい)

### 現時点で公開済みのもの(既に決定済み。蒸し返さない)

- `private_dot_ssh/*.pub` — 公開鍵。秘密ではないので意図的にコミットしている
- プライベートIP (`192.168.x.x`)、Tailscale の MagicDNS 名と IP、
  SSH のユーザー名 (`root` / `dev` / `pi-user`)

### push は別の行為

コミットはローカルに留まる。**公開が発生するのは `push` の時点**。
ユーザーが明示的に push を求めていない限り push しない。
識別子を含む変更をコミットしたときは、push 前にその旨を伝える。

## 作業上の前提

- **`sudo` が要る作業はユーザーが実行する。** アシスタントは sudo を実行できない。
  コマンドを提示してユーザーに叩いてもらい、結果を受け取って進める
- **`chezmoi apply` は 1Password に依存する。** `dot_config/ntfy/client.yml.tmpl` と
  `dot_config/rclone/create_private_rclone.conf.tmpl` が `op` を引くため、
  1Password が起動・アンロックされていないと引数なしの apply は全体が失敗する。
  特定のパスだけ反映したいときは `chezmoi apply ~/.ssh` のようにパスを指定すると、
  無関係なテンプレートを避けられる
- 反映の検証は、できる限り root 権限の要らない方法で行う
  (`cat /proc/cmdline`、ファイルの mtime など)

## 構成

- `.chezmoiroot` - chezmoiのソースを `home/` に指定
- `home/` - chezmoiソースディレクトリ(`~` に展開される)
  - `dot_zshrc` / `dot_zshenv.tmpl` - zsh設定・環境変数
    (zshenvのデスクトップ用変数はCachyOS分岐内。サーバーには`LANG`と
    `~/.local/bin`・mise shims の PATH のみ配置)
  - `dot_config/hypr/` - Hyprland設定(hyprland.lua。0.57 で hyprlang 廃止, powermenu, 壁紙スクリプト)
  - `dot_config/waybar/` `wofi/` `swaync/` - デスクトップUI設定
  - `dot_config/wezterm/` `zellij/` - ターミナル設定
  - `dot_config/fcitx5/` - 日本語入力設定(コピー配置なのでfcitx5が書き込み可能)
  - `dot_config/packages/pacman.txt` / `aur.txt` / `apt.txt` - パッケージリスト
  - `dot_config/mise/config.toml` - mise管理ツール(サーバー用。CachyOSでは未配置)
  - `private_dot_ssh/` - SSH設定と公開鍵(秘密鍵は1Password管理でマシン上に無い)
  - `dot_claude/modify_settings.json` - `~/.claude/settings.json` に全マシン共通の
    `permissions.deny` を足し込む modify スクリプト。Claude Code 自身も書き換えるファイルなので
    丸ごとは管理しない。足すだけで、ここから消しても配布先からは消えない
  - `dot_claude/CLAUDE.md` - 全プロジェクト共通の作業ルール(ユーザーメモリ)。
    このリポジトリ固有のことは書かず、本ファイルに書く
  - `dot_claude/rules/` - ファイル種別ごとの規約(`paths:` に合うファイルを触ったときだけ読まれる)
  - `dot_claude/output-styles/` - 出力スタイル。既定では使わず、`/config` で選んだときだけ有効
  - `dot_claude/skills/` - Claude Code のユーザー skill(全環境に配布)
    - `issue-*` / `wiki-tidy` - GitHub ISSUE ドリブン開発用。共通規約とスクリプトは
      `dot_claude/issue-flow/`(`conventions.md` が仕様の正)
  - `.chezmoiscripts/` - セットアップスクリプト(run_once/run_onchange)
  - `.chezmoiignore` - **環境ごとの配置除外はすべてここに集約**
  - `.chezmoiremove` - 旧Home Manager残骸の削除リスト
- `doc/` - メモ・調査記録
  - `<マシン名>.md` - 配布先マシンごとの情報(下記「配布先マシン」参照)
  - `system-changes/` - リポジトリ外の変更台帳(1変更1ファイル)
  - `templates/` - 台帳エントリ・調査メモのテンプレート
- `wallpapers/` - 壁紙(スクリプトから `~/repos/dotfiles/wallpapers` 参照)
- `init.sh` - 新規マシン用ブートストラップ
- `Makefile` - 管理用コマンド

chezmoiのソースディレクトリはこのリポジトリ自体
(`~/.config/chezmoi/chezmoi.toml` の `sourceDir` で指定)。

## よく使うコマンド

- `make switch` (= `chezmoi apply`) - 設定を適用
- `make diff` (= `chezmoi diff`) - 適用される差分を確認
- `make update` - リポジトリ + パッケージ更新(CachyOS は paru、Debian/Ubuntu 系は apt + mise)
- `make install` - 初回セットアップ(新規マシン)

## 実行環境の前提

このリポジトリは**複数のOSに配布される**。Arch Linux (CachyOS) のデスクトップだけでなく、
Ubuntu / Pop!_OS、Raspberry Pi OS、macOS などが対象になりうる。

**特定のOSを前提にしたコードを書かないこと。** 具体的には:

- `pacman` / `paru` / `apt` などのパッケージマネージャ
- `systemctl` / `systemd-tmpfiles` / `/etc/sysctl.d`(systemd 前提。macOS には無い)
- `/opt` や `/usr/share` などのパス
- Hyprland・SDDM・fcitx5 などデスクトップ固有のコンポーネント

これらを使う場合は、必ず分岐するか、対象外の環境では配布されないようにする。

### 配布先マシン

実際に dotfiles を展開しているマシンは `doc/` に1台1ファイルで記録する。
**そのマシンで作業する前に該当ファイルを読むこと。** OS 固有の挙動だけでなく、
「なぜこうなっているか」(意図的に管理外にしている設定など) が書いてある。

| ファイル | マシン | 環境 |
|---|---|---|
| [`doc/proxmox.md`](../doc/proxmox.md) | `pve01` | Proxmox VE 8 / Debian 12 / amd64。自宅サーバー。root運用 |
| [`doc/raspberrypi.md`](../doc/raspberrypi.md) | `rpi-home` | Debian 13 trixie / arm64 |

デスクトップ (CachyOS) は本ファイルが前提にしている環境なので個別ファイルは無い。
新しいマシンに展開したら、ここに1行足して `doc/<マシン名>.md` を作る。
書く内容は「そのマシンで dotfiles がどう振る舞うか」と「ハマりどころ」に絞り、
**そのマシンの上で動かしているサービスの構成は書かない**(このリポジトリの管轄外)。

### 分岐の仕組み

| 手段 | 用途 |
|---|---|
| `.chezmoiignore`(テンプレート) | そもそもファイルを配置しない。デスクトップ専用の設定はこれで除外 |
| `{{ if eq .chezmoi.osRelease.id "cachyos" }}` | `.tmpl` 内での条件分岐 |
| `command -v <cmd> >/dev/null` | スクリプト内でコマンドの有無を確認してから使う |

現状の分岐は **「cachyos」か「それ以外」** の2分岐しかない。
`.chezmoiignore` は非 cachyos に対してデスクトップUI・`.ssh`・Arch専用スクリプトを除外し、
`run_onchange_before_10-packages.sh.tmpl` は cachyos なら pacman/paru、
それ以外は apt を使う。どちらにどう書き分けるかの方針は
「環境ごとの分岐の書き方」を参照。

### 既知の制約

- **`else` が apt 決め打ち。** Fedora など apt を持たない Linux では失敗する
- **macOS は未対応。** `.chezmoi.osRelease` は `/etc/os-release` 由来で Linux にしか存在しない。
  macOS では `.chezmoi.osRelease.id` の評価がエラーになる。対応するなら
  `{{ if eq .chezmoi.os "darwin" }}` を先に判定する形へ組み替える必要がある
- 環境を増やすときは `.chezmoiignore` と `10-packages` の両方を更新すること。
  片方だけだと、配置されない設定を参照するスクリプトが走るなどの齟齬が出る


## 編集時の注意

- 設定ファイルの編集は `home/` 以下のソースを直接編集し、`chezmoi apply` で反映
- パッケージ追加は対象OSのリストに追記する(上記「実行環境の前提」参照)
  - Arch系: `pacman.txt`(公式)/ `aur.txt`(AUR)
  - Debian系: `apt.txt`。apt に無いものは `dot_config/mise/config.toml`
  - リスト変更時は apply で自動インストールされる
    (`run_onchange_before_10-packages.sh.tmpl` / `run_onchange_after_21-mise.sh.tmpl`)
  - 追加前に実在確認すること(`paru -Si <名前>` / `apt-cache show <名前>`)
- `home/` 内のファイル名はchezmoi規約(`dot_` = `.`、`executable_` = 実行可能、
  `private_` = パーミッション制限)
- 適用前に `chezmoi diff` で差分確認するのが安全

## リポジトリ外の変更は必ず記録する

chezmoi で管理できない場所(`/etc/` 配下、bootloader設定、systemdのシステムユニット、
ファームウェア設定など)を変更したら、**`doc/system-changes/` に必ず記録を追加する**。

理由: これらの変更はリポジトリに痕跡が残らないため、記録しないと
「いつ・何を・なぜ変えたか」が完全に失われる。数日後に自分が見ても、
別のセッションのアシスタントが見ても、経緯を再現できなくなる。

`doc/templates/system-change.md` をコピーし、`YYYY-MM-DD-<対象>.md` として作成する。
運用の詳細は `doc/system-changes/README.md` を参照。記載する内容:

- 日時 / 対象 / 状態(適用済み・適用待ち・撤去済み)
- 実際に書き込んだ値やコマンド
- **理由** — 将来その判断を再現できる程度に
- 元に戻す方法
- 検証方法(できる限り root 権限なしで確認できるもの)

撤去した変更もエントリは消さず、状態を「撤去済み」に変えて残す。
試して駄目だった記録には、同じ道を再び辿らせない価値がある。

調査が長期化する案件は、`doc/templates/investigation.md` を使って `doc/` 直下に
個別のメモを作る(例: `doc/xps-crash-2026-08.md`)。台帳とは重複させず、参照させる。


## パッケージ管理の方針

- **Arch系**: 公式リポジトリ(CachyOS含む)にあるものは `pacman.txt`、AURのみは `aur.txt`
- **Debian系**: `apt.txt`。apt に無い CLI ツール(eza / zellij / lazygit /
  lazydocker / delta / navi / yazi)と言語ランタイム(node / go / ruby / php)は
  mise で管理する
- 公式インストールスクリプト経由のもの:
  - Tailscale(`run_once_after_20-tailscale.sh`。systemd/root統合が必要なため)
  - starship と Claude Code(`run_onchange_before_10-packages.sh.tmpl` の apt 分岐。
    npm版 Claude Code は postinstall 依存のランチャーなので使わない)
- Android SDKは `/opt/android-sdk` にAURパッケージで配置し、
  初期化は `run_once_after_40-android-sdk.sh` が行う

## 環境ごとの分岐の書き方

**配置するかどうかの分岐は `.chezmoiignore` に書き、スクリプト内に
OS判定を重複させない。** 両方に書くと片方だけ直したときにスクリプトが
黙って何もしない状態になる。

`.chezmoiignore` は2ブロック構成:

- `{{ if ne ... "cachyos" }}` — デスクトップ専用のものをサーバーから除外
  (Hyprland / waybar / fcitx5 等、`.ssh/**`、ntfy・rclone、Arch専用スクリプト)
- `{{ if eq ... "cachyos" }}` — サーバー専用のものをデスクトップから除外
  (mise関連)

スクリプト内のテンプレート分岐は、**同一スクリプト内で処理内容が分かれる場合のみ**
使う(例: `10-packages` の pacman 分岐と apt 分岐)。

## sudo の扱い

Proxmox VE のように **root が正規の管理者で sudo が入っていない**環境がある。
分岐を各所に持たせず、`init.sh` の冒頭で sudo が無ければ導入し、
以降のスクリプトはすべて `sudo` があることを前提に書く
(`apt.txt` にも `sudo` を入れて維持する)。

例外は Claude Code の公式インストーラで、`$HOME` 配下に入れる作りのため
sudo を付けてはいけない。
