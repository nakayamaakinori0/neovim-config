-- 範囲全体の差分を、ファイルツリーを見ながら読む（spec 0020）
local actions = require("diffview.actions")

require("diffview").setup({
  use_icons = false,
  -- ふだんの <leader>e（oil の開閉）と同じ指で、左のファイル一覧を開閉する
  keymaps = {
    view = { { "n", "<leader>e", actions.toggle_files, { desc = "ファイル一覧の開閉" } } },
    file_panel = { { "n", "<leader>e", actions.toggle_files, { desc = "ファイル一覧の開閉" } } },
  },
})
