# 0023 TypeScript 4 系のプロジェクトでは nvim の中だけ TS 5 を使う

- ステータス: 完了
- 作成日: 2026-12-21
- 完了日: 2026-12-21

## 1. 背景

ba-xba-frontend（`package.json` の TypeScript は 4.4.4）で `.ts` を開くと、カーソルを動かすたびに次のエラーが出る。

```
TypeScript Server Error (4.4.4)
Cannot read properties of undefined (reading 'getSourceFile')
    at getDocumentHighlights (.../node_modules/typescript/lib/tsserver.js)
    at .../vue-language-server/3.3.14/.../@volar/typescript/lib/node/proxyLanguageService.js
```

`ts_ls` はプロジェクトの `node_modules/typescript` で動かしている（spec 0001）。そこに brew の vue-language-server 3 系に入っている `@vue/typescript-plugin` を読ませている。この 2 つの組み合わせで落ちる。

- `@vue/typescript-plugin`（Volar 3 系）は TS 5 以上が前提
- TS 4.4.4 の tsserver では、カーソル下の単語をハイライトするとき（`documentHighlight`）に中で `undefined` を読んで落ちる

## 2. 方針

プロジェクトの TS が 5 未満のときだけ、`ts_ls` が使う tsserver を nvim 専用に入れた TS 5 に差し替える。

| | 使う TS |
|---|---|
| プロジェクト（`package.json`・build・CI） | プロジェクトの TS のまま（触らない） |
| nvim の補完・エラー表示 | `~/.local/share/nvim/tsserver5` の TS 5 |

`ts_ls` の `before_init` で、プロジェクトの `node_modules/typescript/package.json` のメジャーバージョンを読む。5 未満のときだけ `tsserver.path` を TS 5 に向ける。

| 案 | 採らなかった理由 |
|---|---|
| どのプロジェクトでも TS 5 を使う | ふだんは CI と同じバージョンで型チェックしたい（spec 0001 の方針） |
| プロジェクトの TS を 5 に上げる | 業務のリポジトリの build に響く。エディタの都合で上げるものではない |
| vue-language-server を TS 4 で動く古い版に下げる | brew の版を固定することになり、他の Vue 3 のプロジェクトで困る |
| `documentHighlight` を切る | ハイライト以外でも落ちる機能があるかもしれず、もとを直していない |
| brew の TypeScript を使う | brew では 7（ネイティブ版）が入り、tsserver が無い |
| mise の node のグローバルに入れる | node を上げるとグローバルのパッケージが消える |

### 既知の制約

TS 4 系のプロジェクトでは、nvim（TS 5）と build（プロジェクトの TS）で型チェックの結果がずれることがある。nvim で赤線が出なくても build で型エラーになることがあるので、最終確認は build で行う。

## 3. 作業

- [x] `npm i --prefix ~/.local/share/nvim/tsserver5 typescript@5`（5.9.3 が入った）
- [x] `lsp.lua` の `ts_ls` に `before_init` を足す
- [x] README と ARCHITECTURE の LSP の説明を直す

## 4. 確かめたこと

ba-xba-frontend の `composables/useHpBulkGeneration.ts` を headless の nvim で開いて確かめた。

- `ts_ls` の `init_options.tsserver.path` が `~/.local/share/nvim/tsserver5/node_modules/typescript/lib` になっている
- `textDocument/documentHighlight` を投げてもエラーにならない
