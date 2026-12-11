-- URL 打开插件：光标移到 URL 上按 gx 快速在浏览器中打开
return {
  "sontungexpt/url-open",
  event = "VeryLazy",
  config = function()
    local status_ok, url_open = pcall(require, "url-open")
    if not status_ok then
      return
    end
    url_open.setup({
      -- 关闭链接高亮和下划线
      highlight = { link = false, active = false },
    })
  end,
}
