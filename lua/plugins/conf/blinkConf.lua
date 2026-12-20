---@diagnostic disable: cast-local-type
-- blink.cmp 补全详细配置：按键映射、外观、模糊搜索、签名提示、补全菜单、补全源、命令行补全
-- local supermaven
-- snippet 候选的 kind 数值（与 blink.cmp.types.CompletionItemKind.Snippet 一致）
local snippet_kind = vim.lsp.protocol.CompletionItemKind.Snippet
return {
  -- 补全快捷键映射
  keymaps = {
    ["<Tab>"] = {
      function(cmp)
        if cmp.is_visible() then
          return cmp.select_and_accept()
        end
        -- if supermaven == nil then
        --   local ok, mod = pcall(require, "supermaven-nvim.completion_preview")
        --   supermaven = ok and mod or false
        -- end
        -- if supermaven and supermaven.has_suggestion() then
        --   vim.schedule(supermaven.on_accept_suggestion)
        --   return true
        -- end
      end,
      "fallback",
    },
    ["<C-p>"] = { "scroll_documentation_up", "fallback" },
    ["<C-n>"] = { "scroll_documentation_down", "fallback" },
    ["<Up>"] = { "select_prev", "fallback" },
    ["<Down>"] = { "select_next", "fallback" },
  },

  -- 外观配置
  appearance = {
    nerd_font_variant = "normal",
    kind_icons = {
      Snippet = "󰩫",
      Emoji = "󰞅",
      Math = "",
      Dic = "",
      Css = "",
      Text = "",
      AI = "",
    },
  },

  -- 模糊匹配排序
  -- 不要全局用 "exact"：它会把任何与输入完全相同的词（如别的 buffer 里的 func）无条件排到第一，
  -- 使 LSP 提供的 function 反而靠后。这里只用自定义排序把「完全匹配的 snippet」置顶：
  -- 输入 clg 时 snippet 排第一，输入 func 等普通标识符时仍按分数排序，LSP 的 score_offset=100 生效。
  -- 注意：snippet 的 exact 必须由 matcher 计算（item.exact 在分数排序前写入），
  -- 且一旦 sorts 含 Lua 函数，blink 会回退到 Lua 排序而非 Rust 排序。
  fuzzy = {
    sorts = {
      "score",
      "sort_text",
    },
  },

  -- 函数签名提示窗口配置
  signature = {
    enabled = false,
    window = {
      min_width = 20,
      max_width = 80,
      max_height = 8,
      border = "rounded",
      winblend = 0,
      winhighlight = "Normal:NormalFloat,FloatBorder:FloatBorder,CursorLine:Visual,Search:None",
      scrollbar = false,
      treesitter_highlighting = true,
      show_documentation = true,
    },
  },

  -- 补全菜单配置
  completion = {
    menu = {
      draw = {
        treesitter = {}, -- 禁用 treesitter 菜单高亮以减少渲染开销
        components = {},
        columns = { { "kind_icon" }, { "label", "label_description", gap = 1 }, { "kind" } },
      },
      scrollbar = false,
      border = "rounded",
      winhighlight = "Normal:NormalFloat,FloatBorder:FloatBorder,CursorLine:Visual,Search:None",
    },
    documentation = {
      auto_show = true, -- 关闭自动显示文档，减少后台请求，需要时手动触发
      auto_show_delay_ms = 200,
      draw = function(opts)
        opts.default_implementation(opts)
      end,
      window = {
        border = "rounded",
        scrollbar = false,
        winhighlight = "Normal:NormalFloat,FloatBorder:FloatBorder,CursorLine:Visual,Search:None",
      },
    },

    accept = {
      auto_brackets = {
        enabled = false,
        semantic_token_resolution = {
          enabled = true,
          blocked_filetypes = { "java", "vue" },
          timeout_ms = 100, -- 降低超时，减少接受补全时的阻塞感
        },
      },
    },
    list = {
      max_items = 100,
    },
    trigger = {
      prefetch_on_insert = false,
      show_in_snippet = true,
      show_on_keyword = true,
      show_on_trigger_character = true,
      show_on_blocked_trigger_characters = { " ", "\n", "\t", "/" },
      show_on_accept_on_trigger_character = true,
      show_on_insert_on_trigger_character = true,
      show_on_x_blocked_trigger_characters = { "'", '"', "(", ")", "{", "}", ">", "<" },
    },
  },

  -- 补全源配置
  -- 各 source 作用说明：
  --   lsp        - LSP 语言服务器补全（函数、变量、类型等）
  --   path       - [内置] 文件路径补全，输入 / 或 . 时触发
  --   snippets   - 代码片段模板补全
  --   buffer     - [内置] 当前缓冲区单词补全，从已打开文件中收集
  --   dictionary - 词典单词补全（自定义单词列表）
  --   calc       - 数学表达式计算补全（输入算式自动计算结果）
  --   emoji      - Emoji 表情符号补全（:xxx:）
  --   crates     - Rust Cargo 包名/版本补全
  --   omni       - Vim omnifunc 后备补全
  --   ripgrep    - Ripgrep 项目文本搜索补全
  --   ecolog     - 环境变量名称补全（.env 文件）
  --   css_vars   - CSS 自定义变量补全
  sources = {
    compat = {},
    default = {
      "lsp",
      "path",
      "snippets",
      "buffer",
      "dictionary",
      "calc",
      "emoji",
      "crates",
      "omni",
      "ripgrep",
      "ecolog",
      "css_vars",
    },
    providers = {
      -- LSP 补全：语言服务器提供的代码补全（函数、变量、类型等），优先级最高
      lsp = {
        name = "LSP",
        enabled = true,
        module = "blink.cmp.sources.lsp",
        score_offset = 100,
        opts = { tailwind_color_icon = "██" },
      },
      -- 代码片段补全：LSP 或自定义的代码片段模板（如函数模板、for 循环模板等）
      snippets = {
        name = "Snippets",
        module = "blink.cmp.sources.snippets",
        score_offset = 1,
        -- 在注释、字符串等字面量内部不显示代码片段
        should_show_items = function(ctx)
          -- cursor 来自 nvim_win_get_cursor: {1-indexed row, 0-indexed col}
          local row = ctx.cursor[1] - 1
          local col = ctx.cursor[2]
          -- tree-sitter 的节点区间是左闭右开 [start, end)，
          -- 光标在 // 单行注释末尾（EOL）时会落在 comment node 的 end_col 边界外，
          -- 所以往左回退一列确保落在节点内部（col=0 时不退，// 注释从 col=0 开始本身就在节点内）
          if col > 0 then
            col = col - 1
          end

          -- ignore_injections = false：让 Vue/HTML 的 <script>、JSDoc 等注入语言也参与判断
          local ok, node = pcall(vim.treesitter.get_node, {
            bufnr = ctx.bufnr,
            pos = { row, col },
            ignore_injections = false,
          })

          -- 字符串节点在各语言中命名不一：string / string_content / string_literal /
          -- string_fragment / template_string / string_scalar / string_value 等，统一用 string 匹配
          local extra_string_nodes = {
            char_literal = true,
            character_literal = true,
            rune_literal = true,
            heredoc_body = true,
          }
          -- 字符串插值（`${...}`、f"{...}" 等）内部是代码上下文，应正常显示 snippet
          local interpolation_nodes = {
            template_substitution = true,
            interpolation = true,
          }

          -- 1) 向上遍历祖先节点，处理 injection（如 JSDoc、Vue 的 <script>）等嵌套场景
          if ok and node then
            while node do
              local type = node:type()
              if interpolation_nodes[type] then
                return true
              end
              if type:find("comment", 1, true) or type:find("string", 1, true) or extra_string_nodes[type] then
                return false
              end
              node = node:parent()
            end
          end

          -- 2) 高亮 capture 兜底：部分语法（如 YAML 的 double_quote_scalar）节点名不含 string
          -- get_captures_at_pos() 自 0.13 起废弃（0.15 移除），改用 get_captures(bufnr, { row, col })：
          -- 返回的 CaptureInfo 含 row/col/end_row/end_col，可据此取覆盖范围最小的 capture
          -- 更旧的 Neovim 没有该 API，pcall 失败后跳过这层兜底即可
          local ok_caps, captures = pcall(vim.treesitter.get_captures, ctx.bufnr, { row, col })
          if not ok_caps then
            captures = nil
          end
          if captures then
            -- 只取覆盖范围最小的 capture：插值表达式内部的 @variable 范围比外层 @string 小，
            -- 因此不会把 `${...}` / f"{...}" 里的代码误判成字符串
            local best_len, in_literal = math.huge, false
            for _, cap in ipairs(captures) do
              local len = cap.end_row and ((cap.end_row - cap.row) * 4096 + (cap.end_col - cap.col)) or 0
              local literal = cap.capture:find("^string") ~= nil or cap.capture:find("^comment") ~= nil
              if len < best_len then
                best_len, in_literal = len, literal
              elseif len == best_len and literal then
                in_literal = true
              end
            end
            if in_literal then
              return false
            end
          end

          return true
        end,
      },
      -- Emoji 表情补全：输入 :xxx 自动补全为对应的 emoji 表情符号
      emoji = {
        module = "blink-emoji",
        name = "Emoji",
        score_offset = 15,
        opts = { insert = true },
        -- 仅在 gitcommit、markdown、text 文件类型中显示表情符号补全
        should_show_items = function()
          return vim.tbl_contains({ "gitcommit", "markdown", "text" }, vim.o.filetype)
        end,
      },
      -- 数学计算补全：输入数学表达式自动计算结果并插入（如 2+3= → 5）
      calc = {
        name = "calc",
        module = "blink.compat.source",
        kind = "Math",
      },
      -- 词典补全：从自定义单词列表文件中补全英文单词，使用 ripgrep 搜索匹配
      dictionary = {
        module = "blink-cmp-dictionary",
        name = "Dict",
        async = true, -- 不阻塞核心补全，结果到达后再追加
        score_offset = -1,
        max_items = 5,
        min_keyword_length = 5,
        opts = {
          get_command = "rg",
          get_command_args = function(prefix)
            return {
              "--color=never",
              "--no-line-number",
              "--no-messages",
              "--no-filename",
              "--ignore-case",
              "--",
              prefix,
            }
          end,
          dictionary_files = { vim.fn.expand("~/.config/nvim/dictionary/words.txt") },
        },
        kind = "Dic",
      },
      -- CSS 变量补全：在 JS/TS/CSS/SCSS 等文件中补全自定义 CSS 变量（var(--xxx)）
      css_vars = {
        name = "css-vars",
        module = "css-vars.blink",
        async = true, -- 首次扫描项目可能较慢，不阻塞 LSP/路径等核心补全
        kind = "Css",
        opts = {
          search_extensions = { ".js", ".ts", ".jsx", ".tsx", ".css", ".scss", ".less" },
        },
      },
      -- Rust Crate 补全：在 Cargo.toml 中补全 Rust 包名和版本号
      crates = {
        name = "crates",
        module = "blink.compat.source",
        score_offset = 100,
      },
      -- Omni 补全：调用 vim 的 omnifunc 作为后备补全，仅在未使用 LSP omnifunc 时启用
      omni = {
        module = "blink.cmp.sources.complete_func",
        enabled = function()
          return vim.bo.omnifunc ~= "v:lua.vim.lsp.omnifunc"
        end,
        opts = {
          complete_func = function()
            return vim.bo.omnifunc
          end,
        },
      },
      -- 环境变量补全：在 .env 文件和代码中补全环境变量名称
      ecolog = {
        name = "ecolog",
        score_offset = 11,
        module = "ecolog.integrations.cmp.blink_cmp",
      },
      -- Ripgrep 文本补全：使用 ripgrep 在当前项目中搜索匹配文本作为补全候选项
      -- 仅在 git 仓库中启用：无 .git 时会回退到 cwd，在超大目录（如 js-lab 4.3G/16 万文件）
      -- 中每次输入都会全量 rg 扫描，导致严重卡顿
      ripgrep = {
        module = "blink-ripgrep",
        name = "Ripgrep",
        async = true, -- 项目文本搜索在后台追加，不阻塞菜单首屏
        score_offset = 1,
        enabled = function()
          return vim.fs.root(0, ".git") ~= nil
        end,
        opts = {},
      },
    },
  },

  -- 命令行补全
  cmdline = {
    enabled = true,
    keymap = {
      ["<Tab>"] = { "select_and_accept" },
      ["<Up>"] = { "select_prev", "fallback" },
      ["<Down>"] = { "select_next", "fallback" },
    },
    sources = function()
      local type = vim.fn.getcmdtype()
      -- 反向搜索时使用 buffer 源
      if type == "?" then
        return { "buffer" }
      end
      -- 命令模式使用 cmdline 源
      if type == ":" or type == "@" then
        return { "cmdline" }
      end
      return {}
    end,
    completion = {
      trigger = {
        show_on_blocked_trigger_characters = {},
        show_on_x_blocked_trigger_characters = {},
      },
      list = {
        selection = {
          preselect = true,
          auto_insert = true,
        },
      },
      menu = { auto_show = true },
      ghost_text = { enabled = false },
    },
  },
}
