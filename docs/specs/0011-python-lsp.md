# 0011 Python の LSP（basedpyright と ruff）を足す

- ステータス: 完了
- 作成日: 2026-12-08
- 完了日: 2026-12-08

## 1. 背景

仕事のリポジトリ（agent-cluster）のバックエンドは Python で、Neovim で読む時間が長い。Python の LSP が無いので、`K` は標準の動き（`pydoc` をターミナルで引く）になり、自分のプロジェクトのクラスでは「No Python documentation found」と出るだけだった。`gd`（定義へ）と `gr`（参照）も効かない。

## 2. 方針

LSP サーバーを 2 つ足す。どちらも brew で入れ、`lsp.lua` の `vim.lsp.enable` に名前を足すだけにする。プラグインは増えない。

| サーバー | 受け持つこと |
|---|---|
| basedpyright | ホバー、定義・参照へ移動、名前の変更、型のエラー |
| ruff | 書き方の指摘（プロジェクトの `pyproject.toml` / `ruff.toml` の設定を読む） |

| 案 | 採らなかった理由 |
|---|---|
| pyright | basedpyright は pyright の派生で、`pyrightconfig.json` をそのまま読み、ホバーなどの機能が多い。CI の pyright より指摘が厳しめに出て困ったら、こちらに替える |
| mypy | まとめて型チェックを走らせる道具で、LSP を持たない。ターミナルで `uv run mypy` を打つ |
| ty | 速いが、まだ開発の途中 |
| ruff だけ | ruff は指摘と整形だけで、ホバーと定義への移動を持たない |

エディタに出る型のエラーは basedpyright の判定で、CI の mypy とは少し違う。最後の判定は CI とする。

## 3. 作業

- [x] `brew install basedpyright ruff`
- [x] `lsp.lua` の `vim.lsp.enable` に `basedpyright` と `ruff` を足す
- [x] README と ARCHITECTURE の LSP の表を直す

## 4. 確かめたこと

agent-cluster の `site-support-agent/backend/app/application/api/routes/orchestration_jobs.py` を開いて確かめた。

- 2 つのサーバーが、`pyproject.toml` のある `site-support-agent/backend` を基点につながる（`.venv` もそこにある）
- `OrchestrationItemResponse` の上のホバーで、クラスの引数と docstring が返る
- 定義への移動で `app/application/api/schemas/orchestration_jobs.py` の定義の行が返る

## 5. 残っていること

- 2026-12-09 追記: basedpyright の既定（`recommended`）は `sa.exc` のような型スタブ由来の「種類が不明」を大量に出し、CI の mypy strict は通るのに警告が残った。`lsp.lua` で `typeCheckingMode = "standard"`（pyright 相当）に落とした。`off` にしなかったのは、本当の型の誤りはエディタで見たいため。mypy は pre-push（`be:pre-push`）で回る
- Python の整形（保存時、`,cf`）は今のまま変えていない。conform の保存時の整形は Python を外してある
