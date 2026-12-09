-- ファイルツリー（spec 0013）。左に幅 30 で開く。アイコンは nvim-web-devicons が出す（setup は nvim-tree が呼ぶ）
require("nvim-tree").setup({
  -- ディレクトリのバッファをツリーに置き換える機能は切る。nvim . で始めたときの開き方は、下の VimEnter で決めるため
  hijack_directories = {
    enable = false,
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

-- nvim . のようにディレクトリを渡して起動したら、左にツリー、右に空のウィンドウで開く
-- hijack_directories には任せない。ツリーが唯一のウィンドウになり、fugitive の一覧（:G）やそこから開くファイルが、ツリーの下に縦に積まれてしまうため
vim.api.nvim_create_autocmd("VimEnter", {
  callback = function(data)
    if vim.fn.isdirectory(data.file) ~= 1 then
      return
    end
    -- ディレクトリのバッファを空のバッファに替えてから消す。先に消すと、唯一のウィンドウが閉じて nvim が終わるため
    vim.cmd.enew()
    vim.cmd.bwipeout(data.buf)
    require("nvim-tree.api").tree.open({ path = data.file })
  end,
})
