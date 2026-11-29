# MoonAstGrep

[![Check and Test](https://github.com/bbdleida/moonastgrep/actions/workflows/check.yml/badge.svg)](https://github.com/bbdleida/moonastgrep/actions/workflows/check.yml)

MoonAstGrep searches syntax trees using source-code patterns. The first milestone
supports JavaScript, TypeScript, Python, Go, and Rust. The library runs on
Native, JS and Wasm-GC, and the command-line program runs on Native and Node.js.

## Run the example

Install the current [MoonBit toolchain](https://www.moonbitlang.com/download) and initialize the package index with `moon update`.

```sh
moon run --target native cmd/mag -- run -p 'log($ARG)' -l js examples/javascript.js
moon run --target js cmd/mag -- run -p 'log($ARG)' -l js --json examples/javascript.js
```

Both commands match the `log("JavaScript")` call. The second writes a JSON
array containing each file path, match range, source text and capture list.
JSON ranges are zero-based UTF-8 byte offsets and byte columns with exclusive
end positions. Human output uses one-based rows and byte columns.

Pass a UTF-8 file or directory. Directory searches use the selected language's
file extensions and skip hidden entries, `node_modules`, `_build`, `target`
and discovered symbolic links. With no paths, the CLI searches the current
directory. Exit codes are 0 for matches, 1 for an empty result and 2 for errors.

## Write a pattern

| Pattern | Meaning |
| --- | --- |
| `log($ARG)` | Capture one named syntax node. |
| `log($_)` | Match one named node without capturing it. |
| `$$TOKEN` | Match one named or anonymous node. |
| `log($$$ARGS)` | Capture zero or more named nodes in a sibling list. |
| `same($A, $A)` | Require structurally equal captures. |

A pattern compiles to one syntax node. Go and Rust expression and statement
fragments can be parsed inside a temporary function. Variadic matches prefer
the shortest left capture that allows the remaining pattern to match. The
search reports an error if it exceeds its step budget. The default Smart mode
permits extra unnamed target tokens, and Cst mode compares all tokens.

See [the tested library example](README.mbt.md) and
[grammar provenance](vendor/README.md). YAML rules, rewrites, and SARIF are later
milestones.

## Verify

```sh
moon check --deny-warn --target native,js,wasm-gc
moon test --deny-warn --target native,js,wasm-gc
moon fmt --check
moon info
git diff --exit-code
```

Native builds on Windows use an MSVC developer environment. The GitHub Actions
matrix runs on Linux, macOS, and Windows. The repository is MIT licensed.
See [LICENSE](LICENSE) and [NOTICE](NOTICE).
