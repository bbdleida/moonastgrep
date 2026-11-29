///|
test "identifies variable nodes and keeps dollar spelling in quoted strings" {
  let compiled = @pattern.compile(@lang.JavaScript, "f($A, $_, $$$REST, '$A')")
  guard compiled.root() is @pattern.Exact(kind="call_expression", children~, ..) else {
    fail("expected call")
  }
  guard children[1] is @pattern.Exact(kind="arguments", children=args, ..) else {
    fail("expected call arguments")
  }
  assert_true(args[1] is @pattern.Single(name=Some("A"), named_only=true))
  assert_true(args[3] is @pattern.Single(name=None, named_only=true))
  assert_true(args[5] is @pattern.Multiple(Some("REST")))
  assert_true(args[7] is @pattern.Exact(kind="string", ..))
}

///|
test "double dollar allows anonymous nodes" {
  let compiled = @pattern.compile(@lang.JavaScript, "$$OP")
  assert_true(
    compiled.root() is @pattern.Single(name=Some("OP"), named_only=false),
  )
}
