# ARCHITECTURE

この Neovim 設定の全体の構造と、各部分が何を担当しているかをまとめる。読む順番は [読み方ガイドライン.md](読み方ガイドライン.md) を参照。

## 1. 方針

**Neovim 0.12 の本体機能でできることは本体に任せ、プラグインは本体にない機能だけに使う。**（[spec 0001](specs/0001-neovim-rearchitecture.md)）

| 機能 | 担当 | 本体 / プラグイン |
|---|---|---|
| プラグイン管理 | `vim.pack` | 本体 |
| LSP の起動 | `vim.lsp.config` / `vim.lsp.enable` | 本体 |
| 補完 | `vim.lsp.completion` | 本体 |
| ハイライト・インデント | `vim.treesitter` | 本体（パーサーの入手だけ nvim-treesitter） |
| 全文検索からの置換 | `:grep` + quickfix（`:cdo`） | 本体 |
| コメントアウト | `gc` | 本体 |
| ファジー検索 | telescope | プラグイン |
| 差分を左右に並べて読む | `nvim.difftool`（`git difftool -d` から開く） | 本体 |
| 行ごとの git の変更表示 | gitsigns | プラグイン |
| nvim の中での差分・ステージ・履歴 | vim-fugitive（[spec 0009](specs/0009-add-vim-fugitive.md)） | プラグイン |
| 範囲全体の差分をファイルツリーで読む | diffview.nvim（[spec 0020](specs/0020-add-diffview.md)） | プラグイン |
| 整形 | conform | プラグイン |
| キーの一覧表示 | which-key | プラグイン |
| ファイラー | oil.nvim（[spec 0017](specs/0017-replace-nvim-tree-with-oil.md)） | プラグイン |
| Markdown の整形表示 | markview.nvim（[spec 0019](specs/0019-restore-markview.md)） | プラグイン |
| Markdown を leaf で見る | `:terminal leaf --watch`（`,mp`。[spec 0021](specs/0021-open-leaf-in-terminal.md)） | 本体 |
| Mermaid の図をブラウザで見る | markdown-preview.nvim（`:MarkdownPreviewToggle`。[spec 0025](specs/0025-restore-markdown-preview.md)） | プラグイン |

## 2. 起動の流れ

`init.lua` は読み込む順番だけを書いている。

```
init.lua
 ├─ 1. config/options.lua   leader（<Space>）と localleader（,）を決める。オプション
 ├─ 2. config/keymaps.lua   すべてのキーマップ（プラグインと LSP の分も）
 ├─ 3. config/autocmds.lua  オートコマンド
 ├─ 4. config/plugins.lua   vim.pack.add() でプラグインを読み込み、plugins/<name>.lua を順に require
 │     └─ plugins/solarized.lua, telescope.lua, … , codetour.lua
 └─ 5. config/lsp.lua       LSP サーバーを有効にし、つながったときの処理を登録
```

順番の理由は次のとおり。

- **options が最初**: leader を決める前にキーマップを張ると、`<leader>` が既定の `\` で登録されてしまうため
- **keymaps がプラグインより前**: それでも動くように、プラグインの関数はキーを押したときに `require` している（6 章）
- **lsp が最後**: `vim.lsp.config` の既定値を nvim-lspconfig（プラグイン）から読むため

VS Code の中（vscode-neovim）では、`init.lua` の頭で `config/vscode.lua` だけを読んで終わる（spec 0008）。画面・検索・git・LSP は VS Code が受け持つ。options / keymaps / autocmds とは共通にせず、leader や編集のキーも `vscode.lua` に自前で書く。VS Code の中で何が効いているかを、`vscode.lua` だけ読めば分かるようにするため。

## 3. ファイルの担当

```
init.lua                  読み込み順だけ
nvim-pack-lock.json       プラグインのコミットを固定するロックファイル（vim.pack が書く）
stylua.toml               Lua の整形ルール（スペース 2、列幅 120）
lua/config/
  options.lua             オプション
  keymaps.lua             キーマップすべて
  autocmds.lua            オートコマンド（グループ名は user_ で始まる）
  plugins.lua             プラグインの一覧、build 処理、setup ファイルの読み込み
  lsp.lua                 診断表示、LSP サーバーの設定と有効化、補完
  vscode.lua              VS Code の中（vscode-neovim）の設定すべて。ほかの config とは共通にしない
lua/plugins/<name>.lua    プラグインごとの setup()。キーマップは書かない
lua/custom/codetour/      自作プラグイン（.tours/ のツアーを :TourLoad で読む）
lua/custom/note.lua       テンプレートを選んでノートを作る（,nn。spec 0014）
docs/specs/               開発計画（NNNN-<title>.md）
docs/usage/               使い方メモ（<topic>.md）
```

## 4. プラグイン管理（vim.pack）

`lua/config/plugins.lua` が担当する。

| 仕組み | 内容 |
|---|---|
| 追加 | `vim.pack.add({ ... })` に URL を足す。初回起動時に `~/.local/share/nvim/site/pack/core/opt/` へ clone される |
| 固定 | `nvim-pack-lock.json` にコミットが記録される。git で管理しているので、別のマシンでも同じ版になる |
| 依存 | **解決しない**。依存されるプラグイン（plenary）を配列の前に置く |
| build | `PackChanged` autocmd で、インストール・更新のときにだけ実行する（fzf-native の `make`、treesitter の `:TSUpdate`） |
| 設定 | `vim.pack.add()` の後に `require("plugins.<name>")` を並べ、各ファイルで `setup()` を呼ぶ |

遅延読み込みはしない。プラグインが少なく、起動時間への影響が小さいため。

## 5. LSP と補完

`lua/config/lsp.lua` が担当する。

**nvim-lspconfig はデータとしてだけ使う。** このプラグインの `lsp/<server>.lua`（cmd・filetypes・root_markers の既定値）を本体の `vim.lsp.config` が自動で読む。`require("lspconfig").xxx.setup()` は使っていない。

| サーバー | 対象 | 中身 |
|---|---|---|
| `ts_ls` | ts / js / vue | プロジェクトの `node_modules/typescript` を使う（5 未満なら `~/.local/share/nvim/tsserver5` の TS 5 に差し替える）。`.vue` は `@vue/typescript-plugin` 経由 |
| `vue_ls` | vue | テンプレートと CSS。`<script>` の型は `ts_ls` に転送する |
| `eslint` | js / ts / vue | プロジェクトの eslint を使う |
| `lua_ls` | lua | lazydev が Neovim の API を補う |
| `basedpyright` | python | ホバー・定義・参照・名前の変更・型のエラー。プロジェクトの `.venv` と `pyrightconfig.json` を読む（[spec 0011](specs/0011-python-lsp.md)） |
| `ruff` | python | 書き方の指摘。プロジェクトの ruff の設定を読む |
| `phpantom_lsp` | php | ホバー・定義・参照（[spec 0022](specs/0022-php-lsp.md)） |

Vue ファイルを開いたときの関係:

```
.vue ファイル
 ├─ vue_ls ───── テンプレート・CSS
 │     └─ <script> の型の問い合わせ ──→ ts_ls
 └─ ts_ls ────── @vue/typescript-plugin（brew の vue-language-server 同梱）
                  └─ プロジェクトの node_modules/typescript
                     （5 未満なら ~/.local/share/nvim/tsserver5 の TS 5）
```

LSP がバッファにつながると（`LspAttach`）、2 か所で処理が走る。

| 場所 | グループ | やること |
|---|---|---|
| `lsp.lua` | `lsp_attach` | 補完を有効にする（入力中に自動表示）、カーソル下の単語のハイライト |
| `keymaps.lua` | `lsp_keymaps` | `gd` / `gr` などのキーマップを、そのバッファにだけ張る |

**制約**: TypeScript 7 のプロジェクトと、`node_modules` がない場所では `ts_ls` が動かない（tsserver がないため）。TS 7.1 で `tsc --lsp` に移るかを検討する（spec 0001）。

**TS 4 系のプロジェクト**: brew の vue-language-server 3 系の `@vue/typescript-plugin` は TS 5 以上が前提で、TS 4 の tsserver では `getDocumentHighlights` などが落ちる。`ts_ls` の `before_init` でプロジェクトの `node_modules/typescript/package.json` のメジャーバージョンを読み、5 未満のときだけ `tsserver.path` を TS 5 に向ける。常に差し替えないのは、ふだんは CI と同じバージョンで型チェックしたいため。代わりに、TS 4 系のプロジェクトでは nvim と build の型チェック結果がずれることがある（spec 0023）。

## 6. キーマップ

**`lua/config/keymaps.lua` 1 か所にすべて書く**（VS Code の中の分だけは `lua/config/vscode.lua`）。各プラグインの setup ファイルにはキーマップを書かない。

| 決まり | 理由 |
|---|---|
| 標準のキーを上書きするのは `jj` と `H` / `L` と `Ctrl+h/j/k/l`（ウィンドウ移動）だけ。VS Code の中では `j` / `k`（畳んだ範囲を開かずに動くため）も | 標準のキー操作をそのまま覚えるため。上書きするときは理由をコメントに書く |
| プラグインの関数は `function() require(...)... end` で包む | keymaps.lua はプラグインより先に読まれるため |
| LSP のキーは `LspAttach` でバッファごとに張る | 全体に張ると、LSP のないファイルで本体の `gd` などを潰すため |
| VS Code の中のキーは `config/vscode.lua` に、nvim と同じキーで書く | nvim と VS Code で同じ手癖で操作するため。`jj` だけは `settings.json` の `vscode-neovim.compositeKeys` に書く |
| よく使うキーは `<leader>`（`<Space>`）+ 小文字 1 文字 | よく使うものほど短く、単純に押せるようにする。`<leader>` の後ろを 2 文字以上にしない |
| たまに使うキーは `,` + 小文字 2 文字以上。1 文字目が種別、2 文字目からが詳細（`,gs`、`,nn`） | 種別から引けるので、数が増えても覚えやすい |
| `<leader>` でも `,` でも大文字は基本使わない | Shift を足すと押しにくく、小文字との押し間違いも起きるため |
| 接頭辞ごとにグループにする | which-key の表示名を `plugins/which-key.lua` で付けている |

| 接頭辞 | グループ |
|---|---|
| `,b` | バッファ |
| `,c` | code（整形、コードアクション、診断） |
| `,f` | file（パスのコピー、隠しファイルも含めた検索） |
| `,g` | git（ハンクのステージ・元に戻す、blame） |
| `,t` | ツアーとターミナル |

## 7. 外部ツール

LSP サーバー・フォーマッター・tree-sitter CLI は **brew で入れる**（`~/dotfiles/Brewfile`）。npm のグローバルインストールと mason は使わない。nodenv で Node のバージョンを切り替えると、npm で入れたコマンドが見つからなくなるため。

| ツール | 使う場所 |
|---|---|
| lua-language-server、typescript-language-server、vue-language-server、vscode-langservers-extracted、basedpyright、ruff | `lsp.lua` |
| stylua、shfmt、eslint_d | `plugins/conform.lua` |
| tree-sitter-cli | `plugins/treesitter.lua`（パーサーのビルド） |

## 8. 状態ファイルの置き場所

設定リポジトリの外に置かれ、git には入らない。

| 中身 | 場所 |
|---|---|
| プラグイン本体 | `~/.local/share/nvim/site/pack/core/opt/` |
| treesitter のパーサー | `~/.local/share/nvim/site/parser/` |
| undo の履歴（`undofile`） | `~/.local/state/nvim/undo/` |
| ログ | `~/.local/state/nvim/` |
