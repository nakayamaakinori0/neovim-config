local function augroup(name)
  return vim.api.nvim_create_augroup("user_" .. name, { clear = true })
end

-- Check if we need to reload the file when it changed
vim.api.nvim_create_autocmd({ "FocusGained", "TermClose", "TermLeave" }, {
  group = augroup("checktime"),
  command = "checktime",
})

-- 開いたまま何もしていなくても、外（AI や git）で変わったファイルを 1 秒おきに読み直す（spec 0010）
-- 上の autocmd だけにはしない。herdr の別の pane で AI が書き換えても nvim にフォーカスの知らせが届かず、読み直されないため
-- ファイルごとの監視（vim.uv の fs_event）にはしない。開いたバッファごとに監視を張って外す処理が要るわりに、1 秒おきの確認で足りるため
vim.uv.new_timer():start(
  1000,
  1000,
  vim.schedule_wrap(function()
    -- コマンドラインを打っている間は確かめない。コマンドラインウィンドウ（q:）の中では checktime がエラーになるため
    if vim.fn.mode() ~= "c" and vim.fn.getcmdwintype() == "" then
      vim.cmd("silent! checktime")
    end
  end)
)

-- Highlight on yank
vim.api.nvim_create_autocmd("TextYankPost", {
  group = augroup("highlight_yank"),
  callback = function()
    vim.hl.on_yank()
  end,
})

-- Resize splits if window got resized
vim.api.nvim_create_autocmd({ "VimResized" }, {
  group = augroup("resize_splits"),
  callback = function()
    local current_tab = vim.fn.tabpagenr()
    vim.cmd("tabdo wincmd =")
    vim.cmd("tabnext " .. current_tab)
  end,
})

-- Go to last loc when opening a buffer
vim.api.nvim_create_autocmd("BufReadPost", {
  group = augroup("last_loc"),
  callback = function(event)
    local exclude = { "gitcommit" }
    local buf = event.buf
    if vim.tbl_contains(exclude, vim.bo[buf].filetype) or vim.b[buf].last_loc then
      return
    end
    vim.b[buf].last_loc = true
    local mark = vim.api.nvim_buf_get_mark(buf, '"')
    local lcount = vim.api.nvim_buf_line_count(buf)
    if mark[1] > 0 and mark[1] <= lcount then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- Close some filetypes with <q>
vim.api.nvim_create_autocmd("FileType", {
  group = augroup("close_with_q"),
  pattern = { "help", "man", "qf", "query", "checkhealth" },
  callback = function(event)
    vim.bo[event.buf].buflisted = false
    vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = event.buf, silent = true })
  end,
})

-- Auto create dir when saving a file, in case some intermediate directory does not exist
vim.api.nvim_create_autocmd({ "BufWritePre" }, {
  group = augroup("auto_create_dir"),
  callback = function(event)
    if event.match:match("^%w%w+://") then
      return
    end
    local file = vim.uv.fs_realpath(event.match) or event.match
    vim.fn.mkdir(vim.fn.fnamemodify(file, ":p:h"), "p")
  end,
})

-- BigFile optimization (disable features for large files)
vim.api.nvim_create_autocmd({ "BufReadPre" }, {
  group = augroup("bigfile"),
  callback = function(ev)
    local ok, stats = pcall(vim.uv.fs_stat, vim.api.nvim_buf_get_name(ev.buf))
    if ok and stats and stats.size > 1024 * 1024 then -- 1MB
      vim.b[ev.buf].bigfile = true
      vim.opt_local.syntax = ""
      vim.opt_local.foldmethod = "manual"
      vim.opt_local.undolevels = -1
      vim.opt_local.undoreload = 0
      vim.opt_local.list = false
    end
  end,
})

-- fugitive の一覧（:G）の高さを 10 行に固定する。そのままだと画面の半分を取り、読んでいるファイルが狭くなるため
-- fugitive には高さを決める設定がないので、一覧が開いたときの User FugitiveIndex で詰める
-- :Git!（プレビューウィンドウで開き、previewheight に従う）は使わない。:G と打って開いたときに効かないため
-- <leader>g のキーの中でも詰めない。同じく :G と打って開いたときに効かないため
-- 詰めるのはウィンドウごとに 1 回だけ。一覧は s でステージするたびに読み直され、そのたびに詰めると手で広げた高さが戻るため
vim.api.nvim_create_autocmd("User", {
  pattern = "FugitiveIndex",
  callback = function()
    if vim.w.fugitive_status_resized then
      return
    end
    vim.w.fugitive_status_resized = true
    vim.cmd.resize(10)
    -- ほかのウィンドウを開け閉めしても 10 行のままにする（Ctrl+w + などで手で変えることはできる）
    vim.wo.winfixheight = true
  end,
})
