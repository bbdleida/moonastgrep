///|
priv struct Marker {
  end : Int32
  name : String?
  dollars : Int32
}

///|
priv struct Prepared {
  bytes : Bytes
  original : Bytes
  markers : Map[Int32, Marker]
}

///|
fn ident_byte(n : Int32) -> Bool {
  (65 <= n && n <= 90) ||
  (97 <= n && n <= 122) ||
  (48 <= n && n <= 57) ||
  n == 95 ||
  n == 36 ||
  n >= 128
}

///|
fn upper_start(n : Int32) -> Bool {
  (65 <= n && n <= 90) || n == 95
}

///|
fn upper_continue(n : Int32) -> Bool {
  upper_start(n) || (48 <= n && n <= 57)
}

///|
// The substitution preserves each original byte offset. A marker only
// becomes a metavariable if it covers an entire identifier node.
fn prepare(source : StringView, expand : Bool) -> Prepared {
  let original = @utf8.encode(source)
  let markers : Map[Int32, Marker] = Map([])
  let replace = Array::make(original.length(), false)
  let mut i = 0
  while i < original.length() {
    if original[i].to_int() != 36 ||
      (i > 0 && ident_byte(original[i - 1].to_int())) {
      i += 1
      continue
    }
    let start = i
    while i < original.length() && original[i].to_int() == 36 {
      i += 1
    }
    let dollars = i - start
    let name_start = i
    if i < original.length() && upper_start(original[i].to_int()) {
      i += 1
      while i < original.length() && upper_continue(original[i].to_int()) {
        i += 1
      }
    }
    if dollars > 3 ||
      (i == name_start && dollars < 3) ||
      (i < original.length() && ident_byte(original[i].to_int())) {
      continue
    }
    let name = if i == name_start || original[name_start].to_int() == 95 {
      None
    } else {
      Some(@utf8.decode_lossy(original[name_start:i]))
    }
    markers[start] = { end: i, name, dollars, }
    if expand {
      for j in start..<name_start {
        replace[j] = true
      }
    }
  }
  let bytes = if expand {
    Bytes::makei(original.length(), i => {
      if replace[i] {
        b'_'
      } else {
        original[i]
      }
    })
  } else {
    original
  }
  { bytes, original, markers, }
}
