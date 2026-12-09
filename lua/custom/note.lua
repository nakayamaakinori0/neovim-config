-- テンプレートを選んでノートを作る（spec 0014）。VS Code の VSNotes 拡張の「New Note」の代わり
local M = {}

local notes_dir = vim.fs.normalize("~/dev/VSNotes")
-- テンプレートはこのリポジトリに置かない。中身に仕事の URL などが入るため（このリポジトリは公開している）
local templates_dir = notes_dir .. "/.templates"

function M.new()
  local templates = vim.fn.globpath(templates_dir, "*.md", false, true)
  if #templates == 0 then
    vim.notify("テンプレートがありません: " .. templates_dir, vim.log.levels.WARN)
    return
  end

  local select_opts = {
    prompt = "テンプレート",
    format_item = function(path)
      return vim.fn.fnamemodify(path, ":t:r")
    end,
  }
  vim.ui.select(templates, select_opts, function(template)
    if not template then
      return
    end
    vim.ui.input({ prompt = "タイトル: " }, function(title)
      title = vim.trim(title or "")
      if title == "" then
        return
      end
      if title:find("/") then
        vim.notify("タイトルに / は使えません", vim.log.levels.WARN)
        return
      end

      local filename = os.date("%Y-%m-%d") .. " " .. title
      local path = notes_dir .. "/" .. filename .. ".md"
      local exists = vim.uv.fs_stat(path) ~= nil
      vim.cmd.edit(vim.fn.fnameescape(path))
      -- すでにあるノートには何も書き込まない。同じ日に同じタイトルで呼んだとき、書いた中身を消さないため
      if exists then
        return
      end

      local lines = vim.tbl_map(function(line)
        -- 置き換える側は関数で渡す。文字列で渡すと、タイトルの中の % が特別な意味を持つため
        return (line:gsub("{filename}", function()
          return filename
        end))
      end, vim.fn.readfile(template))
      vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
      vim.cmd("normal! G")
      -- 保存はしない。作るのをやめたいときに、ファイルを消す手間を残さないため（:w で初めてファイルができる）
    end)
  end)
end

return M
