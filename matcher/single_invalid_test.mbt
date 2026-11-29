///|
test "different syntax and extra named arguments do not match" {
  let pattern = @pattern.compile(@lang.JavaScript, "same($A, $A)")
  for source in ["same(x, y)", "same(x, x, x)", "same(x, 'x')"] {
    let statement = @lang.Language::from_name("js").parse(source).children()[0]
    assert_true(@matcher.match_node(pattern, statement.children()[0]) is None)
  }
}
