///|
#derive(Debug, Eq)
pub(all) suberror ParseError {
  ParserUnavailable(String)
}

///|
#derive(Debug, Eq)
pub(all) enum Syntax {
  JavaScript
  TypeScript
  Python
  Go
  Rust
}

///|
pub struct Node {
  priv raw : @treesitter.Node
  priv source : Bytes
}

///|
/// Parses UTF-8 bytes. Syntax errors are available on the returned tree.
pub fn Syntax::parse(self : Syntax, source : Bytes) -> Node raise ParseError {
  let grammar = match self {
    JavaScript => @javascript.language()
    TypeScript => @typescript.language_typescript()
    Python => @python.language()
    Go => @go.language()
    Rust => @rust.language()
  }
  let parser = @treesitter.Parser::new()
  parser.set_language(grammar) catch {
    _ => raise ParserUnavailable("grammar is incompatible with the parser")
  }
  guard parser.parse(source[:]) is Some(tree) else {
    raise ParserUnavailable("parser did not return a tree")
  }
  { raw: tree.root_node(), source, }
}

///|
pub fn Node::sexp(self : Node) -> String {
  self.raw.to_sexp()
}

///|
pub fn Node::text(self : Node) -> String {
  let (start, end) = self.raw.byte_range()
  @utf8.decode_lossy(self.source[start:end], ignore_bom=true)
}
