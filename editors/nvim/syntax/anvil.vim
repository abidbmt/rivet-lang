" Anvil's colours for Neovim and Vim, written by the compiler from its lexer's
" words (compiler/src/editor/grammar.rs): `ANVIL_ACCEPT=1 cargo test` writes it
" again. The language server colours what a name is on top of these.

if exists('b:current_syntax')
  finish
endif

syntax keyword anvilKeyword and as await break catch continue else enum fn for if impl
syntax keyword anvilKeyword in is let loop match not on or return struct trait try
syntax keyword anvilKeyword type until use var while
syntax keyword anvilConstant true false nil
syntax keyword anvilSelf self
syntax match anvilModifier /\v<(asset|client|entity|event|input|player|pub|remote|saved|server|synced|tag|value)>\ze\s+(asset|client|entity|event|input|player|pub|remote|saved|server|synced|tag|value|fn|struct|enum|let|var|type|trait)>/
syntax match anvilAttribute /@\h\w*/
syntax match anvilNumber /\v<(0x[0-9a-fA-F_]+|0b[01_]+|\d[0-9_]*(\.[0-9_]+)?([eE][+-]?[0-9_]+)?)>/
syntax match anvilOperator /\v\?\?|\?\.|-\>|\=\>|\.\.\.?|\/\/\=?|[-+*/%^=!<>]\=?/
syntax region anvilString start=/"/ skip=/\\./ end=/"/ contains=anvilEscape,anvilInterpolation
syntax match anvilEscape /\\./ contained
syntax region anvilInterpolation matchgroup=anvilInterpolationDelimiter start=/{/ end=/}/ contained contains=TOP
syntax match anvilComment /--.*$/ contains=@Spell

highlight default link anvilKeyword Keyword
highlight default link anvilConstant Constant
highlight default link anvilSelf Identifier
highlight default link anvilModifier StorageClass
highlight default link anvilAttribute PreProc
highlight default link anvilNumber Number
highlight default link anvilOperator Operator
highlight default link anvilString String
highlight default link anvilEscape SpecialChar
highlight default link anvilInterpolationDelimiter Delimiter
highlight default link anvilComment Comment

let b:current_syntax = 'anvil'
