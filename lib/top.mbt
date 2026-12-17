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
#export_name("fetch")
pub fn fetch_ffi(request : @web.Request, env : @cf.Env) -> @js.JsValue {
  fetch(request, env) |> @js.to_js_value
}

///|
fn fetch(request : @web.Request, env : @cf.Env) -> @js.Promise[@web.Response] {
  let secured_router = Router((verb, path) => {
    match (verb, path) {
      (GET, "/api/kv") => Some(get_handler)
      (PUT, "/api/kv") => Some(put_handler)
      _ => Some(hello_handler)
    }
  })
  let router = Router((verb, path) => {
    match (verb, path) {
      (GET, "/") => Some(hello_handler)
      (PUT, "/api/d1/user") => Some(create_user)
      (GET, [.. "/api/d1/user/", ..]) => Some(get_user_role)
      (_, [.. "/api", ..]) =>
        Some(naive_auth_middleware(secured_router.to_handler()))
      _ => None
    }
  })
  router.to_handler().apply(request, env)
}

///|
let hello_handler : Handler = Handler(fn(
  _request : @web.Request,
  _env : @cf.Env,
) -> @js.Promise[@web.Response]? {
  Some(
    @js.Promise::resolve(
      @web.Response::make_with_string(
        "Hello, World!",
        @web.ResponseInit::make(),
      ),
    ),
  )
})

///|
let put_handler : Handler = Handler(fn(
  request : @web.Request,
  env : @cf.Env,
) -> @js.Promise[@web.Response]? {
  let text = request.text_js()
  Some(
    text.bind(t => {
      let text = t.to_string()
      try @json.parse(text) catch {
        _ =>
          @web.Response::make_with_string(
            "failed to parse: \{text}",
            @web.ResponseInit::make().set_status(400),
          )
          |> @js.Promise::resolve
      } noraise {
        { "key": String(key), "value": String(value), .. } =>
          env
          .kv("MY_KV_NAMESPACE")
          .put_string(key, value)
          .map(fn(_unit) { @web.Response::make() })
        _ =>
          @web.Response::make_with_string(
            "failed to parse kv data",
            @web.ResponseInit::make().set_status(400),
          )
          |> @js.Promise::resolve
      }
    }),
  )
})

///|
let get_handler : Handler = Handler(fn(
  request : @web.Request,
  env : @cf.Env,
) -> @js.Promise[@web.Response]? {
  let params = @web.URL::make(request.url()).searchParams()
  params
  .get("key")
  .map(key => {
    env
    .kv("MY_KV_NAMESPACE")
    .get_string(key)
    .map(fn(str : @js.Nullable[@js.JsString]) -> @web.Response {
      let result = str
        .to_option()
        .map(@js.JsString::to_string)
        .unwrap_or("null")
      @web.Response::make_with_string(
        "\{key} -> \{result}",
        @web.ResponseInit::make(),
      )
    })
  })
})

///|
pub fn naive_auth_middleware(
  handler : Handler,
  with_fall_through~ : Bool = false,
) -> Handler {
  Handler(fn(
    request : @web.Request,
    env : @cf.Env,
  ) -> @js.Promise[@web.Response]? {
    let headers = request.headers()
    if headers.get("Authorization") is Some("MoonBit") {
      (handler.0)(request, env)
    } else if with_fall_through {
      None
    } else {
      Some(
        @js.Promise::resolve(
          @web.Response::make_with_string(
            "Unauthorized",
            @web.ResponseInit::make().set_status(401),
          ),
        ),
      )
    }
  })
}
