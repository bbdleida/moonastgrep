///|
test "run options accept aliases, paths, and an option terminator" {
  let args = ["run", "--json", "-p", "call($A)", "-l", "ts", "--", "-input.ts"]
  guard parse_options(args[:]) is Run(options) else { fail("expected run") }
  assert_eq(options.pattern, "call($A)")
  assert_eq(options.language, @lang.TypeScript)
  assert_eq(options.paths, ["-input.ts"])
  assert_true(options.json)
}
