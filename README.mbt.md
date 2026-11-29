# MoonAstGrep API example

```mbt check
///|
test "search TypeScript using a source-code pattern" {
  let lang = @moonastgrep.Language::from_name("typescript")
  let hits = @moonastgrep.find_all(
    "const value: number = 7; log(value); other(2);", lang, "log($VALUE)",
  )
  assert_eq(hits.map(hit => hit.text), ["log(value)"])
  assert_eq(hits[0].captures[0].nodes[0].text, "value")
}
```
