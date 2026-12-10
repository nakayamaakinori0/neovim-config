# 0013 nvim-tree と Ctrl+h/j/k/l のウィンドウ移動を戻す

- ステータス: 完了
- 作成日: 2026-12-09
- 完了日: 2026-12-09
- 2026-12-09 追記: 並び順を名前の降順から nvim-tree の既定（フォルダが先、名前の昇順）に変えた。VS Code のエクスプローラーと同じ並びにするため
- 2026-12-10 追記: ファイラーは spec 0017 で oil.nvim に替えた。`Ctrl+h/j/k/l` のウィンドウ移動はそのまま
- 2026-12-09 追記: `nvim .` で始めたときの開き方を、nvim-tree の `hijack_directories` から自前の `VimEnter` に変えた。ツリーが唯一のウィンドウになり、fugitive の一覧（`:G`）とそこから開くファイルがツリーの下に縦に積まれたため。左にツリー、右に空のウィンドウで開く

## 1. 背景

spec 0001 でファイルツリーを nvim-tree から本体の netrw に替えた。使い続けてみて、次の点が合わなかった。

- ツリーが唯一のウィンドウのとき、`Ctrl+l` で E471 のエラーが出る（netrw の不具合）
- netrw の中では `Ctrl+l` が「一覧を更新」に取られ、`Ctrl+h/j/k/l` のウィンドウ移動が揃わない。このために `Ctrl+h/j/k/l` 自体をやめたが、ツリー・エディタ・diff の間を行き来するのに 2 打の `Ctrl+w h` では遅い
- 今のファイルの場所をツリーの中で示せない（`,fe` は起点を移すだけ）

## 2. 方針

nvim-tree を戻し、`Ctrl+h/j/k/l` のウィンドウ移動も戻す。

| 項目 | 内容 |
|---|---|
| プラグイン | `nvim-tree/nvim-tree.lua` と、アイコンを出す `nvim-tree/nvim-web-devicons`。設定は `lua/plugins/nvim-tree.lua` |
| 設定 | 以前と同じ（幅 30、名前の降順、ディレクトリを開いたらツリーを開く） |
| netrw | 読み込ませない（`loaded_netrw` / `loaded_netrwPlugin`）。両方が生きていると、ディレクトリを開いたときにどちらが開くかが読み込みの順で変わるため |
| `<leader>e` | `:NvimTreeToggle` |
| `,fe` | `:NvimTreeFindFile`（今のファイルの行までたどる） |
| `Ctrl+h/j/k/l` | `Ctrl+w h/j/k/l`。VS Code の中も同じに戻す |
| ツリーの中の `Ctrl+k` | nvim-tree の既定（ファイルの情報を出す）を外す。ウィンドウ移動がツリーの中だけ効かなくなるため |

| 案 | 採らなかった理由 |
|---|---|
| netrw のまま、`Ctrl+l` を上書きする | E471 は残る。今のファイルの場所も示せない |
| nvim-web-devicons を入れない | 無くても動くが、ファイルの種類が一目で分からない。以前と同じ見た目にする |
| oil.nvim | ツリーを左に出したまま読む使い方に合わない |

netrw を止めても、`gx`（URL を開く）は本体の機能なのでそのまま使える。

## 3. 作業

- [x] `plugins.lua` に nvim-tree を足し、`lua/plugins/nvim-tree.lua` を書く
- [x] `options.lua` の netrw の設定を消し、読み込みを止める
- [x] `keymaps.lua` / `vscode.lua` に `Ctrl+h/j/k/l` を戻し、`<leader>e` と `,fe` を付け替える
- [x] `docs/usage/netrw.md` を `file-tree.md` に改め、README・ARCHITECTURE・CLAUDE.md を直す

## 4. 確かめたこと

- `<leader>e` でツリーが左に開閉する
- ツリーから `Ctrl+l` でエディタへ、`Ctrl+h` でツリーへ移れる。ツリーの中の `Ctrl+k` もウィンドウ移動になる
- `,fe` で、今のファイルの行までツリーが展開される
- `nvim .` でツリーが開く
