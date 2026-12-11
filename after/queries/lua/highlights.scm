; extends
; Lua 的 table_constructor 花括号默认捕获为 @constructor，会被当成“构造器”着色；
; 这里改用标点分组，和其他语言的数组/对象括号保持一致。
(table_constructor
  [
    "{"
    "}"
  ] @punctuation.bracket)
