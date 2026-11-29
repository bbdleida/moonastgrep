///|
test "same-name captures require equal syntax even when formatting differs" {
  let pattern = @pattern.compile(@lang.JavaScript, "same($A, $A)")
  let root = @lang.Language::from_name("js").parse("same(a + b, a+b)")
  let call = root.children()[0].children()[0]
  let hit = @matcher.match_node(pattern, call).unwrap()
  assert_eq(hit.text, "same(a + b, a+b)")
  assert_eq(hit.captures[0].name, "A")
  assert_eq(hit.captures[0].nodes[0].text, "a + b")
}

///|
test "an unnamed node is available only to a double-dollar metavariable" {
  let root = @lang.Language::from_name("js").parse("call(x)")
  let args = root.children()[0].children()[0].children()[1]
  let token = args.children()[0]
  let named = @pattern.compile(@lang.JavaScript, "$A")
  let either = @pattern.compile(@lang.JavaScript, "$$A")
  assert_true(@matcher.match_node(named, token) is None)
  assert_eq(
    @matcher.match_node(either, token).unwrap().captures[0].nodes[0].text,
    "(",
  )
}
