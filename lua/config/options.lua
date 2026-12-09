-- General
vim.g.mapleader = " "
vim.g.maplocalleader = ","

-- Clipboard
vim.opt.clipboard:append("unnamed") -- ヤンクした内容をシステムクリップボードにコピー

-- Basic editing
vim.opt.autowrite = true
vim.opt.confirm = true
vim.opt.cursorline = true
vim.opt.expandtab = true
vim.opt.fillchars = {
  diff = "╱",
  eob = " ",
}
vim.opt.formatoptions = "jcroqlnt"
vim.opt.ignorecase = true
vim.opt.laststatus = 3
vim.opt.list = true
vim.opt.mouse = "a"
vim.opt.number = true
vim.opt.pumblend = 10
vim.opt.pumheight = 10
vim.opt.scrolloff = 4
vim.opt.shiftround = true
vim.opt.shiftwidth = 2
vim.opt.shortmess:append({ W = true, I = true, c = true, C = true })
vim.opt.sidescrolloff = 8
vim.opt.signcolumn = "yes"
vim.opt.smartcase = true
vim.opt.smartindent = true
vim.opt.splitbelow = true
vim.opt.splitkeep = "screen"
vim.opt.splitright = true
vim.opt.tabstop = 2
vim.opt.termguicolors = true
vim.opt.timeoutlen = 300
vim.opt.undofile = true
vim.opt.undolevels = 10000
vim.opt.updatetime = 200
vim.opt.virtualedit = "block"
vim.opt.wildmode = "longest:full,full"
-- 左右の diff（git difftool -d）で、行の中の変わった文字だけ光らせる。既定だと行全体が光るだけで、どこが変わったか探しにくい
-- linematch は、変更前後の行の対応を揃える。既定だとずれた行同士が並んで読みにくい
-- linematch を入れると、3 方向の diff の d2o / d3o で衝突の印が残る。衝突は印を手で直すので、読みやすさを優先した
vim.opt.diffopt = { "internal", "filler", "closeoff", "algorithm:histogram", "linematch:60", "inline:char" }
vim.opt.completeopt = { "menuone", "noselect", "popup", "fuzzy" }
vim.opt.winminwidth = 5
vim.opt.linebreak = true -- 単語の途中で折り返さない（見やすくなる）
vim.opt.writebackup = false

-- ファイラーは nvim-tree に任せるので、本体の netrw は読み込ませない（spec 0013）
-- 両方が生きていると、nvim . のようにディレクトリを開いたとき、どちらが開くかが読み込みの順で変わるため
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

-- Fix markdown indentation settings
vim.g.markdown_recommended_style = 0
