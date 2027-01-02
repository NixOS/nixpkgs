import { execFileSync } from "node:child_process";
import crypto from "node:crypto";
import fs from "node:fs";
import path from "node:path";
import { pathToFileURL } from "node:url";

const [
  consoleDir,
  workspaceDir,
  resourcesDir,
  outPath,
  version,
  platform,
  electronVersion,
  nodeVersion,
  browserVersion,
  playwrightDriverPath,
] = process.argv.slice(2);

if (!playwrightDriverPath) {
  throw new Error(
    "Usage: stage.mjs <consoleDir> <workspaceDir> <resourcesDir> <outPath> <version> <platform> <electronVersion> <nodeVersion> <browserVersion> <playwrightDriverPath>",
  );
}

const readJson = (file) => JSON.parse(fs.readFileSync(file, "utf8"));
const pkg = readJson(path.join(consoleDir, "package.json"));
const appMeta = readJson(
  path.join(consoleDir, "release-support", "windows", "app.json"),
);

if (pkg.version !== version) {
  throw new Error(
    `workbench/console/package.json version mismatch: expected ${version}, got ${pkg.version}`,
  );
}
if (appMeta.version !== version) {
  throw new Error(
    `release-support/windows/app.json version mismatch: expected ${version}, got ${appMeta.version}`,
  );
}

const target = path.join(workspaceDir, "workbench", "console");
const nodeModules = path.join(target, "node_modules");
fs.mkdirSync(nodeModules, { recursive: true });

for (const dep of Object.keys(pkg.dependencies)) {
  if (dep === "playwright-core") continue;
  fs.cpSync(
    path.join(consoleDir, "node_modules", dep),
    path.join(nodeModules, dep),
    { recursive: true },
  );
}
fs.symlinkSync(playwrightDriverPath, path.join(nodeModules, "playwright-core"));

const { bundleWorkbench } = await import(
  pathToFileURL(path.join(consoleDir, "scripts", "bundle-workbench.mjs")).href
);
const { stagePackages } = await import(
  pathToFileURL(path.join(consoleDir, "extension-package.mjs")).href
);
await bundleWorkbench(consoleDir, target);
await stagePackages(consoleDir, target);

const epoch = "1970-01-01T00:00:00.000Z";
const demoInputs = execFileSync(
  path.join(target, "arachne-paint-tools"),
  ["stage-release-demo", consoleDir, workspaceDir, epoch],
  { encoding: "utf8" },
);

const hash = crypto.createHash("sha256").update(outPath).digest();
hash[6] = (hash[6] & 0x0f) | 0x50;
hash[8] = (hash[8] & 0x3f) | 0x80;
const hex = hash.subarray(0, 16).toString("hex");
const buildId = `${hex.slice(0, 8)}-${hex.slice(8, 12)}-${hex.slice(12, 16)}-${hex.slice(16, 20)}-${hex.slice(20, 32)}`;

const buildInfo = {
  version,
  packageVersion: version,
  buildId,
  platform,
  electron: electronVersion,
  node: `v${nodeVersion}`,
  browser: browserVersion,
  created: epoch,
  inputs: JSON.parse(demoInputs),
  updateKey: null,
};

fs.writeFileSync(
  path.join(resourcesDir, "build-info.json"),
  `${JSON.stringify(buildInfo)}\n`,
);

// Upstream rasterizes these menu glyphs with sharp, a devDependency whose
// prebuilt native binary would need separate packaging; render the same SVGs
// with librsvg's rsvg-convert instead.
const { workspaceIcons } = await import(
  pathToFileURL(path.join(consoleDir, "public", "workspace-icons.mjs")).href
);
const { titleMenuIcons, nativeExtraIcons } = await import(
  pathToFileURL(path.join(consoleDir, "public", "title-menu-icons.mjs")).href
);
const iconNames = new Set([
  ...Object.values(titleMenuIcons),
  ...Object.values(nativeExtraIcons),
]);
const icons = {};
for (const name of iconNames) {
  const variants = {};
  for (const [theme, color] of [
    ["dark", "#cccccc"],
    ["light", "#383838"],
  ]) {
    const svg = workspaceIcons[name]
      .replace("<svg ", '<svg xmlns="http://www.w3.org/2000/svg" ')
      .replaceAll("currentColor", color);
    variants[theme] = [16, 32].map((size) =>
      execFileSync(
        "rsvg-convert",
        ["--width", String(size), "--height", String(size), "--format", "png"],
        { input: svg },
      ).toString("base64"),
    );
  }
  icons[name] = variants;
}

const appDir = path.join(resourcesDir, "app");
fs.mkdirSync(appDir, { recursive: true });
fs.writeFileSync(path.join(appDir, "menu-icons.json"), `${JSON.stringify(icons)}\n`);
