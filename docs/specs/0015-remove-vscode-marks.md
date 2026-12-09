# 0015 VS Code の中のマーク表示をやめて Bookmarks 拡張に任せる

- ステータス: 完了
- 作成日: 2026-12-09
- 完了日: 2026-12-09
- 2026-12-09 追記: `,mn` / `,mp`（次 / 前のブックマーク）を消した。下の本文は当時のキーのまま

## 1. 背景

VS Code の中（vscode-neovim）では、nvim のマークをガターに文字で描く自前の処理（`lua/config/vscode-marks.lua`）と、そのためのキー（`m` の上書き、`<leader>m`、`,ml`、`,md`）を持っていた。VS Code でタブを処理順に並べ、入口と出口に印を付けて行き来しながら処理を追うため。

Neovim では処理を追うのを quickfix に置き換えた（`docs/usage/quickfix.md` の「処理を追う」）。VS Code の中では、マークを自前で描くより Bookmarks 拡張に任せる方が保守が要らない。

## 2. 方針

`vscode-marks.lua` と、`vscode.lua` のマークのキーを消す。VS Code の中のブックマークは Bookmarks 拡張（`alefragnani.bookmarks`）のコマンドをキーから呼ぶ。nvim のマーク（`m` / `'`）は標準のまま使う。

| キー | 動作 |
|---|---|
| `<leader>m` | ブックマークを付け外しする（`bookmarks.toggle`） |
| `,mn` / `,mp` | 次 / 前のブックマークへ飛ぶ。ファイルをまたぎ、端で折り返す（拡張の既定） |
| `,ml` | すべてのファイルのブックマークを一覧する |

標準のキーは上書きしない。`m` の上書きもなくなる。

| 案 | 採らなかった理由 |
|---|---|
| `vscode-marks.lua` を残す | 拡張でできることを自前で保守している |
| 前後の移動を `]m` / `[m` にする | 2 打で済むが、標準の `]m` / `[m`（次 / 前のメソッドの頭）を潰す。いったんこれで張ったが `,mn` / `,mp` に変えた |
| 前後の移動を `<leader>j` / `<leader>k` にする | ブックマーク以外にも使いたくなりそうな空きを使ってしまう |

spec 0008 では Bookmarks 拡張のキー（`<leader>b` / `bn` / `bp`）を移さず、標準のマークで代わりにするとしていた。その後ガターに出すため自前で描いていたが、それをやめて拡張に戻す。

## 3. 作業

- [x] `lua/config/vscode-marks.lua` を消す
- [x] `lua/config/vscode.lua` のマークのキーを消し、Bookmarks 拡張を呼ぶキーを張る
- [x] `docs/usage/mark.md`、`docs/ARCHITECTURE.md`、`CLAUDE.md` を直す
- [x] VS Code で動きを確かめる
