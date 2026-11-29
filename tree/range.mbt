///|
/// Zero-based Tree-sitter row and UTF-8 byte column.
#derive(Debug, Eq, ToJson)
pub(all) struct Position {
  row : Int32
  column : Int32
}

///|
/// UTF-8 byte offsets and start-inclusive, end-exclusive positions.
#derive(Debug, Eq, ToJson)
pub(all) struct TextRange {
  start_byte : Int32
  end_byte : Int32
  start : Position
  end : Position
}

///|
pub fn Node::range(self : Node) -> TextRange {
  let start = self.raw.start_position()
  let end = self.raw.end_position()
  {
    start_byte: self.raw.start_byte(),
    end_byte: self.raw.end_byte(),
    start: { row: start.row, column: start.column, },
    end: { row: end.row, column: end.column, },
  }
}
