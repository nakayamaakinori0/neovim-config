-- ファイラー（spec 0017）。ディレクトリを今のウィンドウにバッファとして開き、行を書き換えて :w でファイルを操作する
-- アイコンは出さない（spec 0017）。ディレクトリは名前の最後に / が付くので区別できる
require("oil").setup({
  -- nvim . のようにディレクトリを開いたら oil で開く。netrw は options.lua で止めている
  default_file_explorer = true,
  -- ディレクトリの中身が変わったら一覧を読み直す。既定では開いたときに読むだけで、,nn のノートを :w しても一覧に出ないため
  watch_for_changes = true,
  view_options = {
    -- ドットファイルも出す。nvim-tree と VS Code のエクスプローラーで見えていたため
    show_hidden = true,
  },
  keymaps = {
    -- oil の既定の Ctrl+h（上下に分割して開く）と Ctrl+l（読み直す）は外す。Ctrl+h/j/k/l のウィンドウ移動が oil の中だけ効かなくなるため
    ["<C-h>"] = false,
    ["<C-l>"] = false,
  },
})
