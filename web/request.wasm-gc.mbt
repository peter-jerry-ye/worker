//  Copyright 2024 International Digital Economy Academy
// 
//  Licensed under the Apache License, Version 2.0 (the "License");
//  you may not use this file except in compliance with the License.
//  You may obtain a copy of the License at
// 
//      http://www.apache.org/licenses/LICENSE-2.0
// 
//  Unless required by applicable law or agreed to in writing, software
//  distributed under the License is distributed on an "AS IS" BASIS,
//  WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
//  See the License for the specific language governing permissions and
//  limitations under the License.

///|
struct Request(@js.JsValue)

///|
pub impl @js.FromJsValue for Request with fn from_js_value(value : @js.JsValue) -> Request {
  Request(value)
}

///|
pub impl @js.ToJsValue for Request with fn to_js_value(value : Request) -> @js.JsValue {
  value.0
}

///|
fn Request::method_ffi(value : @js.JsValue) -> @js.JsValue = "moonbit-community:cloudflare-workers-wasmgc-demo/request" "get_method"

///|
#as_free_fn
pub fn Request::method_js(self : Request) -> @js.JsString {
  Request::method_ffi(self |> @js.to_js_value) |> @js.from_js_value
}

///|
#alias(method)
#as_free_fn(method)
pub fn Request::http_method(self : Request) -> String {
  self.method_js().to_string()
}

///|
fn Request::url_ffi(value : @js.JsValue) -> @js.JsValue = "moonbit-community:cloudflare-workers-wasmgc-demo/request" "get_url"

///|
#as_free_fn
pub fn Request::url_js(self : Request) -> @js.JsString {
  Request::url_ffi(self |> @js.to_js_value) |> @js.from_js_value
}

///|
#as_free_fn
pub fn Request::url(self : Request) -> String {
  self.url_js().to_string()
}

///|
fn Request::headers_ffi(value : @js.JsValue) -> @js.JsValue = "moonbit-community:cloudflare-workers-wasmgc-demo/request" "get_headers"

///|
#as_free_fn
pub fn Request::headers(self : Request) -> Headers {
  Headers(Request::headers_ffi(self |> @js.to_js_value))
}

///|
fn Request::body_used_ffi(value : @js.JsValue) -> @js.JsValue = "moonbit-community:cloudflare-workers-wasmgc-demo/request" "get_bodyUsed"

///|
#as_free_fn
pub fn Request::body_used_js(self : Request) -> Bool {
  Request::body_used_ffi(self |> @js.to_js_value) |> @js.from_js_value
}

///|
#as_free_fn
pub fn Request::body_used(self : Request) -> Bool {
  self.body_used_js()
}

///|
fn Request::text_ffi(self : @js.JsValue) -> @js.JsValue = "moonbit-community:cloudflare-workers-wasmgc-demo/request" "text"

///|
#as_free_fn
pub fn Request::text_js(self : Request) -> @js.Promise[@js.JsString] {
  Request::text_ffi(self |> @js.to_js_value) |> @js.from_js_value
}

///|
#as_free_fn
pub fn Request::text(self : Request) -> @js.Promise[@js.JsString] {
  self.text_js()
}

///|
struct Headers(@js.JsValue)

///|
pub impl @js.FromJsValue for Headers with fn from_js_value(value : @js.JsValue) -> Headers {
  Headers(value)
}

///|
pub impl @js.ToJsValue for Headers with fn to_js_value(value : Headers) -> @js.JsValue {
  value.0
}

///|
fn Headers::get_ffi(self : @js.JsValue, name : @js.JsValue) -> @js.JsValue = "moonbit-community:cloudflare-workers-wasmgc-demo/headers" "get"

///|
pub fn Headers::get_js(
  self : Headers,
  name : @js.JsString,
) -> @js.Nullable[@js.JsString] {
  Headers::get_ffi(self |> @js.to_js_value, name |> @js.to_js_value)
  |> @js.from_js_value
}

///|
pub fn Headers::get(self : Headers, name : String) -> String? {
  self
  .get_js(@js.JsString::from_string(name))
  .to_option()
  .map(@js.JsString::to_string)
}

///|
fn Headers::has_ffi(self : @js.JsValue, name : @js.JsValue) -> @js.JsValue = "moonbit-community:cloudflare-workers-wasmgc-demo/headers" "has"

///|
fn Headers::has_js(self : Headers, name : @js.JsString) -> Bool {
  Headers::has_ffi(self |> @js.to_js_value, name |> @js.to_js_value)
  |> @js.from_js_value
}

///|
pub fn Headers::has(self : Headers, name : String) -> Bool {
  self.has_js(@js.JsString::from_string(name))
}
