# 0025 markdown-preview.nvim を戻してブラウザに出す

- ステータス: 廃止（2026-12-23。spec 0027 で Mermaid の図を snacks.nvim でバッファから見られるようになったため）
- 作成日: 2026-12-22
- 完了日: 2026-12-22

## 1. 背景

spec 0006 で、Mermaid の図も leaf で見られるとして markdown-preview.nvim を外した。leaf はターミナルの中で図を描き直すので、箱と線の配置が mermaid（mermaid-cli や GitHub）と変わる。線の重なりを直した図が、leaf では別の形に見えて、どの線の話か分からなくなった。

## 2. 方針

markdown-preview.nvim を戻し、Mermaid の図を見るときだけ `:MarkdownPreviewToggle` でブラウザに出す。キーマップは、使うと分かってから足す。ふだんの Markdown は今までどおり leaf（`,mp`）で見る。

| 項目 | 中身 |
|---|---|
| ビルド | `PackChanged` で `mkdp#util#install()` を呼び、Node 同梱のビルド済みバイナリを落とす（spec 0002 と同じ） |
| 設定 | spec 0006 で消す前の `lua/plugins/markdown-preview.lua` をそのまま戻す |

| 案 | 採らなかった理由 |
|---|---|
| leaf のまま見る | 図の配置が mermaid と違うので、図の確認に使えない |
| mermaid-cli で PNG にして開く | 保存のたびにコマンドを打つ手間がある |

## 3. 作業

- [x] `plugins.lua` に markdown-preview.nvim とビルド処理を足す
- [x] `lua/plugins/markdown-preview.lua` を戻す
