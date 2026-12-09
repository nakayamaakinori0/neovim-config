-- ファイルツリー（spec 0013）。左に幅 30 で開く。アイコンは nvim-web-devicons が出す（setup は nvim-tree が呼ぶ）
require("nvim-tree").setup({
  -- nvim . のようにディレクトリを開いたら、ツリーを開く
  hijack_directories = {
    enable = true,
    auto_open = true,
  },
  view = {
    width = 30,
  },
  -- 並び順は書かない。既定（フォルダが先、名前の昇順、大文字と小文字は区別しない）が VS Code のエクスプローラーと同じため
  on_attach = function(bufnr)
    local api = require("nvim-tree.api")
    api.map.on_attach.default(bufnr)
    -- ツリーの中の Ctrl+k（ファイルの情報を出す）は外す。Ctrl+h/j/k/l のウィンドウ移動がツリーの中だけ効かなくなるため
    vim.keymap.del("n", "<C-k>", { buffer = bufnr })
  end,
})
