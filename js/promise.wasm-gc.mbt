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
struct Promise[_] {
  val : JsValue
}

///|
pub impl[T] FromJsValue for Promise[T] with fn from_js_value(value : JsValue) -> Promise[
  T,
] {
  { val: value, }
}

///|
pub impl[T] ToJsValue for Promise[T] with fn to_js_value(value : Promise[T]) -> JsValue {
  value.val
}

///|
fn then_ffi(promise : JsValue, f : (JsValue) -> JsValue) -> JsValue = "moonbit-community:cloudflare-workers-wasmgc-demo/promise" "then"

///|
#as_free_fn
pub fn[A : FromJsValue, B : ToJsValue] Promise::map(
  self : Promise[A],
  f : (A) -> B,
) -> Promise[B] {
  Promise::{ val: then_ffi(self.val, a => to_js_value(f(from_js_value(a)))), }
}

///|
#as_free_fn
pub fn[A : FromJsValue, B] Promise::bind(
  self : Promise[A],
  f : (A) -> Promise[B],
) -> Promise[B] {
  Promise::{ val: then_ffi(self.val, a => f(from_js_value(a)).val), }
}

///|
fn Promise::resolve_ffi(value : JsValue) -> JsValue = "moonbit-community:cloudflare-workers-wasmgc-demo/promise" "resolve"

///|
pub fn[A : ToJsValue] Promise::resolve(value : A) -> Promise[A] {
  { val: Promise::resolve_ffi(value.to_js_value()), }
}
