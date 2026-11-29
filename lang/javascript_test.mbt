///|
test "JavaScript grammar parses calls and the registry recognizes their files" {
  let language = @lang.Language::from_name("js")
  assert_eq(language, @lang.JavaScript)
  assert_true(language.accepts_path("src/app.mjs"))
  assert_false(language.accepts_path("src/app.ts"))
  let root = language.parse("log(value)")
  assert_true(root.sexp().contains("call_expression"))
}
