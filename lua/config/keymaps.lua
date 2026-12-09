-- キーマップはできるだけ標準に寄せる。標準にない独自のキーは jj と H / L と Ctrl+h/j/k/l だけ
-- jj は標準のキーを潰さない（挿入モードで j を 2 回続けて打つことはほぼない）
vim.keymap.set("i", "jj", "<Esc>")
-- H / L を残すのは、0 / $ が押しにくい割に、上書きされる標準の H / L（画面の上端 / 下端へ移動）は出番が少ないため
vim.keymap.set("n", "H", "0")
vim.keymap.set("n", "L", "$")
vim.keymap.set("v", "H", "0")
vim.keymap.set("v", "L", "$")
vim.keymap.set("n", "<leader>o", "o<Esc>")
-- 保存と終了は 1 日に何度も打つので、:w<CR> / :q<CR> の 3 打を 2 打にする
vim.keymap.set("n", "<leader>w", ":w<cr>", { desc = "Save file" })
vim.keymap.set("n", "<leader>q", ":q<cr>", { desc = "Quit window" })
vim.keymap.set("n", "<leader>r", ":%s///gc<Left><Left><Left><Left>", { desc = "Replace in file" })

-- Ctrl+h/j/k/l でウィンドウ移動。ファイルツリー・エディタ・diff の間を頻繁に行き来するので、2 打の Ctrl+w h では遅い
-- 潰れる標準のキーは Ctrl+l（再描画。:redraw! で代用）だけで、Ctrl+h/j/k はノーマルモードでは h/j/Enter と同じ
vim.keymap.set("n", "<C-h>", "<C-w>h", { desc = "Go to left window" })
vim.keymap.set("n", "<C-j>", "<C-w>j", { desc = "Go to lower window" })
vim.keymap.set("n", "<C-k>", "<C-w>k", { desc = "Go to upper window" })
vim.keymap.set("n", "<C-l>", "<C-w>l", { desc = "Go to right window" })

-- ファイラーは nvim-tree（spec 0013）。左にツリーを開閉する
vim.keymap.set("n", "<leader>e", "<cmd>NvimTreeToggle<CR>", { desc = "Toggle file tree" })
-- ツリーを開き、今のファイルの行までたどってカーソルを置く
vim.keymap.set("n", "<localleader>fe", "<cmd>NvimTreeFindFile<CR>", { desc = "File tree (reveal current file)" })

-- h / j / k / l でウィンドウの大きさを変え続ける（spec 0012）。標準では Ctrl+w は直後の 1 キーにしか効かず、リサイズのたびに押し直すため
-- which-key の Hydra モード（keys = "<c-w>", loop = true）にはしない。Ctrl+w の続きをそのまま流すだけで、h / j / k / l が移動になり、リサイズに付け替えられないため
-- <C-w>h などを付け替える形にもしない。標準の移動のキーを潰すことになるため
local resize_commands = {
  h = "vertical resize -2",
  l = "vertical resize +2",
  k = "resize -1",
  j = "resize +1",
  ["="] = "wincmd =",
}
vim.keymap.set("n", "<localleader>wm", function()
  while true do
    vim.cmd.redraw()
    vim.api.nvim_echo(
      { { "-- RESIZE --  h/l: 幅  j/k: 高さ  =: そろえる  ほかのキー: 抜ける", "ModeMsg" } },
      false,
      {}
    )
    -- pcall で囲む。Ctrl+c を押すと getcharstr がエラーを投げ、メッセージが残るため
    local ok, key = pcall(vim.fn.getcharstr)
    local command = ok and resize_commands[key]
    if not command then
      break
    end
    vim.cmd(command)
  end
  vim.api.nvim_echo({ { "" } }, false, {})
end, { desc = "Resize mode (h/j/k/l)" })

-- テンプレートを選んでノートを作る（spec 0014）
vim.keymap.set("n", "<localleader>nn", function()
  require("custom.note").new()
end, { desc = "New note from template" })

-- Buffers
vim.keymap.set("n", "<localleader>bx", "<cmd>bdelete<CR>", { desc = "Close current buffer" })

vim.keymap.set("n", "<localleader>tt", ":term<CR>", { desc = "Open terminal" })

vim.keymap.set("n", "<localleader>fy", function()
  local path = vim.fn.expand("%:.")
  vim.fn.setreg("+", path)
  print("Copied to clipboard: " .. path)
end, { desc = "Copy relative file path" })

vim.keymap.set("n", "<localleader>fa", function()
  local path = vim.fn.expand("%:p")
  vim.fn.setreg("+", path)
  print("Copied to clipboard: " .. path)
end, { desc = "Copy absolute file path" })

-- 以下はプラグインのキーマップ。keymaps.lua はプラグインより先に読まれるので、押したときに require する

-- Telescope
vim.keymap.set("n", "<leader><space>", function()
  require("telescope.builtin").find_files()
end, { desc = "Find Files" })
vim.keymap.set("n", "<leader>/", function()
  require("telescope.builtin").live_grep()
end, { desc = "Grep" })
vim.keymap.set("n", "<leader>:", function()
  require("telescope.builtin").command_history()
end, { desc = "Command History" })
vim.keymap.set("n", "<localleader>bt", function()
  require("telescope.builtin").buffers()
end, { desc = "Buffers" })

-- fugitive の一覧（git status に当たる画面）を開く。ここから dv で左右の diff、s でステージ
-- :Gvdiffsplit などのほかのコマンドにはキーを張らない。一覧の中のキー（dv）から開けるため
-- 高さは中身の行数に合わせ、15 行で止める。そのままだと画面の半分を取り、読んでいるファイルが狭くなるため
-- winfixheight は付けない。= で差分を一覧の中に開いたとき、Ctrl+w _ などで広げられなくなるため
vim.keymap.set("n", "<leader>g", function()
  vim.cmd("Git")
  vim.cmd.resize(math.min(vim.fn.line("$"), 15))
end, { desc = "Git status (fugitive)" })

-- Gitsigns（今いるバッファのハンクに対して動く）
vim.keymap.set("n", "]h", function()
  require("gitsigns").nav_hunk("next")
end, { desc = "Next Hunk" })
vim.keymap.set("n", "[h", function()
  require("gitsigns").nav_hunk("prev")
end, { desc = "Prev Hunk" })
vim.keymap.set({ "n", "v" }, "<localleader>gs", ":Gitsigns stage_hunk<CR>", { desc = "Stage Hunk" })
vim.keymap.set({ "n", "v" }, "<localleader>gr", ":Gitsigns reset_hunk<CR>", { desc = "Reset Hunk" })
vim.keymap.set("n", "<localleader>gb", function()
  require("gitsigns").blame_line({ full = true })
end, { desc = "Blame Line" })

-- Conform
vim.keymap.set("n", "<localleader>cf", function()
  require("conform").format({ async = true })
end, { desc = "Format file" })

-- Codetour
vim.keymap.set("n", "<localleader>tn", "<cmd>TourNext<cr>", { desc = "Next tour step" })
vim.keymap.set("n", "<localleader>tp", "<cmd>TourPrev<cr>", { desc = "Previous tour step" })

-- LSP（LSP がつながったバッファだけ。全体に張ると LSP のないファイルで本体の gd などを潰すため）
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("lsp_keymaps", { clear = true }),
  callback = function(event)
    local map = function(keys, func, desc)
      vim.keymap.set("n", keys, func, { buffer = event.buf, desc = "LSP: " .. desc })
    end
    local telescope = function(name)
      return function()
        require("telescope.builtin")[name]()
      end
    end

    map("gd", telescope("lsp_definitions"), "Goto Definition")
    map("gr", telescope("lsp_references"), "Goto References")
    map("gI", telescope("lsp_implementations"), "Goto Implementation")
    map("gD", vim.lsp.buf.declaration, "Goto Declaration")
    map("<localleader>ds", telescope("lsp_document_symbols"), "Document Symbols")
    map("<localleader>ws", telescope("lsp_dynamic_workspace_symbols"), "Workspace Symbols")
    map("<localleader>rn", vim.lsp.buf.rename, "Rename")
    map("<localleader>ca", vim.lsp.buf.code_action, "Code Action")
    map("<localleader>cd", vim.diagnostic.open_float, "Show Diagnostics")
  end,
})
