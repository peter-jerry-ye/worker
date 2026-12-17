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
struct JsArray[_](JsValue)

///|
fn JsArray::new_ffi() -> JsValue = "moonbit-community:cloudflare-workers-wasmgc-demo/array" "new"

///|
fn JsArray::push_ffi(array : JsValue, value : JsValue) = "moonbit-community:cloudflare-workers-wasmgc-demo/array" "push"

///|
fn JsArray::length_ffi(self : JsValue) -> Int32 = "moonbit-community:cloudflare-workers-wasmgc-demo/array" "length"

///|
pub impl[T] FromJsValue for JsArray[T] with fn from_js_value(value : JsValue) -> JsArray[
  T,
] {
  JsArray(value)
}

///|
pub impl[T] ToJsValue for JsArray[T] with fn to_js_value(arr : JsArray[T]) -> JsValue {
  arr.0
}

///|
pub fn[T] JsArray::new() -> JsArray[T] {
  JsArray(JsArray::new_ffi())
}

///|
#as_free_fn
pub fn[T : FromJsValue] JsArray::get(self : JsArray[T], index : Int32) -> T {
  self.0.get_with_index(index)
}

///|
#as_free_fn
pub fn[T : ToJsValue] JsArray::push(self : JsArray[T], value : T) -> Unit {
  JsArray::push_ffi(self.0, to_js_value(value))
}

///|
#as_free_fn
pub fn[T] JsArray::length(self : JsArray[T]) -> Int32 {
  JsArray::length_ffi(self.0)
}

///|
pub fn[T : FromJsValue] JsArray::to_array(value : JsArray[T]) -> Array[T] {
  Array::makei(value.length(), i => value.get(i))
}

///|
pub fn[T : ToJsValue] JsArray::from_array(arr : Array[T]) -> JsArray[T] {
  let array = JsArray::new()
  for v in arr {
    array.push(v)
  }
  array
}
