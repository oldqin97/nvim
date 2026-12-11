-- Gruvbox 主题配置
-- 配色原则：
--   1. 常规颜色统一取自 gruvbox 官方色板（c 表），不再混入其它主题的色值；
--   2. 仅覆盖与 gruvbox 默认不同、或默认缺失的高亮分组，避免重复的 link；
--   3. 整块底色的高亮（诊断行等）用 tint() 把强调色混入 bg0，色相统一且柔和。
return {
  {
    "ellisonleao/gruvbox.nvim",
    lazy = false,
    priority = 1000,
    name = "gruvbox",
    config = function()
      -- gruvbox 深色调色板
      local c = {
        bg0 = "#282828",
        bg1 = "#3c3836",
        bg2 = "#504945",
        bg4 = "#7c6f64",
        fg0 = "#fbf1c7",
        fg1 = "#ebdbb2",
        fg2 = "#d5c4a1",
        fg3 = "#bdae93",
        fg4 = "#a89984",
        gray = "#928374",
        red = "#fb4934",
        green = "#b8bb26",
        yellow = "#fabd2f",
        blue = "#83a598",
        purple = "#d3869b",
        aqua = "#8ec07c",
        orange = "#fe8019",
        neutral_yellow = "#d79921",
        neutral_blue = "#458588",
      }

      -- 刻意保留的自定义色（与 gruvbox 暖色基调协调）
      local custom = {
        -- 比 gruvbox blue 更亮的浅蓝，用于普通变量
        variable = "#B3DAFB",
        conflict_ours = "#2e5049",
        conflict_theirs = "#344f69",
        conflict_base = "#754a81",
      }

      -- 把 color 按 alpha 比例混入 bg0，生成柔和的底色
      local function tint(color, alpha)
        local function rgb(hex)
          return tonumber(hex:sub(2, 3), 16), tonumber(hex:sub(4, 5), 16), tonumber(hex:sub(6, 7), 16)
        end
        local fr, fg, fb = rgb(color)
        local br, bg, bb = rgb(c.bg0)
        local function mix(f, b)
          return math.floor(f * alpha + b * (1 - alpha) + 0.5)
        end
        return string.format("#%02x%02x%02x", mix(fr, br), mix(fg, bg), mix(fb, bb))
      end

      require("gruvbox").setup({
        terminal_colors = false,
        undercurl = true,
        underline = true,
        bold = true,
        italic = {
          strings = false,
          emphasis = true,
          comments = false,
          operators = false,
          folds = false,
        },
        strikethrough = true,
        invert_selection = false,
        invert_signs = false,
        invert_tabline = false,
        invert_intend_guides = false,
        inverse = false,
        contrast = "",
        palette_overrides = {},
        dim_inactive = false,
        transparent_mode = true,

        overrides = {
          -- 基础 UI
          -- 普通模式光标；可视模式由 config/autocmds.lua 动态切换为白色
          Cursor = { fg = c.bg0, bg = c.orange, bold = false },
          Search = { fg = c.bg0, bg = c.yellow },
          IncSearch = { fg = c.bg0, bg = c.orange },
          MatchParen = { fg = c.fg0, bg = c.neutral_blue, bold = true },
          -- 搜索时压暗非匹配文本，避免和匹配项抢注意力
          FlashBackdrop = { fg = c.gray },
          SnippetTabstop = { fg = vim.NONE, bg = vim.NONE },

          -- 语法 / Treesitter 高亮
          -- 配色分工（除变量浅蓝外均取自 gruvbox 亮色板）：
          --   函数=yellow  类/类型=aqua  变量=浅蓝  属性/对象键=purple
          --   字符串=green  数字=orange  布尔=red  关键字=purple
          Function = { fg = c.yellow, bold = true },
          ["@function.builtin"] = { fg = c.orange },
          Type = { fg = c.aqua },
          ["@type.definition"] = { fg = c.aqua, bold = true },
          ["@constructor"] = { fg = c.aqua, bold = true },
          ["@lsp.type.class"] = { fg = c.aqua, bold = true },
          ["@lsp.type.interface"] = { fg = c.aqua, bold = true },
          ["@lsp.type.struct"] = { fg = c.aqua, bold = true },
          ["@lsp.type.enum"] = { fg = c.aqua, bold = true },
          ["@variable"] = { fg = custom.variable },
          ["@parameter"] = { fg = c.blue, italic = false, bold = true },
          ["@variable.parameter"] = { fg = c.blue, italic = false, bold = true },
          ["@property"] = { fg = c.purple },
          ["@variable.member"] = { fg = c.purple },
          ["@field"] = { fg = c.purple },
          ["@lsp.typemod.variable.readonly"] = { fg = c.blue, italic = false, bold = true },
          String = { fg = c.green },
          Number = { fg = c.orange, bold = true },
          Float = { link = "Number" },
          Boolean = { fg = c.red, bold = true },
          Keyword = { fg = c.purple, bold = true },
          ["@keyword.function"] = { fg = c.red, bold = true },
          ["@keyword.operator"] = { fg = c.red, bold = true },
          ["@namespace"] = { fg = c.blue },
          ["@module"] = { fg = c.blue },
          ["@include"] = { fg = c.blue },
          ["@keyword.import"] = { fg = c.blue },
          -- 数组/对象的结构符号弱化，突出其中的元素与键
          ["@punctuation.bracket"] = { fg = c.fg2 },
          ["@punctuation.delimiter"] = { fg = c.fg3 },
          ["@string.special.url"] = { underline = false },
          ["@string.special.path"] = { underline = false },
          ["@string.special.path.link"] = { underline = false },
          ["@markup.link"] = { underline = false },
          ["@markup.link.url"] = { underline = false },
          Error = { fg = c.red, undercurl = true },
          Warning = { fg = c.neutral_yellow, bold = true },

          -- 语言特性扩展
          -- 注解 / 装饰器 / 修饰符 / 生命周期（Python @decorator、TS decorator/private、
          -- Rust #[derive] 与 'a 生命周期）：统一用 orange 区分于普通关键字
          ["@attribute"] = { fg = c.orange },
          ["@keyword.modifier"] = { fg = c.orange },
          ["@label"] = { fg = c.orange },
          -- 宏（Rust println!/macro_rules!）：函数级调用但属于编译期特殊语法
          ["@macro"] = { fg = c.orange },
          ["@function.macro"] = { fg = c.orange },
          -- 内置模块 / 标准库命名空间（Lua string/table、JS Intl、Python __future__）
          ["@module.builtin"] = { fg = c.blue },
          -- 标签 / 组件 / 指令（HTML、React JSX、Vue 模板）
          ["@tag"] = { fg = c.aqua },
          ["@tag.builtin"] = { fg = c.aqua },
          ["@tag.attribute"] = { fg = c.purple },
          ["@tag.delimiter"] = { fg = c.fg3 },
          -- Rust Analyzer 的非标准语义 token
          ["@lsp.type.lifetime"] = { fg = c.orange },
          ["@lsp.type.label"] = { fg = c.orange },
          ["@lsp.type.attribute"] = { fg = c.orange },
          ["@lsp.type.builtinAttribute"] = { fg = c.orange },
          ["@lsp.type.derive"] = { fg = c.orange },
          ["@lsp.type.deriveHelper"] = { fg = c.orange },
          ["@lsp.type.union"] = { fg = c.aqua, bold = true },
          ["@lsp.type.typeAlias"] = { fg = c.aqua, bold = true },
          ["@lsp.type.selfKeyword"] = { fg = c.orange },
          ["@lsp.type.selfTypeKeyword"] = { fg = c.aqua, bold = true },
          -- LSP 语义 token 与 Treesitter 的修饰符保持一致
          ["@lsp.type.modifier"] = { fg = c.orange },
          -- LSP defaultLibrary：标准库/内置对象沿用“内置=orange”的规则
          -- （如 TS 的 console/Math/Array.prototype 方法、Lua 标准库）
          ["@lsp.typemod.function.defaultLibrary"] = { fg = c.orange },
          ["@lsp.typemod.method.defaultLibrary"] = { fg = c.orange },
          ["@lsp.typemod.variable.defaultLibrary"] = { fg = c.orange },
          ["@lsp.typemod.property.defaultLibrary"] = { fg = c.orange },

          -- LSP / 诊断高亮
          LspReferenceText = { bg = c.bg4 },
          LspReferenceRead = { bg = c.bg4 },
          LspReferenceWrite = { bg = c.bg4 },
          LspInlayHint = { fg = c.fg4, bg = c.bg1 },
          BlinkCmpKind = { link = "GruvboxYellow" },
          DiagnosticUnnecessary = { fg = c.gray, strikethrough = true },
          DiagnosticLineError = { bg = tint(c.red, 0.30) },
          DiagnosticLineWarn = { bg = tint(c.yellow, 0.24) },
          DiagnosticLineInfo = { bg = tint(c.blue, 0.26) },
          DiagnosticLineHint = { bg = tint(c.aqua, 0.24) },

          -- 插件高亮
          SnacksPickerListCursorLine = { link = "Visual" },
          SnacksIndent1 = { fg = c.red },
          SnacksIndent2 = { fg = c.green },
          SnacksIndent3 = { fg = c.yellow },
          SnacksIndent4 = { fg = c.blue },
          SnacksIndent5 = { fg = c.purple },
          SnacksIndent6 = { fg = c.aqua },
          SnacksIndent7 = { fg = c.orange },
          SnacksIndent8 = { fg = c.fg4 },
          -- conflict-marker.vim：冲突块区域高亮（标记行仍链接 Error）
          ConflictMarkerOurs = { bg = custom.conflict_ours },
          ConflictMarkerTheirs = { bg = custom.conflict_theirs },
          ConflictMarkerCommonAncestorsHunk = { bg = custom.conflict_base },
          BookMarksAdd = { fg = c.yellow },
          BookMarksAnn = { fg = c.yellow },
          BookMarksSign = { bg = c.bg2, fg = c.fg1 },
          BookMarksAnnLn = { bg = c.bg2 },
          BookMarksAddLn = { bg = c.bg2 },
        },
      })
      vim.cmd.colorscheme("gruvbox")
    end,
  },
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "gruvbox",
    },
  },
}
