///|
test "unknown language names report the original input" {
  try @lang.Language::from_name("another-language") catch {
    @lang.UnknownLanguage(name) => assert_eq(name, "another-language")
  } noraise {
    _ => fail("unknown language was accepted")
  }
}
