-- blink.cmp 补全插件配置
return {
  {
    "saghen/blink.cmp",
    -- event = "VeryLazy",
    -- event = "InsertEnter",
    -- event = { "InsertEnter", "CmdlineEnter" },
    event = { "LspAttach" },
    dependencies = {
      "moyiz/blink-emoji.nvim",
      "saghen/blink.compat",
      "hrsh7th/cmp-calc",
      "jdrupal-dev/css-vars.nvim",
      "Saecki/crates.nvim",
      {
        "Kaiser-Yang/blink-cmp-dictionary",
        dependencies = { "nvim-lua/plenary.nvim" },
      },
      "mikavilpas/blink-ripgrep.nvim",
    },
    opts = function(_, opts)
      local blink = require("plugins.conf.blinkConf")
      return vim.tbl_deep_extend("force", opts, {
        keymap = blink.keymaps,
        appearance = blink.appearance,
        fuzzy = blink.fuzzy,
        completion = blink.completion,
        sources = blink.sources,
        cmdline = blink.cmdline,
        signature = blink.signature,
      })
    end,
  },
}
