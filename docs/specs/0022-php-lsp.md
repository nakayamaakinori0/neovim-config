# 0022 PHP の LSP（phpantom_lsp）を足す

- ステータス: 完了
- 作成日: 2026-12-18
- 完了日: 2026-12-18

## 1. 背景

仕事で ba-site-backend（Laravel）の PHP を Neovim で読むことが増えた。PHP の LSP が無いので、`gd`（定義へ）・`gr`（参照）・`K`（ホバー）が効かない。

## 2. 方針

LSP サーバーを 1 つ足す。brew で入れ、`lsp.lua` の `vim.lsp.enable` に名前を足すだけにする。プラグインは増えない。

| 案 | 採らなかった理由 |
|---|---|
| intelephense | いちばん定番だが brew に無く、npm のグローバルインストールが要る |
| phpactor | brew に無く、composer か phar で入れることになる |

phpantom_lsp は brew の `phpantom-lsp` で入り、nvim-lspconfig に `lsp/phpantom_lsp.lua` がある。新しく実績は少ないので、足りなければ intelephense を決まりの例外として検討する。

## 3. 作業

- [x] `brew install phpantom-lsp`
- [x] `lsp.lua` の `vim.lsp.enable` に `phpantom_lsp` を足す
- [x] README と ARCHITECTURE の LSP の表を直す

## 4. 確かめたこと

ba-site-backend の `application/app/Services/WebsiteDraftService.php` を開いて確かめた。

- `phpantom_lsp` がつながる。基点は `.git` のある ba-site-backend の最上位（`composer.json` は `application/` の下にあるが、root_markers の順で `.git` が先に当たる）
- `$this->setFileJobs(...)` で定義への移動をすると、同じファイルの 402 行目（定義の行）が返る
- 同じ所のホバーで、docstring（「Jobの登録」）とメソッドの型が返る
