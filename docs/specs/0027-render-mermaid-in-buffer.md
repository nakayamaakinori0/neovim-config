# 0027 Mermaid の図を nvim のバッファの中に画像で出す

- ステータス: 完了
- 完了日: 2026-12-23
- 作成日: 2026-12-23

## 1. 背景

AI とのやりとりを文字だけで読むと疲れるので、流れや構造の説明は Mermaid の図で受け取りたい。今の見方はどちらも合わない。

- leaf（`,mp`）: 図を ASCII で描き直すので、箱と線の配置が mermaid と変わる（spec 0025）
- markdown-preview.nvim: ブラウザに出るので、ターミナルから目が離れる

Ghostty は kitty の画像プロトコルに対応していて、herdr の中でも `chafa` で PNG が出ることを確かめた（2026-12-23）。

## 2. 方針

snacks.nvim の image を使い、Markdown の ```` ```mermaid ```` ブロックを mermaid-cli で PNG にして、バッファの中に出す。配置は mermaid と同じになる。

| 項目 | 中身 |
|---|---|
| プラグイン | snacks.nvim。image だけ有効にし、ほかの機能は使わない |
| CLI | `brew install mermaid-cli`（`mmdc`）。npm のグローバルインストールは使わない |
| 使い方 | AI に図を `.md` に書かせ、nvim で開いて mermaid ブロックにカーソルを置く |
| herdr | herdr は Unicode placeholder を通さないので、herdr の中では `SNACKS_WEZTERM=1` で WezTerm 扱いにし、バッファの中ではなくカーソル位置の float に出す |

| 案 | 採らなかった理由 |
|---|---|
| AI に ASCII の図で出させる | 込み入った図は崩れやすい |
| `mmdc` で PNG にして `chafa` で出す | Claude Code の `!` の出力は画像にならず、毎回別のペインで打つ手間がある |
| markdown-preview.nvim | ターミナルから目が離れる |

ふだんの Markdown は markview（`,mv`）、図は snacks で足りるので、leaf（`,mp`、spec 0021・0024）と markdown-preview.nvim（spec 0025）は消す。markdown-preview.nvim は spec 0028 で `,mp` に戻した。

### 依存

| 依存 | 用途 | 備考 |
|---|---|---|
| snacks.nvim | 画像の表示 | ほかのプラグインには依存しない。機能の多い大きなプラグインだが、image 以外は有効にしないので起動や挙動には効かない |
| mermaid-cli（`mmdc`） | mermaid を PNG にする | Chromium を抱えていて 370MB と重い。本物の mermaid.js で描いて配置をそろえるにはブラウザが要る（消した markdown-preview.nvim も Node 同梱でブラウザを使っていた） |
| treesitter の markdown パーサー | mermaid ブロックを見つける | もともと入っている |

`:checkhealth snacks` が求める `magick`・`gs`・`tectonic` は、PNG 以外の画像・PDF・LaTeX 用なので入れない。

`mmdc` を自分で呼んで float に出す処理を `lua/custom/` に書けば snacks.nvim は要らないが、kitty の画像プロトコルや herdr への対応を自分で持つことになるので採らない。

## 3. 作業

- [x] `brew install mermaid-cli`
- [x] `plugins.lua` に snacks.nvim を足し、`lua/plugins/snacks.lua` で image だけ有効にする
- [x] herdr の中の nvim で、mermaid ブロックが画像で出ることを確かめる（float で出た。2026-12-23）
- [x] leaf（`,mp`）と markdown-preview.nvim を消す
