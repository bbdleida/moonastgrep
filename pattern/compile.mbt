///|
#derive(Debug, Eq)
pub(all) suberror PatternError {
  InvalidPattern(String)
}

///|
#derive(Debug, Eq)
pub(all) enum Shape {
  Exact(kind~ : String, leaf~ : String?, children~ : ReadOnlyArray[Shape])
  Single(name~ : String?, named_only~ : Bool)
  Multiple(String?)
}

///|
pub struct Compiled {
  priv lang : @lang.Language
  priv shape : Shape
}

///|
pub fn Compiled::language(self : Compiled) -> @lang.Language {
  self.lang
}

///|
pub fn Compiled::root(self : Compiled) -> Shape {
  self.shape
}

///|
fn effective_root(root : @tree.Node) -> @tree.Node? {
  let nodes = root
    .children()
    .filter(node => node.is_named() && node.kind() != "comment")
  guard nodes is [node] else { return None }
  if node.kind() == "expression_statement" {
    let children = node.children().filter(child => child.is_named())
    if children is [expression] {
      return Some(expression)
    }
  }
  Some(node)
}

///|
fn assemble(
  node : @tree.Node,
  input : Prepared,
  offset : Int32,
  names : Map[String, Bool],
) -> Shape raise PatternError {
  let kind = node.kind()
  let range = node.range()
  let start = range.start_byte - offset
  let end = range.end_byte - offset
  if node.is_named() &&
    kind.has_suffix("identifier") &&
    input.markers.get(start) is Some(marker) &&
    marker.end == end {
    let multiple = marker.dollars == 3
    if marker.name is Some(name) {
      if names.get(name) is Some(previous) && previous != multiple {
        raise InvalidPattern(
          "metavariable mixes single and multiple captures: " + name,
        )
      }
      names[name] = multiple
    }
    return if multiple {
      Multiple(marker.name)
    } else {
      Single(name=marker.name, named_only=marker.dollars == 1)
    }
  }
  let children = node.children()
  if children.is_empty() {
    let leaf = @utf8.decode_lossy(input.original[start:end], ignore_bom=true)
    return Exact(kind~, leaf=Some(leaf), children=ReadOnlyArray::from_array([]))
  }
  let shapes : Array[Shape] = []
  for child in children {
    shapes.push(assemble(child, input, offset, names))
  }
  Exact(kind~, leaf=None, children=ReadOnlyArray::from_array(shapes[:]))
}

///|
/// Compiles one syntactic pattern in the selected language.
pub fn compile(
  language : @lang.Language,
  source : StringView,
) -> Compiled raise PatternError {
  let input = prepare(
    source,
    language.name() != "javascript" && language.name() != "typescript",
  )
  let root = language.syntax().parse(input.bytes) catch {
      _ => raise InvalidPattern("could not start the language parser")
    }
  guard !root.has_error() && effective_root(root) is Some(node) else {
    raise InvalidPattern("expected one complete syntax node")
  }
  let shape = assemble(node, input, 0, Map([]))
  if shape is Multiple(_) {
    raise InvalidPattern("a multi-node metavariable needs a containing node")
  }
  { lang: language, shape, }
}
