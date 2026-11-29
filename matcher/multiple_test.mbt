///|
fn call(source : String) -> @tree.Node raise {
  @lang.Language::from_name("js").parse(source).children()[0].children()[0]
}

///|
test "variadic argument captures may be empty and backtrack to the next pattern" {
  let pattern = @pattern.compile(@lang.JavaScript, "f($$$ARGS, last)")
  let empty = @matcher.match_node(pattern, call("f(last)")).unwrap()
  assert_eq(empty.captures[0].nodes.length(), 0)
  let many = @matcher.match_node(pattern, call("f(last, obj.call(), last)")).unwrap()
  assert_true(many.captures[0].multiple)
  assert_eq(many.captures[0].nodes.map(node => node.text), [
    "last", "obj.call()",
  ])
}

///|
test "adjacent variadics prefer the shortest viable left capture" {
  let pattern = @pattern.compile(@lang.JavaScript, "f($$$LEFT, $$$RIGHT)")
  let hit = @matcher.match_node(pattern, call("f(1, 2, 3)")).unwrap()
  assert_eq(hit.captures[0].nodes.length(), 0)
  assert_eq(hit.captures[1].nodes.map(node => node.text), ["1", "2", "3"])
}
