" Rivet's colours for Neovim and Vim, written by the compiler from its lexer's
" words (compiler/src/editor/grammar.rs): `RIVET_ACCEPT=1 cargo test` writes it
" again. The language server colours what a name is on top of these.

if exists('b:current_syntax')
  finish
endif

syntax keyword rivetKeyword and as await break catch continue else enum fn for if impl
syntax keyword rivetKeyword in is let loop match not on or return struct trait try
syntax keyword rivetKeyword type until use var while
syntax keyword rivetConstant true false nil
syntax keyword rivetSelf self
syntax match rivetModifier /\v<(asset|client|entity|event|input|player|pub|remote|saved|server|synced|tag|test|value)>\ze\s+(asset|client|entity|event|input|player|pub|remote|saved|server|synced|tag|test|value|fn|struct|enum|let|var|type|trait)>/
syntax match rivetAttribute /@\h\w*/
syntax match rivetNumber /\v<(0x[0-9a-fA-F_]+|0b[01_]+|\d[0-9_]*(\.[0-9_]+)?([eE][+-]?[0-9_]+)?)>/
syntax match rivetOperator /\v\?\?|\?\.|-\>|\=\>|\.\.\.?|\/\/\=?|[-+*/%^=!<>]\=?/
syntax region rivetString start=/"/ skip=/\\./ end=/"/ contains=rivetEscape,rivetInterpolation
syntax match rivetEscape /\\./ contained
syntax region rivetInterpolation matchgroup=rivetInterpolationDelimiter start=/{/ end=/}/ contained contains=TOP
syntax match rivetComment /--.*$/ contains=@Spell

highlight default link rivetKeyword Keyword
highlight default link rivetConstant Constant
highlight default link rivetSelf Identifier
highlight default link rivetModifier StorageClass
highlight default link rivetAttribute PreProc
highlight default link rivetNumber Number
highlight default link rivetOperator Operator
highlight default link rivetString String
highlight default link rivetEscape SpecialChar
highlight default link rivetInterpolationDelimiter Delimiter
highlight default link rivetComment Comment

let b:current_syntax = 'rivet'
