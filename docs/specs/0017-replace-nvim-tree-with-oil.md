# 0017 ファイラーを nvim-tree から oil.nvim に替える

- ステータス: 完了
- 作成日: 2026-12-10
- 完了日: 2026-12-10
- 2026-12-11 追記: `watch_for_changes` を有効にした。oil は一覧を開いたときにディレクトリを読むだけで、`,nn` で作ったノートを `:w` しても開いている一覧に出なかったため（nvim-tree はファイルの変化を見張っていた）

## 1. 背景

spec 0013 で nvim-tree を戻し、左にツリーを開閉して使ってきた。これを oil.nvim に替える。

oil.nvim はディレクトリをふつうのバッファとして今のウィンドウに開く。ファイルの作成・名前の変更・削除・移動を、行を書き換えて `:w` することで行う。Vim の編集の操作（`dd`、`p`、`cw`、`.`、マクロ）がそのままファイル操作になるので、ツリー専用のキー（`a`、`r`、`d`、`x` / `c` / `p`）を覚えなくてよい。

## 2. 方針

| 項目 | 中身 |
|---|---|
| プラグイン | `stevearc/oil.nvim`。設定は `lua/plugins/oil.lua` |
| アイコン | `nvim-tree/nvim-web-devicons` を外し、出さない。oil ではファイル名に拡張子がそのまま出て、ディレクトリには `/` が付くので、無くても区別できる。telescope と which-key のアイコンも消える（見た目だけで、動きは変わらない） |
| `<leader>e` | 今のファイルのディレクトリを oil で開き、カーソルをそのファイルの行に置く。oil の中で押すと閉じて元のバッファに戻る |
| `nvim .` | oil がディレクトリのバッファを置き換えて開く（`default_file_explorer`）。nvim-tree のときの、左にツリー・右に空のウィンドウを用意する `VimEnter` は消す |
| ドットファイル | 表示する（`show_hidden`）。nvim-tree と VS Code のエクスプローラーで見えていたため |
| oil の中の `Ctrl+h` / `Ctrl+l` | oil の既定（上下に分割して開く / 一覧を読み直す）を外す。`Ctrl+h/j/k/l` のウィンドウ移動が oil の中だけ効かなくなるため。分割して開くのは `Ctrl+s`（左右）、読み直しは `:e` |
| netrw | 引き続き読み込ませない（`loaded_netrw` / `loaded_netrwPlugin`）。oil と両方が生きていると、ディレクトリを開いたときにどちらが開くかが読み込みの順で変わるため |

`,fe`（今のファイルの行までツリーをたどる）は消す。`<leader>e` で開いたときに、すでに今のファイルの行にカーソルが来るため。

oil の中の `-`（親のディレクトリへ）は oil のバッファの中だけで効く。標準の `-`（前の行の先頭へ）を潰すのは oil の中だけなので、そのまま使う。

| 案 | 採らなかった理由 |
|---|---|
| nvim-tree を続ける | ファイル操作がツリー専用のキーで、Vim の編集の操作が使えない |
| oil を左に細いウィンドウで開き、サイドバーのように使う | oil はそう作られておらず、開いたファイルが oil のウィンドウに入る。サイドバーが要るなら nvim-tree のほうが合う |
| nvim-web-devicons を残す | ファイルの種類がアイコンで一目で分かるが、見た目だけのためにプラグインを 1 つ持つことになる |
| 本体の netrw に戻す | spec 0013 で戻した理由（`Ctrl+l` の E471、ウィンドウ移動が揃わない）が残る |
| `-` を全体に張る（oil の README の勧め） | 標準の `-` を潰す。`<leader>e` で足りる |

spec 0013 の `VimEnter` は、fugitive の一覧から開くファイルがツリーの下に積まれるのを避けるためだった。oil はふつうのウィンドウなので、この問題は起きない。

## 3. 作業

- [x] `plugins.lua` の nvim-tree を oil.nvim に替え、`lua/plugins/nvim-tree.lua` を `lua/plugins/oil.lua` に書き替える
- [x] `keymaps.lua` の `<leader>e` を oil にし、`,fe` を消す
- [x] `options.lua` の netrw のコメントを直す
- [x] `docs/usage/file-tree.md` を `docs/usage/filer.md` に改め、README・ARCHITECTURE を直す
- [x] nvim-tree と nvim-web-devicons のプラグインを消す（`vim.pack.del`）
