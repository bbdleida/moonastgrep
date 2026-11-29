///|
#derive(Debug, Eq)
pub(all) suberror LanguageError {
  UnknownLanguage(String)
}

///|
#derive(Debug, Eq)
pub(all) enum Language {
  JavaScript
  TypeScript
  Python
  Go
  Rust
}

///|
pub fn Language::from_name(name : String) -> Language raise LanguageError {
  match name.to_lower() {
    "js" | "javascript" => JavaScript
    "ts" | "typescript" => TypeScript
    "py" | "python" => Python
    "go" | "golang" => Go
    "rs" | "rust" => Rust
    _ => raise UnknownLanguage(name)
  }
}

///|
pub fn Language::name(self : Language) -> String {
  match self {
    JavaScript => "javascript"
    TypeScript => "typescript"
    Python => "python"
    Go => "go"
    Rust => "rust"
  }
}

///|
pub fn Language::accepts_path(self : Language, path : String) -> Bool {
  let extensions = match self {
    JavaScript => [".js", ".jsx", ".mjs", ".cjs"]
    TypeScript => [".ts", ".mts", ".cts"]
    Python => [".py", ".pyi"]
    Go => [".go"]
    Rust => [".rs"]
  }
  let path = path.to_lower()
  extensions.any(ext => path.has_suffix(ext))
}

///|
pub fn Language::syntax(self : Language) -> @tree.Syntax {
  match self {
    JavaScript => @tree.JavaScript
    TypeScript => @tree.TypeScript
    Python => @tree.Python
    Go => @tree.Go
    Rust => @tree.Rust
  }
}

///|
pub fn Language::parse(
  self : Language,
  source : StringView,
) -> @tree.Node raise @tree.ParseError {
  self.syntax().parse(@utf8.encode(source))
}
