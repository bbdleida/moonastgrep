///|
test "language names and project extensions resolve to distinct grammars" {
  for
    example in [
      ("TS", "input.mts", @lang.TypeScript),
      ("py", "input.pyi", @lang.Python),
      ("go", "input.GO", @lang.Go),
      ("rs", "input.rs", @lang.Rust),
    ] {
    let (name, file, language) = example
    assert_eq(@lang.Language::from_name(name), language)
    assert_true(language.accepts_path(file))
    assert_false(language.accepts_path("input.js"))
  }
}
