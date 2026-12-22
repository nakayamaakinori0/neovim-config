vim.o.background = "light"
require("solarized").setup({})
vim.cmd.colorscheme("solarized")

-- solarized は差分を文字色と反転で出すので、構文の色が消える。背景色だけにして構文の色を残す
local function diff_bg()
  vim.api.nvim_set_hl(0, "DiffAdd", { bg = "#e3ecc4" })
  vim.api.nvim_set_hl(0, "DiffChange", { bg = "#f3ead0" })
  vim.api.nvim_set_hl(0, "DiffText", { bg = "#e8d48f" })
  vim.api.nvim_set_hl(0, "DiffDelete", { bg = "#f5d9d5", fg = "#c9b9a9" })
end
vim.api.nvim_create_autocmd("ColorScheme", { callback = diff_bg })
diff_bg()
