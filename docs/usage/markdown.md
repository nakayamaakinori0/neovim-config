# Markdown

Markdown は Neovim で書く。

## 整形して見る（markview.nvim）

| キー | 動作 |
|---|---|
| `,mv` | 今のバッファの整形表示を切り替える（`:Markview toggle`） |

開いただけでは整形しない。見出し・表・チェックボックス・コードブロックを整えて見たいときに `,mv` を押す。整形中もそのまま編集でき、カーソルのある行だけ生の記号に戻る。

## Mermaid の図を見る（snacks.nvim）

```` ```mermaid ```` ブロックにカーソルを置くと、図が画像で float に出る。mermaid-cli（`mmdc`）で PNG にするので、配置は GitHub などの mermaid と同じになる（spec 0027）。

## ブラウザで見る（markdown-preview.nvim）

| キー | 動作 |
|---|---|
| `,mp` | 今のファイルをブラウザでプレビューする／閉じる（`:MarkdownPreviewToggle`） |

保存しなくても書いた内容がブラウザに反映される（spec 0028）。
