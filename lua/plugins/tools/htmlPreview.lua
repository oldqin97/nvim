-- HTML 文件浏览器实时预览（纯 Lua，无 Node 进程）
return {
  "brianhuster/live-preview.nvim",
  cmd = { "LivePreview" },
  keys = {
    { "<leader>hp", ft = { "html", "markdown", "markdown.mdx" }, "<cmd>LivePreview start<CR>", desc = "HTML/Markdown Live Preview" },
    { "<leader>hs", ft = { "html", "markdown", "markdown.mdx" }, "<cmd>LivePreview close<CR>", desc = "Stop Live Preview" },
  },
  config = function()
    require("livepreview.config").set({
      port = 9229,
      address = "127.0.0.1",
      dynamic_root = true,
      picker = "snacks.picker",
    })
  end,
}
