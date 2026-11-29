///|
#derive(Debug, Eq)
pub(all) suberror LanguageError {
  UnknownLanguage(String)
}

///|
#derive(Debug, Eq)
pub(all) enum Language {
  JavaScript
}

///|
pub fn Language::from_name(name : String) -> Language raise LanguageError {
  match name {
    "js" | "javascript" => JavaScript
    _ => raise UnknownLanguage(name)
  }
}

///|
pub fn Language::name(self : Language) -> String {
  match self {
    JavaScript => "javascript"
  }
}

///|
pub fn Language::accepts_path(self : Language, path : String) -> Bool {
  let extensions = match self {
    JavaScript => [".js", ".jsx", ".mjs", ".cjs"]
  }
  extensions.any(ext => path.has_suffix(ext))
}

///|
pub fn Language::syntax(self : Language) -> @tree.Syntax {
  match self {
    JavaScript => @tree.JavaScript
  }
}

///|
pub fn Language::parse(
  self : Language,
  source : StringView,
) -> @tree.Node raise @tree.ParseError {
  self.syntax().parse(@utf8.encode(source))
}
