# 0009 vim-fugitive を足す

- ステータス: 完了
- 作成日: 2026-12-08
- 完了日: 2026-12-08

## 1. 背景

VS Code から Neovim に移るにあたり、差分のレビューを Neovim の中で済ませたい。

spec 0005 で、差分は本体の `nvim.difftool` を `git difftool -d` から開く形にした。これはターミナルから新しい nvim を立ち上げる形なので、次のことができない。

| できないこと | 困る場面 |
|---|---|
| 開いている nvim から、今のファイルの差分をその場で開く | 実装の途中で「このファイルは何が変わったか」を見たいとき |
| 読み終えたファイルをその場でステージする | AI が書いた変更を 1 ファイルずつ読んで、どこまで読んだかを残したいとき |
| 変更を部分ごとにステージ / 元に戻す | AI の変更の一部だけ採りたいとき |
| コミットの履歴から、そのコミットの差分へ進む | 過去のコミットを読みたいとき |

## 2. 方針

vim-fugitive を足す。設定は足さない。キーは `<leader>g`（`:G`）だけ張り、`:Gvdiffsplit` などはそのまま打つ。

| 道具 | 使う場面 |
|---|---|
| vim-fugitive | 開いている nvim の中で、差分を読む・ステージする・履歴をたどる |
| `git difftool -d`（spec 0005） | ターミナルから、範囲全体の差分を一覧付きで開く。そのまま残す |
| gitsigns | 変わった行の印、その場所への移動、blame。そのまま残す |
| lazygit | ターミナルで、変わったファイルを上下に動いてざっと眺める。Neovim の設定には入れない |

| 案 | 採らなかった理由 |
|---|---|
| `git difftool -d` だけで続ける | 上の表の 4 つができない |
| lazygit.nvim（lazygit を Neovim に重ねて開く） | 試した。lazygit からファイルや左右の diff を開くと、Neovim の中でもう 1 つ Neovim が立ち上がる。元の Neovim に開かせるには、開く処理と diff の画面を自前で書くことになり（`e` だけで 50 行、左右の diff でさらに 40 行）、タイミング待ちも要った |
| diffview.nvim | ファイルの一覧を並べる画面を足すプラグインで、一覧は quickfix（`:G difftool --name-status`）で足りる |
| `:Gvdiffsplit` などにもキーを張る | `:G` の一覧の中で `dv` を押せば同じものが開く |

「プラグインは本体にない機能だけに使う」（spec 0001）には反しない。上の 4 つは本体に無い。

## 3. 作業

- [x] `plugins.lua` に `tpope/vim-fugitive` を足す（Vim script のプラグインで `setup()` が無いので、`lua/plugins/` にファイルは作らない。vim-surround と同じ）
- [x] `docs/usage/git.md` に使い方を足す
- [x] README と ARCHITECTURE の記述を直す
- [x] `<leader>g` で `:G` を開く（2026-12-08 追記。最初はキーを張らなかったが、いちばん使う入口なので 1 つだけ張った）

## 4. 確かめたこと

- `:Gvdiffsplit HEAD` と `:Gvdiffsplit main...HEAD` で左右の diff が開く
- コミットの中のファイルを開いているときに親と比べるのは `:Gvdiffsplit !~1`。`~1` だけだと「change ~1 to !~1」というエラーになる
- `:G difftool --name-status <範囲>` で、変わったファイルが quickfix に入る
- `:G` の画面で `dv`、`=`、`X`、`gq` のキーが効く
