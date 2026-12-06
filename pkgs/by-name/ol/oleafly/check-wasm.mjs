import assert from "node:assert/strict";
import { createHash } from "node:crypto";
import { readdirSync, readFileSync } from "node:fs";
import { join } from "node:path";

const [output, standaloneManifest, inlineManifest] = process.argv.slice(2);
const expectedHashes = (path) =>
  readFileSync(path, "utf8").trim().split("\n").map((line) => line.split(/\s+/, 1)[0]).sort();
const hash = (bytes) => createHash("sha256").update(bytes).digest("hex");

const standalone = [];
const inline = new Set();
for (const entry of readdirSync(output, { recursive: true, withFileTypes: true })) {
  if (!entry.isFile()) continue;
  const path = join(entry.parentPath, entry.name);
  if (path.endsWith(".wasm")) {
    standalone.push(hash(readFileSync(path)));
  } else if (/\.(?:[cm]?js|html)$/.test(path)) {
    const content = readFileSync(path, "utf8");
    // Vite's upstream bundles encode inline modules as base64 strings or data URLs.
    for (const [payload] of content.matchAll(/AGFzbQEAAA[A-Za-z0-9+/]*={0,2}/g)) {
      inline.add(hash(Buffer.from(payload, "base64")));
    }
  }
}

assert.deepEqual(standalone.sort(), expectedHashes(standaloneManifest), "standalone WASM in Vite output");
assert.deepEqual([...inline].sort(), expectedHashes(inlineManifest), "inline WASM in Vite output");
console.log(`Verified ${standalone.length} standalone and ${inline.size} distinct inline WASM modules`);
