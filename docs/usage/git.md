# git の差分を読む

AI が書いた変更や過去のコミットを、左右に並べて読む。Neovim 本体の `nvim.difftool` を `git difftool -d` から開く。プラグインは使わない。

差分を見るのは `git difftool -d` に揃える。gitsigns は、変わった行の印と、その場所への移動・元に戻す・blame にだけ使う。

## 見たい範囲を指定して開く

ターミナル（herdr の pane）で打つ。範囲の書き方は `git diff` と同じ。

```sh
git difftool -d HEAD                 # 手元の変更（まだコミットしていないもの）
git difftool -d origin/main          # リモートと手元
git difftool -d <commit>^ <commit>   # 1 つのコミット
git difftool -d main...<branch>      # ブランチ（PR と同じ範囲）
```

新しい nvim が立ち上がり、上に左右の diff（左が変更前）、下に変わったファイルの一覧が出る。一覧の頭の文字は `M` が変更、`A` が追加、`D` が削除。

| キー | 動作 |
|---|---|
| `]q` / `[q` | 次 / 前のファイルへ（一覧の行で `Enter` でもよい） |
| `]c` / `[c` | ファイルの中で次 / 前の変更へ |
| `:qa` | 終わる（元のターミナルに戻る） |

名前を変えたファイルは「名前を変えた」とは出ず、前の名前が `D`、新しい名前が `A` として別々に並ぶ。

## 読みながら直す・定義に飛ぶ

右のファイルの中身が手元のファイルと同じなら、git は右に実物のファイルを渡す。そのまま直して `:w` でき、`gd` で定義に飛んで `Ctrl+o` で差分に戻れる。中身が違うファイルは一時コピーで、直しても閉じると消える。

| 範囲 | 右に開くもの |
|---|---|
| `HEAD`、`origin/main`（手元の変更） | 実物のファイル |
| `@~1 @`、`main...HEAD`（今のブランチ） | 実物のファイル（まだコミットしていない変更が無ければ） |
| `main...<別のブランチ>` | そのブランチで手元と違うファイルは一時コピー |

別のブランチや PR を読むときは、先にそのブランチに移ってから開く。

```sh
git switch <branch>          # PR なら gh pr checkout <番号>
git difftool -d main...HEAD
```

## AI と並べて開く（ide review）

herdr の中で `ide review <範囲>` と打つと、左に `git difftool -d <範囲>`、右に AI を並べた tab が開く。範囲は 1 つの引数で書き（`main...`、`<commit>^!` など）、省くと `HEAD`。中身は `~/dotfiles/bash_script/ide.sh`。

## コミットの指し方

ハッシュをコピーしなくても指せる。

| 書き方 | 指すもの |
|---|---|
| `@~1 @` | 最新のコミット（`@` は `HEAD` の短縮）。1 つ前なら `@~2 @~1` |
| `<commit>^!` | そのコミット 1 つ。`<commit>^ <commit>` と同じ |
| `3482^!` | ハッシュは、ほかと被らない頭の数文字でよい |
| `':/文字列^!'` | メッセージにその文字列を含む、いちばん新しいコミット |

```sh
git difftool -d @~1 @
git difftool -d 3482^!
```

## 使うための設定（~/.gitconfig）

設定は `~/dotfiles/git/difftool.gitconfig` にあり、`~/dotfiles/setup.sh` が `~/.gitconfig` の `include.path` に足す。中身は次のとおり。

```ini
[diff]
	tool = nvim_difftool
[difftool]
	prompt = false
[difftool "nvim_difftool"]
	cmd = nvim -c \"packadd nvim.difftool\" -d \"$LOCAL\" \"$REMOTE\"
```

## 開いているファイルの変わった行（gitsigns）

| キー | 動作 |
|---|---|
| `]h` / `[h` | 次 / 前の変わった部分へ |
| `,gr` | その部分だけ元に戻す |
| `,gb` | その行の blame |

## ステージ・コミット・rebase など

ターミナルで git コマンドを打つ。

衝突したら、そのファイルを nvim で開いて `/<<<<<<<` で印を探し、手で直す。直したら `git add <file>` して `git rebase --continue`（merge なら `git commit`）。
