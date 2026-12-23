-- HTTP REST 客户端（支持 .http 文件发送请求）
return {
  {
    "mistweaverco/kulala.nvim",
    ft = "http",
    keys = {
      {
        "<F1>",
        function()
          return require("kulala").run()
        end,
        -- "<cmd>lua require('kulala').run()<cr>",
        desc = "rest",
      },
    },
    opts = {
      default_view = "body",
      display_mode = "float",
      ui = {
        win_opts = {
          wo = {
            wrap = true,
            linebreak = true,
          },
        },
      },
    },
    config = function(_, opts)
      require("kulala").setup(opts)

      -- kulala 没有内置选项把响应头渲染成 JSON（Headers / All / Verbose
      -- 固定走 Markdown 表格），这里覆盖内部渲染函数，把 header 转成
      -- JSON 对象并用 ```json 代码块包裹。
      local Markdown = require("kulala.ui.markdown")

      local function headers_to_table(headers)
        local result = {}
        if type(headers) == "table" then
          for k, v in pairs(headers) do
            if type(v) == "table" then
              v = vim.islist(v) and table.concat(vim.tbl_map(tostring, v), ", ") or vim.inspect(v)
            end
            result[tostring(k)] = tostring(v)
          end
          return result
        end
        if type(headers) ~= "string" then return result end
        for line in vim.gsplit(headers, "\n", { plain = true, trimempty = true }) do
          local key, value = line:match("^([^:]+):%s*(.*)$")
          if key then
            key, value = vim.trim(key), vim.trim(value)
            if result[key] == nil then
              result[key] = value
            elseif type(result[key]) == "table" then
              table.insert(result[key], value)
            else
              result[key] = { result[key], value }
            end
          end
        end
        return result
      end

      Markdown.format_headers_table = function(headers)
        local tbl = headers_to_table(headers)
        if next(tbl) == nil then return "_No headers_\n" end
        return Markdown.fenced("json", vim.json.encode(tbl), true) .. "\n"
      end
    end,

    --   -- WORKAROUND: 修复 kulala.nvim 的 bug — set_buffer_contents 中
    --   -- vim.treesitter.start(0, filetype) 会用 0 (当前buf=HTTP)
    --   -- 而不是实际的 response buffer，导致 HTTP 文件的 treesitter
    --   -- 高亮被覆盖。详见 kulala/ui/init.lua:133
    --   --
    --   -- 此 autocmd 在 kulala 响应 buffer 创建后，
    --   -- 重新在所有 HTTP buffer 上启动 treesitter。
    --   --
    --   -- 如果上游已修复，可删除此 workaround。
    --   vim.api.nvim_create_autocmd("BufWinEnter", {
    --     pattern = "kulala://*",
    --     once = false,
    --     callback = function()
    --       vim.schedule(function()
    --         for _, win in ipairs(vim.api.nvim_list_wins()) do
    --           local buf = vim.api.nvim_win_get_buf(win)
    --           if vim.bo[buf].filetype == "http" then
    --             pcall(vim.treesitter.start, buf, "http")
    --           end
    --         end
    --       end)
    --     end,
    --   })
    -- end,
  },
}
