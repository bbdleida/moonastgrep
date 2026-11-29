# AGENTS.md — MoonAstGrep

## Project
Multi-language structural code search, rule checking and rewriting in pure MoonBit,
built on `moonbit-community/treesitter`. Behaviour follows ast-grep 0.51.3 semantics
(pattern syntax, metavariables, YAML rules, fix/transform). MoonBit source support and
taint analysis are out of scope (that is moongrep's job).

## Toolchain rules
- Use the current MoonBit toolchain. Config files are `moon.mod` / `moon.pkg`.
- Never use `try?` (removed) or `derive(Show)` (deprecated). Use `#derive(Debug, Eq)`.
- Failable APIs use `T raise E` with a `suberror`, not `Result[T, E]`.
- Black-box tests (`*_test.mbt`) must reference package symbols with the `@pkg.` prefix.
- Error-path tests use `try ... catch { ... } noraise { _ => fail(...) }` with exhaustive catch.
- Before calling any dependency API, verify it with `moon ide doc '<query>'` or the
  package's `pkg.generated.mbti`. Do not guess function names or signatures.
- Targets: `native`, `js`, `wasm-gc`. The plain `wasm` backend is not supported by treesitter.

## Layout
- `lang/` grammar registry · `tree/` node view (the only package that touches
  `@treesitter` directly) · `pattern/` · `matcher/` · `rule/` · `fix/` · `edit/` ·
  `report/` · `scan/` · `cmd/mag/` (native CLI) · `wasm/`.
- File system access only in `scan/` and `cmd/`. Core packages stay pure.

## Every task must end with
```bash
moon check --deny-warn --target native,js,wasm-gc
moon test --target native,js,wasm-gc
moon fmt
moon info
```
All four must pass. Then report a one-line summary and a Conventional Commit message.
Do not commit or push; the human reviews and commits.

## Scope discipline
- Only touch the packages named in the task. Do not change other packages' public API
  unless the task says so.
- Write tests first: valid cases and invalid cases in separate files.
- Keep commits small and meaningful. No placeholder code, no empty tests, no
  generated filler.

## Licensing
- Do not copy ast-grep Rust source. Reimplement from documented behaviour.
- Test cases taken from ast-grep go in `testdata/upstream/` with the MIT notice and the
  source file path recorded in `testdata/upstream/SOURCES.md`.
- Expected outputs for differential tests are produced offline by
  `tools/diff_oracle/` running ast-grep 0.51.3 and are committed as JSON. CI never
  downloads or runs upstream.
