// Writes the nebular-build-observations-v1 document that upstream's
// tools/create-build-inputs.mjs turns into a nix-source build authority.
// Usage: node observations.mjs <output.json>
// All locators come from the environment set by package.nix.
import { createHash } from "node:crypto";
import { writeFileSync } from "node:fs";

const env = (name) => {
  const value = process.env[name];
  if (!value) throw new Error(`observations: ${name} is not set`);
  return value;
};
// Upstream wants a 64-hex producer identity per component; use the store path.
const producer = (path) => createHash("sha256").update(path).digest("hex");

const component = (name) => ({
  root: env(`nebularComponent_${name}_root`),
  sourceRoot: env(`nebularComponent_${name}_src`),
  producer: producer(env(`nebularComponent_${name}_out`)),
});

const observations = {
  schema: "nebular-build-observations-v1",
  mode: "nix-source",
  target: env("nebularTarget"),
  sourceRoot: env("nebularSourceRoot"),
  components: {
    burst: component("burst"),
    loom: component("loom"),
    solar: component("solar"),
  },
  toolchains: {
    node: env("nebularNode"),
    npm: env("nebularNpm"),
    rust: env("nebularRustc"),
    cargo: env("nebularCargo"),
    compiler: env("nebularCompiler"),
    linker: env("nebularLinker"),
    pkgConfig: env("nebularPkgConfig"),
    systemLibraries: env("nebularSystemLibraries"),
  },
  execution: {
    frontendModules: env("nebularFrontendModules"),
    previewModules: env("nebularPreviewModules"),
    // Must equal the derivation's env, which compiles it into the app.
    environment: { NEBULAR_WEBP_MAGICK: env("NEBULAR_WEBP_MAGICK") },
  },
};

writeFileSync(process.argv[2], JSON.stringify(observations, null, 2) + "\n", { flag: "wx" });
