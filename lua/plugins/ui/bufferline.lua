-- Buffer 标签栏：显示和管理打开的 buffer
-- 只覆盖外观相关的 options，其余行为（Snacks 关闭 buffer、LSP 诊断、offsets、
-- 文件类型图标、会话恢复等）沿用 LazyVim 的默认配置
return {
  {
    "akinsho/bufferline.nvim",
    event = "VeryLazy",
    keys = {
      { "<leader>bp", false },
      { "<leader>bP", false },
      { "<leader>br", false },
      { "<leader>bl", false },
      { "<S-h>", false },
      { "<S-l>", false },
      { "[b", "<cmd>BufferLineMovePrev<cr>", desc = "Move buffer prev" },
      { "]b", "<cmd>BufferLineMoveNext<cr>", desc = "Move buffer next" },
      { "<leader>bo", "<Cmd>BufferLineCloseOthers<CR>", desc = "Delete other buffers" },
      { "<A-9>", "<cmd>BufferLineCyclePrev<cr>", desc = "Prev buffer" },
      { "<A-0>", "<cmd>BufferLineCycleNext<cr>", desc = "Next buffer" },
    },
    opts = function(_, opts)
      -- 配色统一取自 gruvbox 调色板，避免硬编码色值
      local p = require("gruvbox").palette
      local bg = p.dark3 -- gruvbox bg3，与 Visual 选中底色一致

      -- 选中态高亮必须有相同的 bg，否则诊断标记出现时
      -- 文件名/计数会切到无背景的 error_selected 等分组，标签背景被切成两段
      local function selected(fg)
        return { fg = fg, bg = bg, bold = true, italic = false }
      end

      opts.highlights = vim.tbl_deep_extend("force", opts.highlights or {}, {
        buffer_selected = selected(p.light1),
        numbers_selected = { fg = p.bright_orange, bg = bg },
        duplicate_selected = { fg = p.bright_aqua, bg = bg, italic = false },
        close_button_selected = { fg = p.bright_red, bg = bg },
        modified_selected = { fg = p.bright_yellow, bg = bg },

        -- 诊断：文件名继承 *_selected，诊断计数使用 *_diagnostic_selected
        error_selected = selected(p.bright_red),
        warning_selected = selected(p.bright_yellow),
        info_selected = selected(p.bright_blue),
        hint_selected = selected(p.bright_aqua),
        diagnostic_selected = selected(p.light2),
        error_diagnostic_selected = selected(p.bright_red),
        warning_diagnostic_selected = selected(p.bright_yellow),
        info_diagnostic_selected = selected(p.bright_blue),
        hint_diagnostic_selected = selected(p.bright_aqua),

        -- 预留：切换分隔符/指示器/Pick 样式时背景也保持一致
        separator_selected = { bg = bg },
        indicator_selected = { bg = bg },
        pick_selected = selected(p.bright_red),
      })

      opts.options = vim.tbl_deep_extend("force", opts.options or {}, {
        sort_by = "insert_after_current",
        always_show_bufferline = true,
        separator_style = { "", "" },
        indicator = { style = "none" },
        show_close_icon = false,
        modified_icon = "",
        buffer_close_icon = "󰅙",
        max_name_length = 25,
        tab_size = 10,
        left_trunc_marker = " ",
        right_trunc_marker = " ",
        numbers = function(o)
          return string.format(" %s.", o.ordinal)
        end,
      })
      return opts
    end,
  },
}
