# MoonBit Cloudflare Worker demo

This experimental Worker compiles MoonBit to **Wasm GC** and exports `fetch(request, env)` to JavaScript. It returns a JavaScript `Promise<Response>`. The JavaScript files provide host imports, not a second compilation target.

## Verify offline

Tested with `moon 0.1.20261214`, `moonc v1.0.0-rc2+763180d26-nightly` and Node.js 26.5.0. Use a Node runtime with Wasm GC, Fetch and built-in `node:sqlite`. With the MoonBit toolchain and Node installed, no package downloads, Cloudflare account, credentials or running server are needed:

```sh
moon check --deny-warn
moon test --deny-warn
moon build --target wasm-gc --release --deny-warn
node --test test/offline.test.mjs
```

`moon test` checks the method parser. The Node suite loads the actual release artifact at `_build/wasm-gc/release/build/lib/lib.wasm` with the same imports as `src/index.ts`. It exercises routing, JSON validation, Unicode KV data, rejected promises and parameterized D1 queries using a Map and in-memory SQLite. Rebuild after changing MoonBit code. These tests do not emulate Cloudflare consistency, resource limits or deployment.

## Demo routes

- `GET /` returns `Hello, World!`. Unknown paths outside the API prefix return 404.
- `GET /api/kv?key=hello` and `PUT /api/kv` require `Authorization: MoonBit`. PUT accepts a JSON object with string `key` and `value` fields. GET returns `hello -> null` for a missing entry. Other `/api`-prefixed paths fall back to the greeting after the header check, except for the D1 routes below.
- `PUT /api/d1/user` takes string `username` and `password` fields and an optional string `role` (default `visitor`). `GET /api/d1/user/<username>` returns the role or 404.

**Local demo only:** the header is a fixed example, D1 routes are unprotected, passwords are stored as-is, and malformed bodies may be echoed back. Use fictional data only.

## How the bindings fit together

`js` wraps JavaScript values and promises. `web` provides Fetch and URL APIs; `cloudflare` adds `MY_KV_NAMESPACE` and `MY_DB`. The `lib` package contains the handlers and router. Low-level `*_ffi` functions cross the host boundary, `*_js` methods work with typed wrappers, and convenience methods convert MoonBit strings and arrays. JavaScript promises flatten nested promises; use `bind` for asynchronous callbacks and `map` for plain values.

For optional local Workers integration, install the pinned Node dependencies with `pnpm install --frozen-lockfile`, build the Wasm artifact above, then run `pnpm test --run` for the separate Vitest suite or `pnpm dev --local` for Wrangler. The Vitest suite sets up its own table. For manual local D1 requests, initialize the local database first:

```sh
pnpm exec wrangler d1 execute MY_DB --local --command 'CREATE TABLE IF NOT EXISTS users(id TEXT, password TEXT, role TEXT);'
```
