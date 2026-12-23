-- キーマップはできるだけ標準に寄せる。標準にない独自のキーは jj と H / L と Ctrl+h/j/k/l だけ
-- jj は標準のキーを潰さない（挿入モードで j を 2 回続けて打つことはほぼない）
vim.keymap.set("i", "jj", "<Esc>")
-- H / L を残すのは、0 / $ が押しにくい割に、上書きされる標準の H / L（画面の上端 / 下端へ移動）は出番が少ないため
vim.keymap.set("n", "H", "0")
vim.keymap.set("n", "L", "$")
vim.keymap.set("v", "H", "0")
vim.keymap.set("v", "L", "$")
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

-- ファイラーは oil.nvim（spec 0017）。今のファイルのディレクトリを開き、カーソルをそのファイルの行に置く。oil の中で押すと元のバッファに戻る
vim.keymap.set("n", "<leader>e", function()
  if vim.bo.filetype == "oil" then
    require("oil").close()
  else
    require("oil").open()
  end
end, { desc = "Toggle file explorer (oil)" })

-- h / j / k / l でウィンドウの大きさを変え、H / J / K / L で隣と入れ替え続ける（spec 0012）。標準では Ctrl+w は直後の 1 キーにしか効かず、そのたびに押し直すため
-- which-key の Hydra モード（keys = "<c-w>", loop = true）にはしない。Ctrl+w の続きをそのまま流すだけで、h / j / k / l が移動になり、リサイズに付け替えられないため
-- <C-w>h などを付け替える形にもしない。標準の移動のキーを潰すことになるため

-- その向きの隣のウィンドウと、表示しているバッファを入れ替える。カーソルは動かしたバッファに付いていく
-- 標準の Ctrl+w H / J / K / L は使わない。隣と入れ替えるのではなく、ウィンドウを画面の端まで動かして全幅（全高）にするため
-- Ctrl+w x も使わない。同じ行（列）の次のウィンドウとしか入れ替えられず、向きを選べないため
local function swap_window(direction)
  local from = vim.api.nvim_get_current_win()
  local to = vim.fn.win_getid(vim.fn.winnr(direction))
  local from_buf, to_buf = vim.api.nvim_win_get_buf(from), vim.api.nvim_win_get_buf(to)
  -- ファイルツリーや quickfix とは入れ替えない。幅 30 のツリーの枠にファイルが入るなど、枠と中身が合わなくなるため
  if to == from or vim.bo[from_buf].buftype ~= "" or vim.bo[to_buf].buftype ~= "" then
    return
  end
  local from_view = vim.fn.winsaveview()
  local to_view = vim.api.nvim_win_call(to, vim.fn.winsaveview)
  vim.api.nvim_win_set_buf(from, to_buf)
  vim.api.nvim_win_set_buf(to, from_buf)
  vim.fn.winrestview(to_view)
  vim.api.nvim_set_current_win(to)
  vim.fn.winrestview(from_view)
end

local window_mode_actions = {
  h = "vertical resize -2",
  l = "vertical resize +2",
  k = "resize -1",
  j = "resize +1",
  ["="] = "wincmd =",
  H = function()
    swap_window("h")
  end,
  J = function()
    swap_window("j")
  end,
  K = function()
    swap_window("k")
  end,
  L = function()
    swap_window("l")
  end,
}
local window_mode_hint =
  "-- WINDOW --  h/l: 幅  j/k: 高さ  =: そろえる  H/J/K/L: 入れ替え  ほかのキー: 抜ける"
vim.keymap.set("n", "<localleader>wm", function()
  while true do
    vim.cmd.redraw()
    vim.api.nvim_echo({ { window_mode_hint, "ModeMsg" } }, false, {})
    -- pcall で囲む。Ctrl+c を押すと getcharstr がエラーを投げ、メッセージが残るため
    local ok, key = pcall(vim.fn.getcharstr)
    local action = ok and window_mode_actions[key]
    if not action then
      break
    end
    if type(action) == "function" then
      action()
    else
      vim.cmd(action)
    end
  end
  vim.api.nvim_echo({ { "" } }, false, {})
end, { desc = "Window mode (resize / swap)" })

-- 今いる行を quickfix の末尾に足す。処理順に場所を積んで ]q / [q で行き来するため（spec 0016）
-- 列は入れない。列のある項目は、一覧を並べ替えて :cgetbuffer で読み直すと場所が壊れるため
vim.keymap.set("n", "<leader>m", function()
  vim.fn.setqflist({
    {
      bufnr = vim.api.nvim_get_current_buf(),
      lnum = vim.fn.line("."),
      text = vim.trim(vim.api.nvim_get_current_line()),
    },
  }, "a")
  vim.notify("quickfix に足した（" .. #vim.fn.getqflist() .. " 件目）")
end, { desc = "Add line to quickfix" })

-- 今のバッファの Markdown の整形表示を切り替える（spec 0019）
-- :Markview Toggle（大文字）は整形しているすべてのバッファを切り替えるので、今のバッファだけの toggle を使う
vim.keymap.set("n", "<localleader>mv", "<cmd>Markview toggle<CR>", { desc = "Toggle Markdown view" })

-- 今の窓で leaf（ターミナルの Markdown ビューア）を開いて今のファイルを見る（spec 0021）。leaf の q で終わると戻る
-- :terminal のあとはノーマルモードなので、キーが leaf に届くように startinsert でターミナルモードに入る
-- パスはシェルに渡るので shellescape する。%:p のままだと [context] のような名前を zsh がグロブと見てしまう
-- 終わったあと任せにすると「[Process exited]」で止まり、次のキーでバッファごと窓が閉じるので、TermClose で元のバッファに戻す（spec 0024）
vim.keymap.set("n", "<localleader>mp", function()
  local src = vim.api.nvim_get_current_buf()
  vim.cmd.terminal("leaf --watch " .. vim.fn.shellescape(vim.fn.expand("%:p")))
  local term = vim.api.nvim_get_current_buf()
  vim.api.nvim_create_autocmd("TermClose", {
    buffer = term,
    once = true,
    callback = function()
      vim.schedule(function()
        for _, win in ipairs(vim.fn.win_findbuf(term)) do
          if vim.api.nvim_buf_is_valid(src) then
            vim.api.nvim_win_set_buf(win, src)
          end
        end
        if vim.api.nvim_buf_is_valid(term) then
          vim.api.nvim_buf_delete(term, { force = true })
        end
      end)
    end,
  })
  vim.cmd.startinsert()
end, { desc = "Open leaf preview" })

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
vim.keymap.set("n", "<localleader>f<space>", function()
  require("telescope.builtin").find_files({ hidden = true, file_ignore_patterns = { "^.git/" } })
end, { desc = "Find Files (hidden)" })
vim.keymap.set("n", "<localleader>f/", function()
  require("telescope.builtin").live_grep({ additional_args = { "--hidden", "--glob", "!.git" } })
end, { desc = "Grep (hidden)" })
vim.keymap.set("n", "<localleader>bt", function()
  require("telescope.builtin").buffers()
end, { desc = "Buffers" })

-- fugitive の一覧（git status に当たる画面）を開く。ここから dv で左右の diff、s でステージ
-- :Gvdiffsplit などのほかのコマンドにはキーを張らない。一覧の中のキー（dv）から開けるため
-- 一覧の高さは autocmds.lua で詰めている（:G と打って開いたときにも効かせるため）
vim.keymap.set("n", "<leader>g", "<cmd>Git<CR>", { desc = "Git status (fugitive)" })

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
