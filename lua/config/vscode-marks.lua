-- nvim のマークを VS Code のガターに描き、一覧から選んで飛べるようにする
-- vscode-neovim は nvim の signcolumn / extmarks を VS Code 側に描画しないため、vscode.eval から VS Code の API を直接叩いて自前で描く
-- 使うのは VS Code の API なので、このファイルは VS Code の中（config/vscode.lua 経由）でだけ読む
--
-- 打つのは A-Z のグローバルマークだけにする。a-z はバッファ局所でファイルを跨げず、どの文字を使ったかも覚えていられないため
-- 文字は <leader>m が空いている順に自動で割り振るので、利用者は文字を選ばない。手で選びたいときは m / dm に素の nvim の動きを残してある

local M = {}

local LETTERS = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
local COLOR = "#e0af68"

-- ガターアイコンは画像の URI しか受け付けないので、文字を描いた SVG を data URI にして渡す
-- decorationType は文字ごとに globalThis にためる。毎回作ると前の decoration が消えないまま溜まるため
local JS_RENDER = [[
const store = (globalThis.__nvimMarkDecorations ||= new Map());
const editor = vscode.window.activeTextEditor;
if (!editor) return;
const marks = Array.isArray(args.marks) ? args.marks : [];
const used = new Set(marks.map((m) => m.letter));
for (const [letter, deco] of store) {
  if (!used.has(letter)) editor.setDecorations(deco, []);
}
for (const m of marks) {
  let deco = store.get(m.letter);
  if (!deco) {
    const svg =
      `<svg xmlns="http://www.w3.org/2000/svg" width="16" height="16">` +
      `<text x="2" y="12" fill="${args.color}" font-family="monospace" font-size="13" font-weight="bold">${m.letter}</text>` +
      `</svg>`;
    deco = vscode.window.createTextEditorDecorationType({
      gutterIconPath: vscode.Uri.parse("data:image/svg+xml;base64," + Buffer.from(svg).toString("base64")),
      gutterIconSize: "contain",
      overviewRulerColor: args.color,
      overviewRulerLane: vscode.OverviewRulerLane.Left,
    });
    store.set(m.letter, deco);
  }
  editor.setDecorations(deco, [new vscode.Range(m.line, 0, m.line, 0)]);
}
]]

local JS_PICK = [[
const items = (Array.isArray(args.items) ? args.items : []).map((i) => ({
  label: i.label,
  description: i.description,
  detail: i.detail,
  letter: i.letter,
}));
if (items.length === 0) {
  vscode.window.showInformationMessage("No marks");
  return null;
}
const picked = await vscode.window.showQuickPick(items, {
  placeHolder: "Marks",
  matchOnDescription: true,
  matchOnDetail: true,
});
return picked ? picked.letter : null;
]]

local function vscode_api()
  local ok, api = pcall(require, "vscode")
  return ok and api or nil
end

-- グローバルマーク A-Z を { letter, file, line } の配列で返す
local function global_marks()
  local marks = {}
  for _, m in ipairs(vim.fn.getmarklist()) do
    local letter = m.mark:sub(2, 2)
    if letter:match("^%u$") then
      table.insert(marks, {
        letter = letter,
        file = vim.fn.fnamemodify(m.file, ":p"),
        line = m.pos[2],
      })
    end
  end
  table.sort(marks, function(a, b)
    return a.letter < b.letter
  end)
  return marks
end

local function line_text(file, line)
  local bufnr = vim.fn.bufnr(file)
  if bufnr ~= -1 and vim.api.nvim_buf_is_loaded(bufnr) then
    local lines = vim.fn.getbufline(bufnr, line)
    if lines[1] then
      return vim.trim(lines[1])
    end
  end
  local ok, lines = pcall(vim.fn.readfile, file, "", line)
  if ok and lines[line] then
    return vim.trim(lines[line])
  end
  return ""
end

function M.refresh()
  local api = vscode_api()
  if not api then
    return
  end
  local file = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(0), ":p")
  local marks = {}
  -- バッファ局所の a-z も、手で打った分は描く
  for i = 1, 26 do
    local letter = ("abcdefghijklmnopqrstuvwxyz"):sub(i, i)
    local pos = vim.api.nvim_buf_get_mark(0, letter)
    -- 未設定のマークは行 0 が返る
    if pos[1] > 0 then
      table.insert(marks, { letter = letter, line = pos[1] - 1 })
    end
  end
  for _, m in ipairs(global_marks()) do
    if m.file == file then
      table.insert(marks, { letter = m.letter, line = m.line - 1 })
    end
  end
  api.eval_async(JS_RENDER, { args = { marks = marks, color = COLOR } })
end

-- 今の行のマークを消し、無ければ空いている文字で打つ
function M.toggle()
  local file = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(0), ":p")
  local line = vim.fn.line(".")
  local used = {}
  for _, m in ipairs(global_marks()) do
    if m.file == file and m.line == line then
      vim.cmd("delmarks " .. m.letter)
      M.refresh()
      return
    end
    used[m.letter] = true
  end
  for i = 1, #LETTERS do
    local letter = LETTERS:sub(i, i)
    if not used[letter] then
      vim.cmd("mark " .. letter)
      M.refresh()
      return
    end
  end
  vim.notify("No free mark letter (A-Z all used)", vim.log.levels.WARN)
end

function M.list()
  local api = vscode_api()
  if not api then
    return
  end
  local items = {}
  for _, m in ipairs(global_marks()) do
    table.insert(items, {
      letter = m.letter,
      label = m.letter .. "  " .. line_text(m.file, m.line),
      description = vim.fn.fnamemodify(m.file, ":~:.") .. ":" .. m.line,
      detail = nil,
    })
  end
  api.eval_async(JS_PICK, {
    args = { items = items },
    callback = function(err, letter)
      if err or not letter then
        return
      end
      vim.schedule(function()
        vim.cmd("normal! `" .. letter)
      end)
    end,
  })
end

function M.setup()
  vim.keymap.set("n", "<leader>m", M.toggle, { desc = "Toggle mark here" })
  vim.keymap.set("n", "<leader>M", M.list, { desc = "List marks" })

  -- m のあとの 1 文字を自分で受けて、マークを打ってから描き直す。マーク設定を知らせる autocmd が nvim に無いため
  vim.keymap.set("n", "m", function()
    local char = vim.fn.getcharstr()
    if not char:match("^%a$") then
      -- m' や mm など a-z A-Z 以外は nvim の既定の動きに戻す
      vim.api.nvim_feedkeys("m" .. char, "n", false)
      return
    end
    vim.cmd("normal! m" .. char)
    M.refresh()
  end, { desc = "Set mark" })

  -- dm のあとの 1 文字でマークを消す。:delmarks だと消したあとに描き直しが要るため
  -- dm は d の motion として成立しない組み合わせなので奪っても困らない（マークへの削除は d`a / d'a）
  vim.keymap.set("n", "dm", function()
    local char = vim.fn.getcharstr()
    if char == " " then
      vim.cmd("delmarks!")
      vim.cmd("delmarks A-Z")
    elseif char:match("^%a$") then
      vim.cmd("delmarks " .. char)
    else
      return
    end
    M.refresh()
  end, { desc = "Delete mark" })

  vim.api.nvim_create_autocmd({ "BufEnter", "TextChanged", "InsertLeave" }, {
    group = vim.api.nvim_create_augroup("user_vscode_marks", { clear = true }),
    callback = function()
      M.refresh()
    end,
  })

  vim.api.nvim_create_user_command("MarksRefresh", M.refresh, { desc = "Redraw mark gutter icons" })
end

return M
