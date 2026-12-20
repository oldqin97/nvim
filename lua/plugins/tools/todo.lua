---@diagnostic disable: undefined-field

-- TODO 注释高亮与管理（TODO, FIX, HACK, WARN 等标记）
return {
  "folke/todo-comments.nvim",
  event = "LazyFile",
  dependencies = { "nvim-lua/plenary.nvim" },
  keys = {
    { "<leader>st", false },
    {
      "<A-t>",
      function()
        Snacks.picker.todo_comments({ layout = { preset = "ivy", preview = true } })
      end,
      { desc = "Todo list" },
    },
  },

  opts = {
    keywords = {
      -- 统一使用 gruvbox 暖色板
      FIX = { icon = " ", color = "#fb4934", alt = { "FIXME", "BUG", "FIXIT", "ISSUE" } },
      TODO = { icon = " ", color = "#fabd2f" },
      HACK = { icon = " ", color = "#a89984" },
      WARN = { icon = " ", color = "#fe8019", alt = { "WARNING" } },
      PERF = { icon = "󰘵 ", color = "#d3869b", alt = { "PERFORMANCE", "OPTIMIZE" } },
      NOTE = { icon = "󱝿 ", color = "#b8bb26", alt = { "INFO" } },
      TEST = { icon = "󰤒 ", color = "#8ec07c", alt = { "TESTING", "PASSED", "FAILED" } },
    },
    highlight = {
      keyword = "bg",
      after = "",
      before = "",
    },
  },
}
