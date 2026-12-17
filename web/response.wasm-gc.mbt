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
struct Response(@js.JsValue)

///|
pub impl @js.FromJsValue for Response with fn from_js_value(value : @js.JsValue) -> Response {
  Response(value)
}

///|
pub impl @js.ToJsValue for Response with fn to_js_value(value : Response) -> @js.JsValue {
  value.0
}

///|
fn Response::make_with_string_ffi(
  body : @js.JsValue,
  init : @js.JsValue,
) -> @js.JsValue = "moonbit-community:cloudflare-workers-wasmgc-demo/response" "make_with_string"

///|
pub fn Response::make_with_string_js(
  body : @js.JsString,
  init : ResponseInit,
) -> Response {
  Response::make_with_string_ffi(
    body |> @js.to_js_value,
    init |> @js.to_js_value,
  )
  |> @js.from_js_value
}

///|
pub fn Response::make_with_string(
  body : String,
  init : ResponseInit,
) -> Response {
  Response::make_with_string_js(@js.JsString::from_string(body), init)
}

///|
fn Response::make_ffi() -> @js.JsValue = "moonbit-community:cloudflare-workers-wasmgc-demo/response" "make"

///|
pub fn Response::make() -> Response {
  Response::make_ffi() |> @js.from_js_value
}

///|
struct ResponseInit(@js.JsValue)

///|
pub impl @js.FromJsValue for ResponseInit with fn from_js_value(
  value : @js.JsValue,
) -> ResponseInit {
  ResponseInit(value)
}

///|
pub impl @js.ToJsValue for ResponseInit with fn to_js_value(
  value : ResponseInit,
) -> @js.JsValue {
  value.0
}

///|
fn ResponseInit::make_ffi() -> @js.JsValue = "moonbit-community:cloudflare-workers-wasmgc-demo/response_init" "make"

///|
pub fn ResponseInit::make() -> ResponseInit {
  ResponseInit(ResponseInit::make_ffi())
}

///|
fn ResponseInit::set_status_ffi(
  value : @js.JsValue,
  status : @js.JsValue,
) -> @js.JsValue = "moonbit-community:cloudflare-workers-wasmgc-demo/response_init" "set_status"

///|
#as_free_fn
pub fn ResponseInit::set_status(
  self : ResponseInit,
  status : Int32,
) -> ResponseInit {
  ResponseInit::set_status_ffi(
    self |> @js.to_js_value,
    status |> @js.to_js_value,
  )
  |> @js.from_js_value
}

///|
pub fn ResponseInit::set_status_text_ffi(
  value : @js.JsValue,
  status_text : @js.JsValue,
) -> @js.JsValue = "moonbit-community:cloudflare-workers-wasmgc-demo/response_init" "set_status_text"

///|
#as_free_fn
pub fn ResponseInit::set_status_text_js(
  self : ResponseInit,
  status_text : @js.JsString,
) -> ResponseInit {
  ResponseInit::set_status_text_ffi(
    self |> @js.to_js_value,
    status_text |> @js.to_js_value,
  )
  |> @js.from_js_value
}

///|
#as_free_fn
pub fn ResponseInit::set_status_text(
  self : ResponseInit,
  status_text : String,
) -> ResponseInit {
  self.set_status_text_js(@js.JsString::from_string(status_text))
}
