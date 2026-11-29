name = "bbdleida/moonastgrep"

version = "0.1.0"

repository = "https://github.com/bbdleida/moonastgrep"

license = "MIT"

keywords = [ "ast", "structural-search", "tree-sitter" ]

description = "Multi-language structural code search in pure MoonBit."

preferred_target = "wasm-gc"

import {
  "moonbit-community/treesitter@0.1.1",
  "moonbit-community/tree-sitter-javascript@0.25.0",
  "moonbit-community/tree-sitter-typescript@0.23.2",
  "moonbit-community/tree-sitter-python@0.23.6",
  "moonbit-community/tree-sitter-go@0.25.0",
  "moonbit-community/tree-sitter-rust@0.24.0",
  "moonbitlang/x@0.5.9",
}
