///|
test "node views preserve UTF-8 byte offsets, CRLF, and anonymous punctuation" {
  let source =
    #|// 中
    #|let café = "🐈";
  let source = source.replace_all(old="\n", new="\r\n")
  let syntax : @tree.Syntax = @tree.JavaScript
  let root = syntax.parse(@utf8.encode(source))
  assert_false(root.has_error())
  let decl = root.children()[1]
  let semicolon = decl.children().last().unwrap()
  assert_eq(decl.text(), "let café = \"🐈\";")
  assert_eq(decl.range().start_byte, 8)
  assert_eq(decl.range().start.row, 1)
  assert_eq(decl.range().start.column, 0)
  assert_eq(decl.range().end.column, 19)
  assert_false(semicolon.is_named())
  assert_eq(semicolon.kind(), ";")
}
