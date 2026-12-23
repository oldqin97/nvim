-- Git 集成：分支图可视化 + 行内改动标记
return {
  -- Git 提交历史图
  {
    "rbong/vim-flog",
    lazy = true,
    cmd = { "Flog", "Flogsplit", "Floggit" },
    keys = {
      { "<F3>", "<cmd>Flog<cr>", desc = "git graph" },
    },
    dependencies = {
      "tpope/vim-fugitive",
    },
  },
  -- Git 行内改动标记（增/删/改）
  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    keys = {
      { "<leader>hl", "<cmd>Gitsigns preview_hunk<cr>", desc = "Preview Hunk" },
      { "<leader>hr", "<cmd>Gitsigns reset_hunk<cr>", desc = "Reset Hunk" },
    },
    opts = {
      signs = {
        add = { text = "" }, -- 新增（Octicons diff_added）
        change = { text = "" }, -- 修改（Octicons diff_modified）
        delete = { text = "" }, -- 删除（Octicons diff_removed）
        topdelete = { text = "" }, -- 顶行删除
        changedelete = { text = "" }, -- 修改+删除（借用 diff_renamed）
        untracked = { text = "" }, -- 未跟踪（问号）
      },
      numhl = true,
      current_line_blame = true,
      current_line_blame_opts = {
        virt_text = true,
        virt_text_pos = "eol",
        delay = 1500,
        ignore_whitespace = false,
      },
    },
  },
}
