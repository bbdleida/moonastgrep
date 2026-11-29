# Tree-sitter grammar modules

These modules contain grammar bindings and generated parser tables from
[moonbit-community/treesitter at 05025d4](https://github.com/moonbit-community/treesitter/tree/05025d4e963f5ce7ef0c6cdbd151216837a4c0c3/grammars).
They preserve the upstream versions, module names and MIT notices. The
workspace uses this revision for the explicit `Show::to_string` call required
by the current MoonBit compiler. The parser runtime comes from Mooncakes.
Module-local query data, examples and upstream tests are outside this bundle.
