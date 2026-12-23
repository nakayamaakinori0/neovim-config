# 0021 ,mp で leaf を :terminal に開く

- ステータス: 廃止（2026-12-23。spec 0027 で leaf をやめたため（Mermaid の図の配置が変わる。ふだんは markview、図は snacks.nvim で見る））
- 作成日: 2026-12-18
- 完了日: 2026-12-18

## 1. 背景

Markdown は Neovim で書き、leaf（ターミナルの Markdown ビューア）で見る（spec 0006）。leaf は herdr の別 pane で動かしていて、見るたびに pane を移ってパスを打つ手間がある。

spec 0019 で `:terminal` に leaf を開く `,mp` を試したが、開いた直後はノーマルモードでキーが leaf に届かず、やめた。

## 2. 方針

`,mp` で、今の窓に `:terminal leaf --watch <今のファイル>` を開き、続けて `startinsert` でターミナルモードに入る。spec 0019 で困ったのは `startinsert` が無かっただけだった。

| 項目 | 中身 |
|---|---|
| `,mp` | 今の窓で leaf を開いて今のファイルを見る |
| 終わり方 | leaf の `q` で終了し、`[Process exited 0]` が出たら何かキーを押すと元のファイルに戻る |
| 見直し | 書き直して保存したら、もう一度 `,mp` を押す。leaf は起動が速いので、プロセスを残しておく価値が薄い |
| which-key | `,m` のグループ（`markdown`）に入る |

はじめは `charliie-dev/leaf.nvim`（snacks.nvim の浮動ターミナルで leaf を開くプラグイン）を入れたが、やっていることは「ウィンドウを出す → `leaf --watch <パス>` を動かす → ターミナルモードに入る」だけで、本体の `:terminal` で足りた。snacks.nvim を terminal のためだけに入れるのは「本体でできることは本体で」（spec 0001）に合わないので、両方とも外した。

| 案 | 採らなかった理由 |
|---|---|
| leaf.nvim + snacks.nvim | 上のとおり、本体の 1 行で足りる |
| 浮動ウィンドウに自作で開く（`nvim_open_win` + `jobstart`） | 窓の大きさの計算と後始末で 30 行ほど要る。同じ窓で足りる |
| `:vsplit` で左右に分ける | leaf の窓とのあいだで毎回ターミナルモードの出入りが要る。それを消すにはターミナルモードのキーマップと autocmd が要る |
| herdr の pane のまま | 見るたびに pane を移ってパスを打つ |

## 3. 作業

- [x] `keymaps.lua` に `,mp` を足す
- [x] `docs/usage/markdown.md` と ARCHITECTURE の表を直す
- [x] 試しに入れた leaf.nvim と snacks.nvim を外す（`vim.pack.del`）

## 4. 確かめたこと

- `[context]` のようにグロブ文字を含むファイル名でも開ける（パスを `shellescape` してシェルに渡す）
- `nvim --headless +qa` でエラーが出ない
