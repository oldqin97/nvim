local api = vim.api

-- 进入 buffer 时，禁止注释自动插入续行
api.nvim_create_autocmd("BufEnter", {
  pattern = "*",
  callback = function()
    vim.opt.formatoptions = vim.opt.formatoptions - "o"
  end,
})

-- 根据模式切换光标颜色：普通模式为橙色，可视模式为白色
local function set_cursor_color(mode)
  if mode == "n" then
    api.nvim_set_hl(0, "Cursor", { fg = "#282828", bg = "#fe8019" })
  elseif mode == "v" or mode == "V" or mode == "\22" then
    api.nvim_set_hl(0, "Cursor", { fg = "#282828", bg = "#ebdbb2" })
  end
end

api.nvim_create_autocmd("ModeChanged", {
  callback = function()
    set_cursor_color(vim.fn.mode())
  end,
})

-- 过滤 LSP 诊断：忽略落在 Git 冲突标记上的报错
-- LSP 会把 <<<<<<< / ||||||| / ======= / >>>>>>> 当作非法语法报错，
-- 在标记行上产生红色错误诊断；这里在 publishDiagnostics 阶段把它们过滤掉，
-- 文件其他位置的诊断不受影响。
local publish_diagnostics = vim.lsp.handlers["textDocument/publishDiagnostics"]
vim.lsp.handlers["textDocument/publishDiagnostics"] = function(err, result, ctx, config)
  if not err and result and type(result.diagnostics) == "table" then
    local bufnr = vim.uri_to_bufnr(result.uri)
    if api.nvim_buf_is_loaded(bufnr) then
      local lines = api.nvim_buf_get_lines(bufnr, 0, -1, false)
      local marker_lines = {}
      for i, text in ipairs(lines) do
        if text:match("^%s*([<=>|])%1%1%1%1%1%1") then
          marker_lines[i - 1] = true
        end
      end
      if next(marker_lines) then
        result.diagnostics = vim.tbl_filter(function(d)
          for lnum = d.range.start.line, d.range["end"].line do
            if marker_lines[lnum] then
              return false
            end
          end
          return true
        end, result.diagnostics)
      end
    end
  end
  return publish_diagnostics(err, result, ctx, config)
end

-- 诊断信息行高亮：在包含诊断信息的行上添加背景高亮
local ns_id = api.nvim_create_namespace("diagnostic_line_highlight")

local function update_diagnostic_line_highlights(bufnr)
  api.nvim_buf_clear_namespace(bufnr, ns_id, 0, -1)

  local diagnostics = vim.diagnostic.get(bufnr)
  local seen_lines = {}
  for _, diagnostic in ipairs(diagnostics) do
    local lnum = diagnostic.lnum
    local severity = diagnostic.severity

    if not seen_lines[lnum] then
      seen_lines[lnum] = true

      -- 根据诊断严重程度选择不同的高亮组
      local hl_group = ({
        [vim.diagnostic.severity.ERROR] = "DiagnosticLineError",
        -- [vim.diagnostic.severity.WARN] = "DiagnosticLineWarn",
        -- [vim.diagnostic.severity.INFO] = "DiagnosticLineInfo",
        -- [vim.diagnostic.severity.HINT] = "DiagnosticLineHint",
      })[severity or vim.diagnostic.severity.ERROR]

      if hl_group then
        local lines = api.nvim_buf_get_lines(bufnr, lnum, lnum + 1, false)
        local line_text = lines[1]
        if not line_text then
          return
        end

        local end_col = #(line_text:match("^(.-)%s*$") or "")

        api.nvim_buf_set_extmark(bufnr, ns_id, lnum, 0, {
          end_col = end_col,
          hl_group = hl_group,
        })
      end
    end
  end
end

-- 诊断变更时刷新行高亮（插入模式下跳过）
api.nvim_create_autocmd("DiagnosticChanged", {
  callback = function(args)
    if vim.api.nvim_get_mode().mode:sub(1, 1) == "i" then
      return
    end
    local bufnr = args.buf
    if api.nvim_buf_is_valid(bufnr) then
      update_diagnostic_line_highlights(bufnr)
    end
  end,
})

-- 离开插入模式时，自动关闭 snacks 输入窗口，并刷新诊断行高亮
api.nvim_create_autocmd("InsertLeave", {
  pattern = "*",
  callback = function()
    if vim.bo.filetype == "snacks_input" then
      api.nvim_win_close(0, true)
    end
    -- 退出插入模式后刷新诊断行高亮（插入模式期间诊断被缓存，不显示）
    local bufnr = api.nvim_get_current_buf()
    if api.nvim_buf_is_valid(bufnr) then
      update_diagnostic_line_highlights(bufnr)
    end
  end,
})

-- 文件类型检测：env/zsh 文件识别为 sh，微信小程序文件类型映射
vim.filetype.add({
  pattern = {
    [".env.*"] = "sh",
    [".env"] = "sh",
    ["%.zsh.*"] = "sh",
    ["%.org"] = "org",
  },
  filename = {
    [".zshrc"] = "sh",
    [".zprofile"] = "sh",
    [".zshenv"] = "sh",
    [".zlogin"] = "sh",
    [".zlogout"] = "sh",
  },
  extension = {
    wxml = "html",
    wxss = "css",
    zsh = "sh",
  },
})

-- 覆盖 LazyVim 的 wrap_spell autocmd：禁止在所有文件类型中启用内置拼写检查
vim.api.nvim_create_autocmd("FileType", {
  pattern = "*",
  callback = function()
    vim.opt_local.spell = false
  end,
})

-- Markdown 和 kulala_ui 文件关闭自动换行，其他文件开启 wrap
vim.api.nvim_create_autocmd("BufEnter", {
  pattern = "*",
  callback = function()
    if vim.bo.filetype == "markdown" or vim.bo.filetype == "kulala_ui" then
      vim.wo.wrap = false
    else
      vim.wo.wrap = true
    end
  end,
})
