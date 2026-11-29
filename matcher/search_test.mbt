///|
test "whole-tree search finds nested calls once and keeps UTF-8 slices" {
  let source =
    #|// log(skip)
    #|let data = "log(skip)";
    #|log(log("猫"));
    #|log(value);
  let pattern = @pattern.compile(@lang.JavaScript, "log($A)")
  let hits = @matcher.find_all(source, pattern)
  assert_eq(hits.map(hit => hit.text), [
    "log(log(\"猫\"))", "log(\"猫\")", "log(value)",
  ])
  let bytes = @utf8.encode(source)
  for hit in hits {
    let range = hit.range
    let actual = @utf8.decode(bytes[range.start_byte:range.end_byte])
    assert_eq(actual, hit.text)
  }
  assert_eq(hits[0].captures[0].nodes[0].text, "log(\"猫\")")
  assert_eq(hits[2].captures[0].nodes[0].text, "value")
}

///|
test "search returns good subtrees when a different declaration has a syntax error" {
  let pattern = @pattern.compile(@lang.JavaScript, "log($A)")
  let hits = @matcher.find_all("const broken = ;\nlog(ok);\n", pattern)
  assert_eq(hits.map(hit => hit.text), ["log(ok)"])
}
