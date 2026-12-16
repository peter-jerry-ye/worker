import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import { DatabaseSync } from "node:sqlite";
import test from "node:test";
import web from "../web/import.mjs";
import cloudflare from "../cloudflare/import.mjs";

const wasm = new URL("../_build/wasm-gc/release/build/lib/lib.wasm", import.meta.url);
const { instance } = await WebAssembly.instantiate(await readFile(wasm), { ...web, ...cloudflare });
const headers = { Authorization: "MoonBit" };

function request(path, env = {}, options = {}) {
  const req = new Request(`https://worker.invalid${path}`, options);
  const response = instance.exports.fetch(req, env);
  assert.ok(response instanceof Promise);
  return response;
}

async function expectResponse(promise, status, body) {
  const response = await promise;
  assert.ok(response instanceof Response);
  assert.equal(response.status, status);
  assert.equal(await response.text(), body);
}

test("routing and middleware preserve the public and protected fallbacks", async () => {
  await expectResponse(request("/"), 200, "Hello, World!");
  await expectResponse(request("/unknown"), 404, "Not Found");
  await expectResponse(request("/api"), 401, "Unauthorized");
  await expectResponse(request("/api/kv?key=x", {}, { headers: { authorization: "wrong" } }), 401, "Unauthorized");
  await expectResponse(request("/api", {}, { headers }), 200, "Hello, World!");
  await expectResponse(request("/api/kv", {}, { headers }), 404, "Not Found");
});

test("KV round-trips Unicode and distinguishes missing from empty values", async () => {
  const store = new Map();
  const env = {
    MY_KV_NAMESPACE: {
      async put(key, value) { store.set(key, value); },
      async get(key, type) {
        assert.equal(type, "text");
        return store.get(key) ?? null;
      },
    },
  };
  const key = "a+b 🌙";
  const get = () => request(`/api/kv?key=${encodeURIComponent(key)}`, env, { headers });
  await expectResponse(get(), 200, `${key} -> null`);
  for (const value of ["世界🌍", ""]) {
    const body = JSON.stringify({ key, value });
    await expectResponse(request("/api/kv", env, { method: "PUT", headers, body }), 200, "");
    assert.equal(store.get(key), value);
    await expectResponse(get(), 200, `${key} -> ${value}`);
  }
});

test("invalid bodies fail before accessing either binding", async () => {
  const put = (path, body) => request(path, {}, { method: "PUT", headers, body });
  await expectResponse(put("/api/kv", "{"), 400, "failed to parse: {");
  await expectResponse(put("/api/kv", '{"key":"x","value":2}'), 400, "failed to parse kv data");
  await expectResponse(put("/api/d1/user", "{}"), 400, "failed to parse user data");
});

test("D1 runs parameterized queries and returns explicit and default roles", async (t) => {
  const db = new DatabaseSync(":memory:");
  t.after(() => db.close());
  db.exec("CREATE TABLE users(id TEXT, password TEXT, role TEXT)");
  const env = {
    MY_DB: {
      prepare(sql) {
        const statement = db.prepare(sql);
        return {
          bind(...values) {
            // Node SQLite treats ?1, ?2, ... as named parameters.
            const params = Object.fromEntries(values.map((v, i) => [`?${i + 1}`, v]));
            return {
              async run() { return { success: statement.run(params).changes === 1 }; },
              async first(column) { return statement.get(params)?.[column] ?? null; },
            };
          },
        };
      },
    },
  };
  const path = "/api/d1/user";
  await expectResponse(request(`${path}/missing`, env), 404, "failed to get role of missing");
  for (const [username, role] of [["one", "admin"], ["two", undefined]]) {
    const body = JSON.stringify({ username, password: "demo", role });
    await expectResponse(request(path, env, { method: "PUT", body }), 200, "");
    await expectResponse(request(`${path}/${username}`, env), 200, role ?? "visitor");
  }
});

test("D1 unsuccessful writes return an error response", async () => {
  const stmt = {
    bind() { return this; },
    async run() { return { success: false }; },
  };
  const env = { MY_DB: { prepare: () => stmt } };
  const body = JSON.stringify({ username: "demo", password: "demo" });
  await expectResponse(request("/api/d1/user", env, { method: "PUT", body }), 500, "failed to insert");
});

test("rejected host promises propagate through the Wasm callback", async () => {
  const error = new Error("KV unavailable");
  const env = { MY_KV_NAMESPACE: { async get() { throw error; } } };
  await assert.rejects(request("/api/kv?key=x", env, { headers }), error);
});
