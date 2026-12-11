-- Git 冲突标记快速解决
-- 必须 eager load：插件靠 BufReadPost 自动检测冲突标记，再注册
-- ConflictMarker* 高亮和 buffer-local 映射（co/ct/cb/]x/[x）。
-- 如果懒加载，打开文件时插件还没加载，检测不会执行，当前 buffer
-- 既没有高亮也没有快捷键。
return {
  "rhysd/conflict-marker.vim",
  lazy = false,
}
