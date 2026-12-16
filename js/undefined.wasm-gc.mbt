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
pub struct Optional[_](JsValue)

///|
pub impl[T] FromJsValue for Optional[T] with fn from_js_value(value : JsValue) -> Optional[
  T,
] {
  Optional(value)
}

///|
pub impl[T] ToJsValue for Optional[T] with fn to_js_value(value : Optional[T]) -> JsValue {
  value.0
}

///|
pub fn[T] Optional::is_undefined(self : Optional[T]) -> Bool {
  self.0.is_undefined()
}

///|
pub fn[T : FromJsValue] Optional::unwrap(self : Optional[T]) -> T {
  self.0 |> from_js_value
}

///|
pub fn[T : FromJsValue] Optional::to_option(self : Optional[T]) -> T? {
  if self.is_undefined() {
    None
  } else {
    Some(self.unwrap())
  }
}
