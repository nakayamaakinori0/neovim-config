# 0029 名前を打っている途中でも LSP の補完を出す

- ステータス: 廃止
- 作成日: 2026-12-25
- 完了日: 2026-12-25
- 廃止日: 2026-12-25

## 廃止の理由

素の Vim の補完（`Ctrl+n`、`Ctrl+x` `Ctrl+o`）を手で出すのに慣れたいので、足した `triggerCharacters` を消して元に戻した。自動で出るのは、これまでどおりサーバーが決めた文字（`.` など）を打ったときだけ。

## 1. 背景

`vim.lsp.completion.enable(... { autotrigger = true })` で補完を自動で出しているが、出るのはサーバーが決めた `triggerCharacters`（`.`、`:` など）を打ったときだけ。名前を打っている途中では `Ctrl+x` `Ctrl+o` を押さないと出ない。

## 2. 方針

`:h lsp-autocompletion` のとおり、`LspAttach` で `triggerCharacters` に英字・数字・`_` を足してから `enable` する。1 文字打つごとに LSP の候補が出る。

`set autocomplete` と `'complete'` に `o` を足す方法は使わない。LSP の omnifunc は答えを非同期で返す（`-2` を返して後から `complete()` を呼ぶ）ので、自動補完の仕組みとかみ合うか分からないため。

バッファの単語は混ざらない。コメントの中や LSP の無いファイルでは、これまでどおり `Ctrl+n` を使う。

## 3. 作業

- [x] `lsp.lua` の `LspAttach` で `triggerCharacters` を足す
- [x] `docs/usage/completion.md` を直す
