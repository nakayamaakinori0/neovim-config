# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## コードベースの概要

Neovim 0.12 の設定。プラグイン管理は本体の `vim.pack`。方針は「本体機能を最大限使い、プラグインは最低限」（`docs/specs/0001-neovim-rearchitecture.md`）。
構成は `README.md` にある。プラグインは `lua/config/plugins.lua`、キーマップは `lua/config/keymaps.lua` を読む（一覧は別に持たない）。

## 開発計画（spec）
- 新しい開発は `docs/specs/` に spec を Markdown で追加してから進める
- ファイル名は `NNNN-<kebab-case-title>.md`（4 桁連番）。詳細は `docs/specs/README.md`

## 使い方メモ
- Neovim の使い方メモは `docs/usage/<kebab-case-topic>.md` に話題ごとに書く（番号なし）

## 書き方の決まり
- プラグインを足すときは `lua/config/plugins.lua` の `vim.pack.add()` に追加し、`lua/plugins/<name>.lua` で `setup()` を明示的に呼ぶ
- `vim.pack` は依存を解決しないので、依存されるプラグインを配列の前に置く
- build が要るプラグインは `plugins.lua` の `PackChanged` autocmd に書く
- LSP は `lua/config/lsp.lua` に `vim.lsp.config` / `vim.lsp.enable` で書く
- キーマップはできるだけ標準に寄せる。標準のキーを上書きするのは `jj` と `H` / `L` と `Ctrl+h/j/k/l`（VS Code の中では `j` / `k` と `m` も）だけにしていて、新しく上書きするときは理由をコメントに書く
- よく使うキーは `<leader>`（`<Space>`）+ 小文字 1 文字にする。`<leader>` の後ろを 2 文字以上にしない。大文字は基本使わない
- たまに使うキーは `,`（localleader）+ 小文字 2 文字以上にする。1 文字目を種別（`g` = git、`m` = マークなど）、2 文字目からを詳細にする（`,gs`、`,md`）。ここでも大文字は基本使わない
- キーマップはすべて `lua/config/keymaps.lua` に書く（VS Code の中の分は `lua/config/vscode.lua`。nvim の設定とは共通にしない）。プラグインの関数は押したときに `require` する（keymaps.lua はプラグインより先に読まれるため）。LSP のキーマップは同ファイルの `LspAttach` でバッファごとに張る
- CLI ツール（LSP サーバー・フォーマッター）は brew で入れる。npm のグローバルインストールと mason は使わない
- 自作の機能（`lua/custom/` や、キーマップ・autocmd の中の独自の処理）は、足してから 1 週間使わなかったら消す。足した日は spec の作成日・追記の日付で分かる

## 開発コマンド
- 設定の反映: `:restart`
- プラグイン更新: `:lua vim.pack.update()`（確認バッファで `:write`）
- 整形: `stylua init.lua lua/`（`stylua.toml`: スペース 2、列幅 120）
- 起動確認: `nvim --headless +qa` でエラーが出ないこと
