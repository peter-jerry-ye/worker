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
#external
pub type JsValue

///|
pub(open) trait ToJsValue {
  fn to_js_value(Self) -> JsValue
}

///|
pub(open) trait FromJsValue {
  fn from_js_value(JsValue) -> Self
}

///|
pub fn[T : ToJsValue] to_js_value(value : T) -> JsValue {
  value.to_js_value()
}

///|
pub fn[T : FromJsValue] from_js_value(value : JsValue) -> T {
  T::from_js_value(value)
}

///|
pub impl ToJsValue for Unit with fn to_js_value(_unit) {
  JsValue::null()
}

///|
pub impl FromJsValue for Unit with fn from_js_value(_unit) {
  () // Unit is represented as an empty tuple
}

///|
fn bool_to_js(value : Bool) -> JsValue = "moonbit-community:cloudflare-workers-wasmgc-demo/js" "identity"

///|
fn js_to_bool(value : JsValue) -> Bool = "moonbit-community:cloudflare-workers-wasmgc-demo/js" "identity"

///|
pub impl ToJsValue for Bool with fn to_js_value(value) {
  bool_to_js(value)
}

///|
pub impl FromJsValue for Bool with fn from_js_value(value) {
  js_to_bool(value)
}

///|
fn int_to_js(value : Int32) -> JsValue = "moonbit-community:cloudflare-workers-wasmgc-demo/js" "identity"

///|
fn js_to_int(value : JsValue) -> Int32 = "moonbit-community:cloudflare-workers-wasmgc-demo/js" "identity"

///|
pub impl ToJsValue for Int32 with fn to_js_value(value) {
  int_to_js(value)
}

///|
pub impl FromJsValue for Int32 with fn from_js_value(value) {
  js_to_int(value)
}

///|
fn double_to_js(value : Double) -> JsValue = "moonbit-community:cloudflare-workers-wasmgc-demo/js" "identity"

///|
fn js_to_double(value : JsValue) -> Double = "moonbit-community:cloudflare-workers-wasmgc-demo/js" "identity"

///|
pub impl ToJsValue for Double with fn to_js_value(value) {
  double_to_js(value)
}

///|
pub impl FromJsValue for Double with fn from_js_value(value) {
  js_to_double(value)
}

///|
pub impl ToJsValue for JsValue with fn to_js_value(value) {
  value
}

///|
pub impl FromJsValue for JsValue with fn from_js_value(value) {
  value
}

///|
#as_free_fn
pub fn JsValue::is_bool(self : JsValue) -> Bool = "moonbit-community:cloudflare-workers-wasmgc-demo/js" "is_bool"

///|
#as_free_fn
pub fn JsValue::is_null(self : JsValue) -> Bool = "moonbit-community:cloudflare-workers-wasmgc-demo/js" "is_null"

///|
#as_free_fn
pub fn JsValue::is_undefined(self : JsValue) -> Bool = "moonbit-community:cloudflare-workers-wasmgc-demo/js" "is_undefined"

///|
#as_free_fn
pub fn JsValue::is_number(self : JsValue) -> Bool = "moonbit-community:cloudflare-workers-wasmgc-demo/js" "is_number"

///|
#as_free_fn
pub fn JsValue::is_string(self : JsValue) -> Bool = "moonbit-community:cloudflare-workers-wasmgc-demo/js" "is_string"

///|
#as_free_fn
pub fn JsValue::is_object(self : JsValue) -> Bool = "moonbit-community:cloudflare-workers-wasmgc-demo/js" "is_object"

///|
#as_free_fn
pub fn JsValue::is_symbol(self : JsValue) -> Bool = "moonbit-community:cloudflare-workers-wasmgc-demo/js" "is_symbol"

///|
fn get_globalThis() -> JsValue = "moonbit-community:cloudflare-workers-wasmgc-demo/js" "globalThis"

///|
pub let globalThis : JsValue = get_globalThis()

///|
/// https://tc39.es/ecma262/#sec-object-type
fn JsValue::get_ffi(self : JsValue, key : JsValue) -> JsValue = "moonbit-community:cloudflare-workers-wasmgc-demo/js" "get"

///|
#as_free_fn
pub fn[T : FromJsValue] JsValue::get_with_string_js(
  self : JsValue,
  key : JsString,
) -> T {
  self.get_ffi(key |> to_js_value) |> from_js_value
}

///|
#as_free_fn
pub fn[T : FromJsValue] JsValue::get_with_string(
  self : JsValue,
  key : String,
) -> T {
  self.get_with_string_js(JsString::from_string(key))
}

///|
#as_free_fn
pub fn[T : FromJsValue] JsValue::get_with_symbol(
  self : JsValue,
  key : JS_Symbol,
) -> T {
  self.get_ffi(key |> to_js_value) |> from_js_value
}

///|
#as_free_fn
pub fn[T : FromJsValue] JsValue::get_with_index(
  self : JsValue,
  index : Int32,
) -> T {
  self.get_ffi(index |> to_js_value) |> from_js_value
}

///|
/// https://tc39.es/ecma262/#sec-object-type
fn JsValue::set_ffi(self : JsValue, key : JsValue, value : JsValue) = "moonbit-community:cloudflare-workers-wasmgc-demo/js" "set"

///|
#as_free_fn
pub fn[T : ToJsValue] JsValue::set_with_string(
  self : JsValue,
  key : JsString,
  value : T,
) -> Unit {
  self.set_ffi(key |> to_js_value, value |> to_js_value)
}

///|
#as_free_fn
pub fn[T : ToJsValue] JsValue::set_with_symbol(
  self : JsValue,
  key : JS_Symbol,
  value : T,
) -> Unit {
  self.set_ffi(key |> to_js_value, value |> to_js_value)
}

///|
#as_free_fn
pub fn[T : ToJsValue] JsValue::set_with_index(
  self : JsValue,
  index : Int32,
  value : T,
) -> Unit {
  self.set_ffi(index |> to_js_value, value |> to_js_value)
}

///|
pub fn JsValue::null() -> JsValue = "moonbit-community:cloudflare-workers-wasmgc-demo/js" "null"

///|
pub fn JsValue::undefined() -> JsValue = "moonbit-community:cloudflare-workers-wasmgc-demo/js" "undefined"

///|
fn JsValue::apply_ffi(
  self : JsValue,
  this : JsValue,
  args : JsValue,
) -> JsValue = "moonbit-community:cloudflare-workers-wasmgc-demo/js" "apply"

///|
pub fn[This : ToJsValue, Arg, Result : FromJsValue] JsValue::apply_js(
  self : JsValue,
  this : This,
  args : JsArray[Arg],
) -> Result {
  self.apply_ffi(this |> to_js_value, args |> to_js_value) |> from_js_value
}

///|
pub fn[This : ToJsValue, Arg : ToJsValue, Result : FromJsValue] JsValue::apply(
  self : JsValue,
  this : This,
  args : Array[Arg],
) -> Result {
  self.apply_js(this, JsArray::from_array(args))
}
