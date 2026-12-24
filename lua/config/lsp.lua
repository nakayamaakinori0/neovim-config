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

-- プロジェクトの TS が 5 未満のときだけ ~/.local/share/nvim/tsserver5 の TS 5 に差し替える
-- 全部差し替えないのは、ふだんは CI と同じバージョンで型チェックしたいため
-- @vue/typescript-plugin（Volar 3）は TS 4 の tsserver で getDocumentHighlights などが落ちる
local tsserver5 = vim.fn.expand("~/.local/share/nvim/tsserver5/node_modules/typescript/lib")

local function project_ts_major(root_dir)
  local ok, lines = pcall(vim.fn.readfile, root_dir .. "/node_modules/typescript/package.json")
  if not ok then
    return nil
  end
  local version = table.concat(lines, "\n"):match('"version"%s*:%s*"(%d+)%.')
  return tonumber(version)
end

vim.lsp.config("ts_ls", {
  init_options = {
    plugins = {
      { name = "@vue/typescript-plugin", location = vue_plugin, languages = { "vue" } },
    },
  },
  filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact", "vue" },
  before_init = function(params, config)
    local major = config.root_dir and project_ts_major(config.root_dir)
    if major and major < 5 then
      params.initializationOptions.tsserver = { path = tsserver5 }
    end
  end,
})

vim.lsp.config("eslint", {
  settings = {
    options = {
      overrideConfig = {
        rules = {
          ["max-len"] = { "warn", { code = 80, ignoreComments = true, ignoreUrls = true } },
        },
      },
    },
  },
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
      -- autotrigger はサーバーの triggerCharacters（. や : など）でしか出ないので、名前の文字を足して 1 文字ごとに出す（spec 0029）
      local provider = client.server_capabilities.completionProvider
      provider.triggerCharacters = provider.triggerCharacters or {}
      -- LspAttach はバッファごとに走るので、足すのは 1 回だけにする
      if not vim.list_contains(provider.triggerCharacters, "a") then
        for c in ("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_"):gmatch(".") do
          table.insert(provider.triggerCharacters, c)
        end
      end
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
