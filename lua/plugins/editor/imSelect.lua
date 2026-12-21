return {
  -- 使用微信输入法 (patch)
  "keaising/im-select.nvim",
  lazy = false,
  config = function()
    require("im_select").setup({
      -- 在 Normal 模式下，希望切换到的英文输入法 ID
      default_im_select = "com.apple.keylayout.ABC",
      -- 显式指定使用 macism 作为切换命令
      default_command = "/opt/homebrew/bin/macism",

      -- 触发切换回英文的事件（离开插入模式、离开命令行模式）
      set_default_events = { "InsertLeave", "CmdlineLeave" },

      -- 触发恢复之前输入法的事件（进入插入模式）
      set_previous_events = { "InsertEnter" },
    })
  end,
}
