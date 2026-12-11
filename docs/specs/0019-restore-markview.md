# 0019 markview.nvim を戻す

- ステータス: 完了
- 作成日: 2026-12-11
- 完了日: 2026-12-11

## 1. 背景

spec 0006 で、Markdown は Neovim で書き、leaf で見ると分けて markview.nvim を外した。その後 leaf を Neovim から開く `,mp` を試したが、`:terminal` の中ではターミナルモードに入らないとスクロールもできず、やめた（leaf は herdr の pane で開く）。

ノートや spec を書きながら、別の pane に移らずに整形した見た目を確かめたい。

## 2. 方針

`OXY2DEV/markview.nvim` を戻す（`lua/plugins/markview.lua`）。

| 項目 | 中身 |
|---|---|
| 既定 | 整形しない（`preview.enable = false`）。書いている最中は生の記号を見たいため。spec 0002 で入れていたときと同じ |
| `,mv` | 今のバッファの整形を切り替える（`:Markview toggle`）。大文字の `:Markview Toggle` は整形しているすべてのバッファを切り替えるので使わない |
| which-key | `,m` のグループを `markdown` として足す |

パーサー（`markdown`、`markdown_inline`）は `lua/plugins/treesitter.lua` で入れている。アイコンのプラグインは入れていない（spec 0017）が、markview は無くても動く。

leaf はそのまま使う。Mermaid の図など、markview で描けないものは leaf で見る。

| 案 | 採らなかった理由 |
|---|---|
| leaf だけで見る | 別の pane に移る手間がある |
| 既定で整形する | 書いている最中に記号が隠れて書きにくい |
| render-markdown.nvim | markview は前に使っていて設定も分かっている |

## 3. 作業

- [x] `plugins.lua` に markview.nvim を足し、`lua/plugins/markview.lua` を書く
- [x] `keymaps.lua` に `,mv` を、which-key に `,m` のグループを足す
- [x] ARCHITECTURE と spec 0006 を直し、`docs/usage/markdown.md` を書く
