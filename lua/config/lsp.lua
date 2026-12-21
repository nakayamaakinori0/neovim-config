-- LSP サーバーは brew で入れる。サーバーごとの既定値（cmd / filetypes / root_markers）は nvim-lspconfig の lsp/*.lua を使う

vim.diagnostic.config({
  underline = true,
  update_in_insert = false,
  virtual_text = { spacing = 4, source = "if_many", prefix = "●" },
  severity_sort = true,
})

-- TypeScript は .ts も .vue も ts_ls が扱い、プロジェクトの node_modules の typescript で型チェックする
-- brew の TypeScript 7（tsc --lsp）を使わないのは、7.0 に .vue 用プラグインを読む仕組みがないため（7.1 で移行を検討）
-- @vue/typescript-plugin は vue_ls と同じバージョンでないと動かないので、brew の vue-language-server 同梱のものを使う
local vue_plugin =
  "/opt/homebrew/opt/vue-language-server/libexec/lib/node_modules/@vue/language-server/node_modules/@vue/typescript-plugin"

vim.lsp.config("ts_ls", {
  init_options = {
    plugins = {
      { name = "@vue/typescript-plugin", location = vue_plugin, languages = { "vue" } },
    },
  },
  filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact", "vue" },
})

vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      workspace = { checkThirdParty = false },
      completion = { callSnippet = "Replace" },
    },
  },
})

-- 既定の recommended は型スタブ由来の「種類が不明」を大量に出す。CI の mypy strict とずれるので pyright 相当に落とす
vim.lsp.config("basedpyright", {
  settings = {
    basedpyright = {
      analysis = { typeCheckingMode = "standard" },
    },
  },
})

-- Python は basedpyright（ホバー・定義・参照・名前の変更）と ruff（書き方の指摘）の 2 つを使う（spec 0011）
-- mypy は入れない。まとめて型チェックを走らせる道具で、LSP を持たないため（ターミナルで uv run mypy を打つ）
-- PHP は brew で入る phpantom_lsp を使う（intelephense と phpactor は brew に無い。spec 0022）
vim.lsp.enable({ "ts_ls", "vue_ls", "eslint", "lua_ls", "basedpyright", "ruff", "phpantom_lsp" })

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("lsp_attach", { clear = true }),
  callback = function(event)
    local client = assert(vim.lsp.get_client_by_id(event.data.client_id))
    -- 補完は本体機能。入力中に自動で候補を出し、<C-y> で確定する
    if client:supports_method("textDocument/completion") then
      vim.lsp.completion.enable(true, client.id, event.buf, { autotrigger = true })
    end

    if client:supports_method("textDocument/documentHighlight") then
      vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
        buffer = event.buf,
        callback = vim.lsp.buf.document_highlight,
      })
      vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
        buffer = event.buf,
        callback = vim.lsp.buf.clear_references,
      })
    end
  end,
})
