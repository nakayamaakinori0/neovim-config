-- Markdown の mermaid ブロックを mmdc で PNG にし、画像で出す（spec 0027）
-- snacks はほかにも機能が多いが、image 以外は使わない

-- herdr は Ghostty 向けの Unicode placeholder を通さず、バッファの中に描けない。
-- WezTerm 扱いにすると placeholder を使わず、カーソル位置の float に描くので herdr でも出る
if vim.env.HERDR_ENV then
  vim.env.SNACKS_WEZTERM = "1"
end

require("snacks").setup({
  image = { enabled = true },
})
