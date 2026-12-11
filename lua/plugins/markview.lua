-- Neovim の中で Markdown を整形して表示する（spec 0019）。既定は切っておき、,mv でバッファごとに切り替える
require("markview").setup({
  preview = {
    -- 書いている最中は生の記号を見たいので、開いただけでは整形しない
    enable = false,
  },
})
