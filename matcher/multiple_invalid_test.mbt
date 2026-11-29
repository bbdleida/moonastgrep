///|
test "variadic backtracking consumes a bounded search budget" {
  let pattern = @pattern.compile(@lang.JavaScript, "f($$$X, finish)")
  let root = @lang.Language::from_name("js").parse("f(a, b, c, d)")
  let call = root.children()[0].children()[0]
  assert_true(@matcher.match_node(pattern, call) is None)
  try @matcher.match_node(pattern, call, max_steps=3) catch {
    @matcher.SearchLimit(limit) => assert_eq(limit, 3)
    @matcher.PatternDepthLimit | @matcher.SourceParseError =>
      fail("expected a step limit")
  } noraise {
    _ => fail("search should report its limit")
  }
}
