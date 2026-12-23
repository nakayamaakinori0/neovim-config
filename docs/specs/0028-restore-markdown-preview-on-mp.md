# 0028 markdown-preview.nvim を戻して ,mp でブラウザに出す

- ステータス: 完了
- 作成日: 2026-12-23
- 完了日: 2026-12-23

## 1. 背景

spec 0027 で、ふだんは markview、図は snacks.nvim で足りるとして markdown-preview.nvim を消した。やはりブラウザで全体を見たいときがあるので戻す。

## 2. 方針

markdown-preview.nvim を spec 0025 の設定のまま戻し、`,mp` で `:MarkdownPreviewToggle` する。`,mp` は spec 0027 で leaf と一緒に空いたキー。snacks.nvim の図の表示はそのまま使う。

## 3. 作業

- [x] `plugins.lua` に markdown-preview.nvim とビルド処理を戻す
- [x] `lua/plugins/markdown-preview.lua` を戻す
- [x] `,mp` で `:MarkdownPreviewToggle` する
