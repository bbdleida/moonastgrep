///|
fn path_join(parent : String, name : String) -> String {
  if parent.has_suffix("/") || parent.has_suffix("\\") {
    parent + name
  } else {
    parent + "/" + name
  }
}

///|
fn collect_files(
  paths : Array[String],
  language : @lang.Language,
) -> Array[String] raise CliError {
  let pending = paths.map(path => (path, true))
  let seen : Map[String, Bool] = Map([])
  let files : Array[String] = []
  while pending.pop() is Some((path, explicit)) {
    if seen.contains(path) {
      continue
    }
    seen[path] = true
    let kind = @fs.kind(path, follow_symlink=explicit) catch {
      @fs.IOError(message) => raise FileError(path~, reason=message)
    }
    match kind {
      @fs.Regular =>
        if explicit || language.accepts_path(path) {
          files.push(path)
        }
      @fs.Directory => {
        let entries = @fs.read_dir(path) catch {
          @fs.IOError(message) => raise FileError(path~, reason=message)
        }
        for entry in entries {
          if !entry.has_prefix(".") &&
            entry != "node_modules" &&
            entry != "_build" &&
            entry != "target" {
            pending.push((path_join(path, entry), false))
          }
        }
      }
      _ =>
        if explicit {
          raise FileError(path~, reason="expected a regular file or directory")
        }
    }
  }
  files.sort()
  files
}

///|
fn read_source(path : String) -> String raise CliError {
  let bytes = @fs.read_file_to_bytes(path) catch {
    @fs.IOError(message) => raise FileError(path~, reason=message)
  }
  @utf8.decode(bytes[:], ignore_bom=true) catch {
    _ => raise FileError(path~, reason="source is not UTF-8")
  }
}
