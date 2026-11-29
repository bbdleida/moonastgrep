///|
test "unbound single-node wildcards can match different nodes" {
  let compiled = @pattern.compile(@lang.JavaScript, "pair($_, $_)")
  let hits = @matcher.find_all("pair(x, 2);", compiled)
  assert_eq(hits.length(), 1)
  assert_true(hits[0].captures.is_empty())
}

///|
test "a repeated variadic compares the ordered node sequence" {
  let compiled = @pattern.compile(
    @lang.JavaScript,
    "pair(left($$$A), right($$$A))",
  )
  let source =
    #|pair(left(x+y, z), right(x + y, z));
    #|pair(left(x, z), right(z, x));
    #|pair(left(x), right(x, x));
  let hits = @matcher.find_all(source, compiled)
  assert_eq(hits.length(), 1)
  assert_eq(hits[0].captures[0].nodes.map(node => node.text), ["x+y", "z"])
}
