///|
test "Smart skips an extra anonymous keyword and Cst requires exact tokens" {
  let pattern = @pattern.compile(@lang.JavaScript, "function $NAME() {}")
  let source = "async function first() {}\nfunction second() {}"
  let smart = @matcher.find_all(source, pattern)
  let cst = @matcher.find_all(source, pattern, strictness=@matcher.Cst)
  assert_eq(smart.map(hit => hit.captures[0].nodes[0].text), ["first", "second"])
  assert_eq(cst.map(hit => hit.captures[0].nodes[0].text), ["second"])
}

///|
test "Smart still requires anonymous operators written in the pattern" {
  let pattern = @pattern.compile(@lang.JavaScript, "$A + $B")
  let hits = @matcher.find_all("const x = a + b; const y = a - b;", pattern)
  assert_eq(hits.map(hit => hit.text), ["a + b"])
}
