///|
test "each of the five languages matches single, repeated, and variadic captures" {
  let cases : Array[(@lang.Language, String)] = [
    (@lang.JavaScript, "log(ok); pair(a, a); pair(a, b); batch(); batch(a, b);"),
    (
      @lang.TypeScript,
      "const ok: number = 1; log(ok); pair(a, a); pair(a, b); batch(); batch(a, b);",
    ),
    (@lang.Python, "log(ok)\npair(a, a)\npair(a, b)\nbatch()\nbatch(a, b)\n"),
    (
      @lang.Go,
      "package demo\nfunc main(){ log(ok); pair(a, a); pair(a, b); batch(); batch(a, b); }\n",
    ),
    (
      @lang.Rust,
      "fn main(){ log(ok); pair(a, a); pair(a, b); batch(); batch(a, b); }\n",
    ),
  ]
  for example in cases {
    let (language, source) = example
    let single = @matcher.find_all(
      source,
      @pattern.compile(language, "log($ARG)"),
    )
    assert_eq(single.length(), 1)
    assert_eq(single[0].captures[0].nodes[0].text, "ok")
    let repeated = @matcher.find_all(
      source,
      @pattern.compile(language, "pair($A, $A)"),
    )
    assert_eq(repeated.map(hit => hit.text), ["pair(a, a)"])
    let many = @matcher.find_all(
      source,
      @pattern.compile(language, "batch($$$ARGS)"),
    )
    assert_eq(many.map(hit => hit.captures[0].nodes.length()), [0, 2])
  }
}

///|
test "non-dollar languages retain literal dollar text inside strings" {
  let pattern = @pattern.compile(@lang.Python, "log('$VALUE', $VALUE)")
  let hits = @matcher.find_all("log('$VALUE', a)\nlog('_VALUE', b)\n", pattern)
  assert_eq(hits.length(), 1)
  assert_eq(hits[0].captures[0].nodes[0].text, "a")
}
