---@diagnostic disable: undefined-field

-- Snacks.nvim 核心插件配置（picker, scope, indent, dashboard, bigfile, terminal 等）
local snacks = require("plugins.conf.snacksConf")

return {
  "folke/snacks.nvim",
  priority = 1000,
  lazy = false,
  keys = snacks.keys,
  opts = {
    picker = snacks.picker,
    scope = snacks.scope,
    indent = snacks.indent,
    dashboard = snacks.dashboard,
    bigfile = snacks.bigfile,
    explorer = { enabled = true },
    -- 浮动终端
    terminal = {
      win = {
        position = "float",
        height = math.floor(vim.o.lines * 0.7),
      },
    },
    -- 输入框按键映射
    input = {
      keys = {
        n_esc = { "<esc>", { "cmp_close", "cancel" }, mode = "n", expr = true },
        i_esc = { "<esc>", { "cmp_close", "cancel" }, mode = "i", expr = true },
        i_cr = { "<cr>", { "cmp_accept", "confirm" }, mode = { "i", "n" }, expr = true },
        i_tab = { "<tab>", { "cmp_select_next", "cmp" }, mode = "i", expr = true },
        i_ctrl_w = { "<c-w>", "<c-s-w>", mode = "i", expr = true },
        i_up = { "<up>", { "hist_up" }, mode = { "i", "n" } },
        i_down = { "<down>", { "hist_down" }, mode = { "i", "n" } },
        q = "cancel",
      },
    },
    scroll = { enabled = false },
    image = { enabled = true, doc = { enabled = false } },
    animate = { enabled = true, duration = { step = 10, duration = 100 } },
    notifier = { enabled = true, timeout = 2000 },
    quickfile = { enabled = true },
    statuscolumn = { enabled = false },
    words = { enabled = true },
  },
  -- 显式调用 setup 并覆盖 vim.ui.input / vim.ui.select
  -- snacks 原本依赖 UIEnter 事件来设置，但 headless 模式下 UIEnter 不触发
  config = function(_, opts)
    require("snacks").setup(opts)
    Snacks.input.enable()
    Snacks.picker.setup()
    require("plugins.utils.closed_buffers").setup()
  end,
  -- 初始化：注册调试工具、toggle 开关快捷键
  init = function()
    vim.api.nvim_create_autocmd("User", {
      pattern = "VeryLazy",
      callback = function()
        -- 注册全局调试函数
        _G.dd = function(...)
          Snacks.debug.inspect(...)
        end
        _G.bt = function()
          Snacks.debug.backtrace()
        end
      end,
    })
  end,
}
