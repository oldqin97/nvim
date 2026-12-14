-- 文档注释生成器（自动生成 JSDoc/docstring）
vim.g.doge_enable_mappings = 1
vim.g.doge_mapping = "<A-d>"
-- 不要用默认的 <Tab>/<S-Tab> 跳转占位符：doge 会创建 buffer 级 <Tab> 映射，
-- 覆盖 blink.cmp 的补全映射；deactivate 时又会把 blink 的映射一起 unmap，
-- 导致 Tab 补全在缓冲区中永久失效（blink 因残留的其他映射而不会重新安装）。
vim.g.doge_mapping_comment_jump_forward = "<A-n>"
vim.g.doge_mapping_comment_jump_backward = "<A-p>"
vim.g.doge_comment_jump_modes = { "n", "s", "i" }
return {
  "kkoomen/vim-doge",
  event = "BufReadPost",
}
