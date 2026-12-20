-- Markdown 增强：列表符号自动补全 + 实时预览 + 所见即所得

-- 根据窗口宽度自动开关 render-markdown：窗口不够宽（内容需要横向滚动）时关闭渲染，够宽时开启
-- local render_md_timer = nil
-- vim.api.nvim_create_autocmd({ "WinResized", "VimResized", "BufWinEnter" }, {
--   callback = function()
--     if vim.bo.filetype ~= "markdown" then
--       return
--     end
--     if render_md_timer then
--       pcall(render_md_timer.close, render_md_timer)
--       render_md_timer = nil
--     end
--     render_md_timer = vim.defer_fn(function()
--       local ok, api = pcall(require, "render-markdown.api")
--       if not ok then
--         return
--       end
--       local buf = vim.api.nvim_get_current_buf()
--       local max_len = 0
--       local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
--       for _, line in ipairs(lines) do
--         local len = vim.fn.strdisplaywidth(line)
--         if len > max_len then
--           max_len = len
--         end
--       end
--       local win_width = vim.api.nvim_win_get_width(0)
--       if max_len > win_width then
--         api.buf_disable()
--       else
--         api.buf_enable()
--       end
--     end, 300)
--   end,
-- })

return {
  -- {
  --   "ice345/markdown-table-wrap.nvim",
  --   version = "^1", -- compatible stable releases
  --   ft = { "markdown", "quarto", "rmd", "rmarkdown", "kulala_ui" },
  --   opts = {
  --     extra_filetypes = { "kulala_ui" },
  --   },
  --   config = function(_, opts)
  --     local mtw = require("markdown-table-wrap")
  --     mtw.setup(opts)
  --
  --     -- 插件默认跳过浮动窗口的自动预览（避免抢占 LSP hover 等浮窗）。
  --     -- kulala 使用 float 模式时，在其只读 buffer 内用 inline 模式自动渲染表格：
  --     -- 不改动 buffer / 窗口，不破坏 kulala 自身的按键和窗口管理。
  --     local group = vim.api.nvim_create_augroup("KulalaMarkdownTableWrap", { clear = true })
  --     local pending = {}
  --     vim.api.nvim_create_autocmd({ "FileType", "BufWinEnter" }, {
  --       group = group,
  --       pattern = "*",
  --       callback = function(args)
  --         local buf = args.buf
  --         if not vim.api.nvim_buf_is_valid(buf) or vim.bo[buf].filetype ~= "kulala_ui" then
  --           return
  --         end
  --         if pending[buf] then
  --           return
  --         end
  --         pending[buf] = true
  --         vim.schedule(function()
  --           pending[buf] = nil
  --           if not vim.api.nvim_buf_is_valid(buf) or vim.bo[buf].filetype ~= "kulala_ui" then
  --             return
  --           end
  --           local win = vim.fn.win_findbuf(buf)[1]
  --           if not win then
  --             return
  --           end
  --           vim.api.nvim_win_call(win, function()
  --             if mtw.get_preview_mode(buf) ~= "inline" then
  --               mtw.toggle_inline()
  --             else
  --               mtw.action("refresh")
  --             end
  --           end)
  --         end)
  --       end,
  --     })
  --   end,
  -- },
  -- Markdown 列表符号自动续行
  {
    "dkarter/bullets.vim",
    ft = { "markdown", "text" },
  },
  -- {
  --   "gunasekar/markview-smart-tables.nvim",
  --   dependencies = { "OXY2DEV/markview.nvim" },
  --   opts = {
  --     wrap_width = 0.9, -- max table width: fraction of the window (0<n<=1)
  --     -- or absolute column count (n>1)
  --     wrap_minwidth = 5, -- smallest a column may shrink to before long
  --     -- words are hard-broken
  --   },
  -- },
  -- Markdown 所见即所得渲染
  -- {
  --   "MeanderingProgrammer/render-markdown.nvim",
  --   ft = { "markdown", "kulala_ui" },
  --   opts = {
  --     file_types = { "markdown", "kulala_ui" },
  --     render_modes = { "n", "c", "v" },
  --     anti_conceal = { enabled = false },
  --     heading = {
  --       sign = true,
  --       icons = { "󰲡 ", "󰲣 ", "󰲥 ", "󰲧 ", "󰲩 ", "󰲫 " },
  --     },
  --     code = {
  --       sign = true,
  --       width = "block",
  --       right_pad = 1,
  --     },
  --     checkbox = {
  --       enabled = true,
  --       unchecked = { icon = " 󰄱 " },
  --       checked = { icon = " 󰱒 " },
  --     },
  --     link = {
  --       enabled = true,
  --     },
  --     bullet = {
  --       enabled = true,
  --       icons = { "●", "○", "◆", "◇" },
  --     },
  --     pipe_table = {
  --       enabled = true,
  --     },
  --   },
  -- },
  -- Markdown 实时预览
  {
    "iamcco/markdown-preview.nvim",
    ft = { "markdown" },
    cmd = { "MarkdownPreviewToggle", "MarkdownPreview", "MarkdownPreviewStop" },
    build = function()
      require("lazy").load({ plugins = { "markdown-preview.nvim" } })
      vim.fn["mkdp#util#install"]()
    end,
    config = function()
      vim.cmd([[do FileType]])
      vim.cmd([[let g:mkdp_auto_close = 0]])
    end,
    keys = {
      { "<leader>mp", ft = "markdown", "<cmd>MarkdownPreviewToggle<cr>", desc = "Markdown Preview" },
      { "<leader>ms", ft = "markdown", "<cmd>MarkdownPreviewStop<cr>", desc = "Markdown Preview" },
    },
  },
}
