import gleam/http
import gleam/option.{None}
import ogre/origin

pub fn https_test() {
  assert origin.Origin(scheme: http.Https, host: "example.com", port: None)
    == origin.https("example.com")
}

pub fn from_string_strict_test() {
  let assert Error(_) = origin.from_string_strict("https://example.com/path")
}
