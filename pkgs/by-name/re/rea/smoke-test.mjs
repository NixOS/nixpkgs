import assert from "node:assert/strict";
import { spawnSync } from "node:child_process";
import { accessSync, constants, realpathSync, writeFileSync } from "node:fs";
import { createRequire } from "node:module";
import { join } from "node:path";

const [output, skills] = process.argv.slice(2);
const packageRoot = join(output, "lib/node_modules/rea-agents");
const rea = join(output, "bin/rea");
const requireFromRea = createRequire(join(packageRoot, "package.json"));
const { version } = requireFromRea("./package.json");
const env = { ...process.env, PATH: "", REA_MCP_INPUT_SCHEMA_PROFILE: "compact" };

function run(executable, args) {
  const result = spawnSync(executable, args, {
    env,
    encoding: "utf8",
    timeout: 30_000,
    maxBuffer: 8 * 1024 * 1024,
  });
  if (result.error) throw result.error;
  assert.equal(result.status, 0, result.stderr || result.stdout);
  return result.stdout;
}

for (const name of ["rea", "rea-agents"])
  assert.equal(run(join(output, "bin", name), ["--version"]).trim(), version);

const { Client } = requireFromRea("@modelcontextprotocol/client");
const { StdioClientTransport } = requireFromRea("@modelcontextprotocol/client/stdio");
const client = new Client({ name: "nixpkgs-smoke", version: "1" });
const transport = new StdioClientTransport({
  command: rea,
  args: ["mcp"],
  env,
});
try {
  await client.connect(transport, { timeout: 30_000 });
  assert.equal(client.getServerVersion()?.version, version);
  const { tools } = await client.listTools(undefined, { timeout: 30_000 });
  assert.ok(tools.length > 0);
} finally {
  await client.close();
}

const skill = "share/skills/rea/reverse-engineer-anything";
assert.equal(
  realpathSync(join(packageRoot, "skills/reverse-engineer-anything")),
  join(skills, skill),
);
accessSync(join(skills, skill, "SKILL.md"));
accessSync(join(skills, skill, "references"));
accessSync(join(skills, "share/licenses/rea/LICENSE"));
assert.throws(() => requireFromRea.resolve("frida"), { code: "MODULE_NOT_FOUND" });

const setup = JSON.parse(run(rea, ["setup", "--client", "codex", "--dry-run", "--json"]));
assert.ok(setup.plannedActions.some(({ kind }) => kind === "install_skill"));

const { compressSync, decompressSync } = requireFromRea("@napi-rs/lzma/xz");
const sample = Buffer.from("REA packaging smoke test");
assert.deepEqual(decompressSync(compressSync(sample)), sample);

if (process.platform === "darwin") {
  const pty = "@lydell/node-pty-darwin-" + process.arch;
  accessSync(join(packageRoot, "node_modules", pty, "spawn-helper"), constants.X_OK);
  accessSync(join(packageRoot, "bridge/process/rea-process-token-reader"), constants.X_OK);
  accessSync(join(packageRoot, "bridge/native/rea-native-ui"), constants.X_OK);
  env.DEVELOPER_DIR = join(process.env.HOME, "no-toolchain");
}

const scenario = join(process.env.HOME, "scenario.json");
writeFileSync(
  scenario,
  JSON.stringify({
    executable: process.execPath,
    arguments: ["-e", "if (!process.stdout.isTTY) process.exit(1); console.log('nixpkgs-pty')"],
    timeout_ms: 10_000,
  }),
);
// Exercise the same direct Node entry point that setup puts in MCP registrations.
const { normalized_result: capture } = JSON.parse(
  run(process.execPath, [
    join(packageRoot, "scripts/rea.mjs"),
    "capture-process",
    scenario,
    "--json",
  ]),
);
assert.equal(capture.manifest.pty_backend, "node-pty");
assert.equal(capture.exit.code, 0);
assert.equal(capture.settlement.state, "quiesced");
assert.match(capture.frames.map(({ data }) => data).join(""), /nixpkgs-pty/);
