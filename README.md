# dotfiles

macOS ローカル環境構築用の dotfiles（`Brewfile` + `mise` + `chezmoi`）。

## 構成

- `Brewfile`: GUI アプリ（Cask）や macOS 寄りツール（Homebrew 管理）
- `dot_config/mise/config.toml`: 言語ランタイム・CLI ツール（mise 管理）
- `dot_zshrc` / `dot_zprofile` / `dot_gitconfig`: シェル・Git 設定
- `run_onchange_after_10-brew-bundle.sh.tmpl`: `Brewfile` 変更時に `brew bundle` を自動実行
- `run_onchange_after_20-mise-install.sh.tmpl`: `mise` 設定変更時に `mise install` を自動実行

## 普段の運用

```bash
# 設定を編集して反映
chezmoi edit ~/Brewfile
chezmoi edit ~/.config/mise/config.toml
chezmoi edit ~/.zshrc

# 差分確認 → 適用（Brewfile / mise が変わっていれば自動インストールも走る）
chezmoi diff
chezmoi apply

# 新しくファイルを追加する
chezmoi add ~/.config/foo/config.toml

# 変更を git コミット
chezmoi cd
git status
```

## 新しい Mac でのセットアップ

```bash
# 1. Homebrew をインストール
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
eval "$(/opt/homebrew/bin/brew shellenv)"

# 2. chezmoi を入れて適用（リモートに push 済みの場合）
brew install chezmoi
chezmoi init --apply imyutaro
```
