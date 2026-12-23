-- 窗口分割与焦点自动调整
return {
  {
    "nvim-zh/colorful-winsep.nvim",
    event = { "WinLeave" },
    opts = {
      indicator_for_2wins = {
        -- 默认的弯箭头笔画不在字符格中心，和分隔线对不齐；
        -- 统一改用居中的粗体直箭头
        symbols = {
          -- 分隔线在左（活动窗口在右），箭头向右
          start_left = "󰜴",
          end_left = "󰜴",
          -- 分隔线在右（活动窗口在左），箭头向左
          start_right = "󰜱",
          end_right = "󰜱",
          -- 分隔线在下（活动窗口在上），箭头向上
          start_down = "󰜷",
          end_down = "󰜷",
          -- 分隔线在上（活动窗口在下），箭头向下
          start_up = "󰜮",
          end_up = "󰜮",
        },
      },
    },
  },
  -- {
  --   "nvim-focus/focus.nvim",
  --   event = "VeryLazy",
  --   version = "*",
  --   config = function()
  --     local ignore_filetypes = {
  --       "snacks_picker_list", "snacks_terminal",
  --       "Outline", "AvanteSelectedFiles", "AvanteInput", "Avante",
  --       "dapui_console", "dapui_watches", "dapui_stacks", "dapui_breakpoints", "dapui_scopes",
  --       "OverseerList", "DiffviewFiles", "qf",
  --       "atone", "sidekick_terminal","leetcode.nvim","dbui"
  --     }
  --     vim.api.nvim_create_autocmd("FileType", {
  --       group = augroup,
  --       callback = function(_)
  --         if vim.tbl_contains(ignore_filetypes, vim.bo.filetype) then
  --           vim.b.focus_disable = true
  --         else
  --           vim.b.focus_disable = false
  --         end
  --       end,
  --       desc = "Disable focus autoresize for FileType",
  --     })
  --     require("focus").setup({
  --       enable = true,
  --       commands = true,
  --       autoresize = {
  --         enable = true,
  --         width = 0,
  --         height = 0,
  --         minwidth = 0,
  --         minheight = 0,
  --         height_quickfix = 10,
  --       },
  --       split = {
  --         bufnew = false,
  --         tmux = false,
  --       },
  --       ui = {
  --         number = false,
  --         relativenumber = false,
  --         hybridnumber = false,
  --         absolutenumber_unfocussed = false,
  --         cursorline = false,
  --         cursorcolumn = false,
  --         colorcolumn = { enable = false, list = "+1" },
  --         signcolumn = false,
  --         winhighlight = false,
  --       },
  --     })
  --   end,
  -- },
}
