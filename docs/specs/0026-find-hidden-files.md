# 0026 隠しファイルも探すキーを足す

- ステータス: 完了
- 作成日: 2026-12-23
- 完了日: 2026-12-23

## 1. 背景

`<leader><space>`（telescope の find_files）と `<leader>/`（live_grep）は隠しファイルを探さない。`.github/workflows/msa-deploy-core.yaml` のような `.github/` の下のファイルが見つからなかった。

## 2. 方針

既定のキーはそのままにして、隠しファイルも探すキーを `,f`（file）グループに足す。`.gitignore` は守り、`.git/` の中は外す。キーは `<leader><space>` と `<leader>/` に合わせて覚えやすくした。

| キー | 中身 |
|---|---|
| `,f<Space>` | find_files に `hidden = true` を渡す |
| `,f/` | live_grep の rg に `--hidden --glob !.git` を足す |

| 案 | 採らなかった理由 |
|---|---|
| `<leader><space>` と `<leader>/` を隠しファイル込みに変える | 普段は隠しファイルが要らず、候補が増えるだけ |
| 必要なときに `:Telescope find_files hidden=true` を打つ | 打つのが長い |
| `findfunc` で `:find` に rg を使う | telescope で足りる |

## 3. 作業

- [x] `keymaps.lua` に `,f<Space>` と `,f/` を足す
- [x] ARCHITECTURE の `,f` の説明と `docs/usage/search-and-replace.md` を直す

## 4. 確かめたこと

- `nvim --headless +qa` でエラーが出ない
