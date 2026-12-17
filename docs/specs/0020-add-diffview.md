# 0020 diffview.nvim を足す

- ステータス: 完了
- 作成日: 2026-12-16
- 完了日: 2026-12-16

## 1. 背景

大きい PR（140 ファイル超）を人間がレビューするとき、変わったファイルをディレクトリのツリーで見ながら、選んだファイルを左右の diff で読みたい。

| 道具 | 困ったこと |
|---|---|
| vim-fugitive（spec 0009） | 一覧は quickfix のフラットな並び。ファイルごとに `:Gvdiffsplit <範囲>` を打ち直す |
| `git difftool -d`（spec 0005） | 一覧はフラット。ディレクトリの単位で見渡せない |
| lazygit | ツリーは出るが、読むたびに `Ctrl+t` で nvim を開いて `:qa` で閉じる |

spec 0009 では「一覧は quickfix で足りる」として diffview.nvim を採らなかった。大きい PR を読む場面では足りなかったので、ここで足す。

## 2. 方針

diffview.nvim を足す。設定はアイコンを使わない（`use_icons = false`。nvim-web-devicons を入れないため）だけにする。キーは張らず、`:DiffviewOpen <範囲>` を打つ。

| 道具 | 使う場面 |
|---|---|
| diffview.nvim | 範囲全体（PR など）を、ファイルツリーを見ながら読む |
| vim-fugitive | 開いている nvim の中で、今のファイルの差分・ステージ・履歴。そのまま残す |
| `git difftool -d` | ターミナルから範囲全体をすばやく開く。そのまま残す |

| 案 | 採らなかった理由 |
|---|---|
| lazygit のツリーで読む | 読むたびに nvim を開き直す |
| キーを張る | たまにしか使わず、範囲を毎回打つので、コマンドで足りる |

## 3. 作業

- [x] `plugins.lua` に `sindrets/diffview.nvim` を足し、`lua/plugins/diffview.lua` で `setup()` を呼ぶ
- [x] `docs/usage/git.md` に使い方を足す
- [x] ARCHITECTURE の表に足す

## 4. 確かめたこと

- `nvim --headless +qa` でエラーが出ない
