# Neovim 設定

Neovim 本体の機能を最大限使い、プラグインは最低限にした設定。方針は [docs/specs/0001](docs/specs/0001-neovim-rearchitecture.md)。

構造は [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)、読む順番は [docs/読み方ガイドライン.md](docs/読み方ガイドライン.md) にある。

## 必要なもの

- Neovim 0.12 以上
- CLI ツールはすべて brew で入れる（npm のグローバルインストールは使わない）

```sh
brew install neovim tree-sitter-cli \
  lua-language-server typescript typescript-language-server vue-language-server vscode-langservers-extracted \
  basedpyright ruff phpantom-lsp \
  stylua shfmt prettier eslint eslint_d
```

## 構成

```
init.lua                 # 読み込み順だけを書く
nvim-pack-lock.json      # vim.pack のロックファイル（git 管理）
lua/config/
  options.lua            # オプション
  keymaps.lua            # キーマップ（プラグイン・LSP の分も含めてすべて）
  autocmds.lua           # オートコマンド
  plugins.lua            # vim.pack.add() と各プラグイン設定の読み込み
  lsp.lua                # vim.lsp.config / vim.lsp.enable、補完
  vscode.lua             # VS Code の中（vscode-neovim）ではこれだけ読む
lua/plugins/<name>.lua   # プラグインごとの setup()
lua/custom/              # 自作（codetour、note）
docs/specs/              # 開発計画（NNNN-<title>.md）
docs/usage/              # 使い方メモ（<topic>.md）
```

## プラグイン

一覧は `lua/config/plugins.lua` にある。どの機能を本体とプラグインのどちらが受け持つかは [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) を参照。

補完は本体の `vim.lsp.completion`（入力中に自動表示、`<C-y>` で確定）。ファイラーは oil.nvim（`<leader>e` で今のファイルのディレクトリを開閉）。

## LSP

| 言語 | サーバー |
|---|---|
| TypeScript / JavaScript | `ts_ls`（プロジェクトの `node_modules/typescript` を使う。4 系のプロジェクトだけ nvim 専用の TS 5 を使う） |
| Vue | `vue_ls`（HTML/CSS）+ `ts_ls`（`<script>`） |
| ESLint | `eslint`（プロジェクトの eslint を使う） |
| Lua | `lua_ls` |
| Python | `basedpyright`（ホバー・定義・型のエラー）+ `ruff`（書き方の指摘） |
| PHP | `phpantom_lsp` |

TypeScript 7 のプロジェクトと `node_modules` がない場所では `ts_ls` が動かない（tsserver がないため）。理由と移行方針は spec 0001 を参照。

TypeScript 4 系のプロジェクト（ba-xba-frontend の 4.4.4 など）では、nvim の中だけ TS 5 を使う。build と型チェックの結果がずれることがある。理由は spec 0023 を参照。

## よく使う操作

| 操作 | 方法 |
|---|---|
| プラグイン更新 | `:lua vim.pack.update()` → 確認バッファで `:write` |
| プラグイン削除 | `plugins.lua` から消して `:lua vim.pack.del({ "名前" })` |
| 更新を戻す | `git checkout -- nvim-pack-lock.json` → `:restart` → `:lua vim.pack.update(nil, { target = "lockfile" })` |
| パーサー更新 | `:TSUpdate` |
| 整形 | `,cf` |

## VS Code（vscode-neovim）

VS Code の中（vscode-neovim）では `lua/config/vscode.lua` だけを読む。キーは nvim と同じで、VS Code のコマンドに割り当てている。`jj` だけは VS Code の `settings.json` に書く。

```jsonc
"vscode-neovim.compositeKeys": {
  "jj": { "command": "vscode-neovim.escape" }
}
```
