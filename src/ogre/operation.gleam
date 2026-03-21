import gleam/http
import gleam/http/request.{Request}
import gleam/list
import gleam/option.{type Option, None}
import gleam/string
import gleam/uri
import ogre/origin.{type Origin}

pub type Operation(t) {
  Operation(
    method: http.Method,
    path: String,
    query: Option(String),
    headers: List(#(String, String)),
    body: t,
  )
}

fn default(method, path) {
  Operation(method:, path:, query: None, headers: [], body: <<>>)
}

pub fn get(path) {
  default(http.Get, path)
}

pub fn post(path) {
  default(http.Post, path)
}

/// Set the query of the request.
/// Query params will be percent encoded before being added to the Request.
///
pub fn set_query(
  operation: Operation(body),
  query: List(#(String, String)),
) -> Operation(body) {
  let query =
    list.map(query, fn(pair) {
      let #(key, value) = pair
      uri.percent_encode(key) <> "=" <> uri.percent_encode(value)
    })
    |> string.join(with: "&")
    |> option.Some

  Operation(..operation, query:)
}

/// Set the header with the given value under the given header key.
///
/// If already present, it is replaced.
///
/// Header keys are always lowercase in `gleam_http`. To use any uppercase
/// letter is invalid.
///
pub fn set_header(
  operation: Operation(body),
  key: String,
  value: String,
) -> Operation(body) {
  let headers = list.key_set(operation.headers, string.lowercase(key), value)
  Operation(..operation, headers:)
}

/// Set the body of the request, overwriting any existing body.
pub fn set_body(req: Operation(old_body), body: new_body) -> Operation(new_body) {
  Operation(..req, body:)
}

pub fn to_request(operation: Operation(t), origin: Origin) -> request.Request(t) {
  Request(
    method: operation.method,
    scheme: origin.scheme,
    host: origin.host,
    port: origin.port,
    path: operation.path,
    query: operation.query,
    headers: operation.headers,
    body: operation.body,
  )
}
