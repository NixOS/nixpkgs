#!/usr/bin/env nix-shell
/*
#!nix-shell -i node -p cacert coreutils git nix nix-prefetch-git nodejs
*/
import { execFile, execFileSync, spawnSync } from "node:child_process";
import {
  mkdirSync,
  mkdtempSync,
  readdirSync,
  readFileSync,
  rmSync,
  writeFileSync,
} from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";
import process from "node:process";
import { parseArgs, promisify } from "node:util";

const execFileAsync = promisify(execFile);

const packageDir = import.meta.dirname;
const nixpkgsRoot = resolve(packageDir, "../../../..");
const sourcesFile = join(packageDir, "sources.json");
const bunRepo = "https://github.com/oven-sh/bun";
const fakeHash = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=";

const bootstrapNames = {
  "aarch64-darwin": "bun-darwin-aarch64",
  "aarch64-linux": "bun-linux-aarch64",
  "aarch64-linux-musl": "bun-linux-aarch64-musl",
  "x86_64-linux": "bun-linux-x64-baseline",
  "x86_64-linux-musl": "bun-linux-x64-musl-baseline",
} as const;

// Linux installs include both libc variants, so one hash covers glibc and musl.
const nodeModulesTargets = {
  "aarch64-darwin": ["darwin", "arm64"],
  "aarch64-linux": ["linux", "arm64"],
  "x86_64-linux": ["linux", "x64"],
} as const;

// Mirrors package.nix and upstream's emitPackageInstall() calls.
const nodeModulesDirs = [
  ".",
  "packages/bun-error",
  "src/node-fallbacks",
] as const;

interface Archive {
  name: string;
  url: string;
}

interface BootstrapPin {
  name: string;
  hash: string;
}

interface WebKitPin {
  rev: string;
  version: string;
  hash: string;
  sparseCheckout: string[];
}

interface Sources {
  version: string;
  revision: string;
  sourceHash: string;
  cargoHash: string;
  bootstrapAssets: Record<string, BootstrapPin>;
  nodeModulesHashes: Record<string, string>;
  downloads: (Archive & { hash: string })[];
  webkit: WebKitPin;
}

interface RunOptions {
  cwd?: string;
  env?: NodeJS.ProcessEnv;
}

function run(
  command: string,
  args: string[],
  options: RunOptions = {},
): string {
  return execFileSync(command, args, {
    cwd: options.cwd ?? nixpkgsRoot,
    env: options.env ?? process.env,
    encoding: "utf8",
    stdio: ["ignore", "pipe", "inherit"],
    maxBuffer: 16 * 1024 * 1024,
  }).trim();
}

function capture(pattern: RegExp, text: string, source: string): string {
  const value = pattern.exec(text)?.[1];
  if (value === undefined) {
    throw new Error(`Cannot parse ${source}: ${pattern}`);
  }
  return value;
}

async function prefetch(
  url: string,
  unpack = false,
): Promise<{ hash: string; storePath: string }> {
  const args = [
    "--extra-experimental-features",
    "nix-command",
    "store",
    "prefetch-file",
    "--json",
  ];
  if (unpack) args.push("--unpack");
  const { stdout } = await execFileAsync("nix", [...args, url], {
    cwd: nixpkgsRoot,
    encoding: "utf8",
    maxBuffer: 16 * 1024 * 1024,
  });
  const result = JSON.parse(stdout.trim()) as Record<string, unknown>;
  if (typeof result.hash !== "string" || typeof result.storePath !== "string") {
    throw new Error(`Invalid prefetch result for ${url}`);
  }
  return { hash: result.hash, storePath: result.storePath };
}

async function mapConcurrent<T, R>(
  items: readonly T[],
  limit: number,
  fn: (item: T) => Promise<R>,
): Promise<R[]> {
  const results: R[] = [];
  let next = 0;

  async function worker(): Promise<void> {
    while (next < items.length) {
      const index = next++;
      const item = items[index];
      if (item !== undefined) {
        results[index] = await fn(item);
      }
    }
  }

  const count = Math.min(limit, items.length);
  await Promise.all(Array.from({ length: count }, worker));
  return results;
}

function bootstrapUrl(version: string, name: string): string {
  return `${bunRepo}/releases/download/bun-v${version}/${name}.zip`;
}

function fetchStableReleases(): Map<string, string> {
  const tags = run("git", [
    "ls-remote",
    "--tags",
    "--refs",
    bunRepo,
    "refs/tags/bun-v*",
  ]);
  const releases = new Map<string, string>();
  for (const [, revision, version] of tags.matchAll(
    /^([a-f0-9]+)\trefs\/tags\/bun-v(\d+\.\d+\.\d+)$/gm,
  )) {
    if (revision && version) releases.set(version, revision);
  }
  return releases;
}

function resolveConstant(
  text: string,
  expression: string,
  source: string,
): string {
  const value = expression.trim();
  if (value.startsWith('"')) {
    const literal: unknown = JSON.parse(value);
    if (typeof literal === "string") return literal;
  }
  if (!/^\w+$/.test(value)) {
    throw new Error(`Invalid constant in ${source}: ${value}`);
  }
  return capture(
    new RegExp(`\\bconst\\s+${value}(?:\\s*:[^=]+)?\\s*=\\s*"([^"]+)"`),
    text,
    source,
  );
}

function readNodejsHeadersArchive(source: string): Archive {
  const headersFile = join(source, "scripts/build/deps/nodejs-headers.ts");
  const text = readFileSync(headersFile, "utf8");
  const versionExpr = capture(
    /export const NODEJS_VERSION = ([^;]+);/,
    text,
    headersFile,
  ).trim();

  let nodeVersion: string;
  if (versionExpr === "pins.nodejs.version") {
    const ciPins = join(source, "scripts/build/ci-images/spec.ts");
    nodeVersion = capture(
      /nodejs:\s*\{\s*version:\s*"([^"]+)"/,
      readFileSync(ciPins, "utf8"),
      ciPins,
    );
  } else {
    nodeVersion = resolveConstant(text, versionExpr, headersFile);
  }

  return {
    name: "nodejs-headers",
    url: `https://nodejs.org/dist/v${nodeVersion}/node-v${nodeVersion}-headers.tar.gz`,
  };
}

function readSourceArchives(source: string): Archive[] {
  const depsDir = join(source, "scripts/build/deps");
  const archives = new Map<string, Archive>();

  for (const file of readdirSync(depsDir)) {
    if (!file.endsWith(".ts")) continue;
    const path = join(depsDir, file);
    const text = readFileSync(path, "utf8");
    if (
      !text.includes('kind: "github-archive"') ||
      /enabled:\s*cfg\s*=>\s*cfg\.windows\b/.test(text)
    ) {
      continue;
    }

    const symbol = capture(/export const (\w+): Dependency/, text, path);
    const name = capture(/name:\s*"([^"]+)"/, text, path);
    const repo = capture(/repo:\s*"([^"]+)"/, text, path);
    const rev = resolveConstant(
      text,
      capture(/commit:\s*([^,\n]+)/, text, path),
      path,
    );
    archives.set(symbol, {
      name,
      url: `https://github.com/${repo}/archive/${rev}.tar.gz`,
    });
  }

  const indexFile = join(depsDir, "index.ts");
  const allDepsBlock = capture(
    /export const allDeps:[^=]+?=\s*\[(.*?)\];/s,
    readFileSync(indexFile, "utf8"),
    indexFile,
  );

  const downloads: Archive[] = [];
  for (const [, symbol] of allDepsBlock
    .replace(/\/\/[^\n]*/g, "")
    .matchAll(/^\s*(\w+)\s*,/gm)) {
    const archive = symbol ? archives.get(symbol) : undefined;
    if (archive) downloads.push(archive);
  }
  downloads.push(readNodejsHeadersArchive(source));
  return downloads;
}

function updateWebKitPin(
  source: string,
  current: WebKitPin,
  force: boolean,
): WebKitPin {
  const webkitFile = join(source, "scripts/build/deps/webkit.ts");
  const rev = capture(
    /export const WEBKIT_VERSION = "([^"]+)";/,
    readFileSync(webkitFile, "utf8"),
    webkitFile,
  );
  if (rev === current.rev && current.version && !force) return current;

  const result = JSON.parse(
    run("nix-prefetch-git", [
      "--quiet",
      "--url",
      "https://github.com/oven-sh/WebKit.git",
      "--rev",
      rev,
      "--name",
      "bun-webkit-source",
      "--sparse-checkout",
      current.sparseCheckout.join("\n"),
    ]),
  ) as Record<string, unknown>;

  const hash = result.hash ?? result.sha256;
  if (typeof result.date !== "string" || typeof hash !== "string") {
    throw new Error("nix-prefetch-git returned incomplete WebKit metadata");
  }

  const day = capture(/^(\d{4}-\d{2}-\d{2})T/, result.date, "WebKit date");
  return {
    rev,
    version: `0-unstable-${day}`,
    hash,
    sparseCheckout: current.sparseCheckout,
  };
}

function computeCargoHash(version: string, source: string): string {
  const expr = `{ version, source, fakeHash }:
let
  pkgs = import ./. { };
in
pkgs.rustPlatform.fetchCargoVendor {
  pname = "bun-cargo-deps";
  inherit version;
  src = builtins.storePath source;
  hash = fakeHash;
}`;

  const result = spawnSync(
    "nix-build",
    [
      "--no-out-link",
      "--argstr",
      "version",
      version,
      "--argstr",
      "source",
      source,
      "--argstr",
      "fakeHash",
      fakeHash,
      "-E",
      expr,
    ],
    {
      cwd: nixpkgsRoot,
      encoding: "utf8",
      maxBuffer: 16 * 1024 * 1024,
    },
  );
  if (result.error) throw result.error;

  const hash = /got:\s+(sha256-[A-Za-z0-9+/=]+)/.exec(result.stderr)?.[1];
  if (!hash) {
    throw new Error(
      `Cannot determine Cargo vendor hash:\n${result.stdout}${result.stderr}`,
    );
  }
  return hash;
}

function buildBootstrap(
  version: string,
  assets: Record<string, BootstrapPin>,
): string {
  const expr = `{ version, bunRepo, assetsJson }:
let
  pkgs = import ./. { };
  inherit (pkgs.stdenv) buildPlatform;
  platformKey =
    buildPlatform.system
    + pkgs.lib.optionalString buildPlatform.isMusl "-musl";
  assets = builtins.fromJSON assetsJson;
  asset =
    assets.\${platformKey}
      or (throw "Unsupported Bun bootstrap platform: \${platformKey}");
in
pkgs.stdenvNoCC.mkDerivation {
  pname = "bun-update-bootstrap";
  inherit version;
  src = pkgs.fetchurl {
    url = "\${bunRepo}/releases/download/bun-v\${version}/\${asset.name}.zip";
    inherit (asset) hash;
  };
  sourceRoot = asset.name;
  nativeBuildInputs =
    [ pkgs.unzip ]
    ++ pkgs.lib.optional buildPlatform.isLinux pkgs.patchelf
    ++ pkgs.lib.optionals buildPlatform.isDarwin [
      pkgs.cctools
      pkgs.rcodesign
    ];
  buildInputs = pkgs.lib.optional buildPlatform.isDarwin pkgs.darwin.ICU;
  dontConfigure = true;
  dontBuild = true;
  installPhase = ''
    runHook preInstall
    install -Dm755 bun "$out/bin/bun"
    runHook postInstall
  '';
  postFixup =
    pkgs.lib.optionalString buildPlatform.isLinux ''
      if patchelf --print-interpreter "$out/bin/bun" >/dev/null 2>&1; then
        patchelf --set-interpreter '\${pkgs.stdenv.cc.bintools.dynamicLinker}' "$out/bin/bun"
      fi
    ''
    + pkgs.lib.optionalString buildPlatform.isDarwin ''
      '\${pkgs.lib.getExe' pkgs.cctools "\${pkgs.cctools.targetPrefix}install_name_tool"}' \\
        "$out/bin/bun" \\
        -change /usr/lib/libicucore.A.dylib \\
        '\${pkgs.lib.getLib pkgs.darwin.ICU}/lib/libicucore.A.dylib'
      '\${pkgs.lib.getExe pkgs.rcodesign}' sign \\
        --code-signature-flags linker-signed \\
        "$out/bin/bun"
    '';
  meta.sourceProvenance = [ pkgs.lib.sourceTypes.binaryNativeCode ];
}`;

  return run("nix-build", [
    "--no-out-link",
    "--argstr",
    "version",
    version,
    "--argstr",
    "bunRepo",
    bunRepo,
    "--argstr",
    "assetsJson",
    JSON.stringify(assets),
    "-E",
    expr,
  ]);
}

function computeNodeModulesHashes(
  source: string,
  bootstrapDir: string,
): Record<string, string> {
  const tmp = mkdtempSync(join(tmpdir(), "bun-update-"));
  const hashes: Record<string, string> = {};

  try {
    const bunBin = join(bootstrapDir, "bin/bun");
    for (const [platform, [os, cpu]] of Object.entries(nodeModulesTargets)) {
      const checkout = join(tmp, platform);
      const home = join(tmp, `home-${platform}`);
      const cache = join(tmp, `cache-${platform}`);
      const result = join(tmp, `node-modules-${platform}`);

      run("cp", ["-R", "--reflink=auto", source, checkout]);
      run("chmod", ["-R", "u+w", checkout]);
      mkdirSync(home);
      mkdirSync(cache);
      mkdirSync(result);

      const env = { ...process.env, HOME: home, BUN_INSTALL_CACHE_DIR: cache };
      console.log(`Installing Node modules for ${platform}`);
      for (const dir of nodeModulesDirs) {
        run(
          bunBin,
          ["install", "--frozen-lockfile", `--os=${os}`, `--cpu=${cpu}`],
          { cwd: join(checkout, dir), env },
        );
      }

      run(
        "cp",
        [
          "-R",
          "--parents",
          ...nodeModulesDirs.map((dir) => join(dir, "node_modules")),
          result,
        ],
        { cwd: checkout },
      );
      hashes[platform] = run("nix", [
        "--extra-experimental-features",
        "nix-command",
        "hash",
        "path",
        result,
      ]);
    }
    return hashes;
  } finally {
    rmSync(tmp, { recursive: true, force: true });
  }
}

async function main(): Promise<void> {
  const { values } = parseArgs({
    options: {
      version: { type: "string" },
      force: { type: "boolean", default: false },
      help: { type: "boolean", short: "h", default: false },
    },
  });
  if (values.help) {
    console.log(
      "Usage: update.mts [--version VERSION] [--force]\n\n--force  Regenerate hashes when the version is unchanged",
    );
    return;
  }

  const current = JSON.parse(readFileSync(sourcesFile, "utf8")) as Sources;
  const releases = fetchStableReleases();
  const version =
    values.version ??
    [...releases.keys()]
      .sort((a, b) => a.localeCompare(b, "en", { numeric: true }))
      .at(-1);
  if (!version) throw new Error("No stable Bun releases found");

  const revision = releases.get(version);
  if (!revision) throw new Error(`Bun release bun-v${version} does not exist`);

  if (version === current.version && !values.force) {
    console.log(`Bun ${version} is already up to date`);
    return;
  }

  console.log(`Updating Bun ${current.version} -> ${version}`);
  const { hash: sourceHash, storePath: source } = await prefetch(
    `${bunRepo}/archive/${revision}.tar.gz`,
    true,
  );
  const cachedDownloads = new Map(
    current.downloads.map((item) => [item.url, item.hash]),
  );
  const downloads = await mapConcurrent(
    readSourceArchives(source),
    4,
    async (archive) => {
      const cachedHash = values.force
        ? undefined
        : cachedDownloads.get(archive.url);
      const hash = cachedHash ?? (await prefetch(archive.url)).hash;
      return { ...archive, hash };
    },
  );
  const bootstrapAssets: Record<string, BootstrapPin> = Object.fromEntries(
    await mapConcurrent(
      Object.entries(bootstrapNames),
      4,
      async ([platform, name]) => {
        const { hash } = await prefetch(bootstrapUrl(version, name));
        return [platform, { name, hash }] as const;
      },
    ),
  );
  const webkit = updateWebKitPin(source, current.webkit, values.force);
  const cargoHash = computeCargoHash(version, source);
  const bootstrapDir = buildBootstrap(version, bootstrapAssets);
  const nodeModulesHashes = computeNodeModulesHashes(source, bootstrapDir);

  const updated: Sources = {
    version,
    revision,
    sourceHash,
    cargoHash,
    bootstrapAssets,
    nodeModulesHashes,
    downloads,
    webkit,
  };
  writeFileSync(sourcesFile, `${JSON.stringify(updated, null, 2)}\n`);
  console.log(`Updated ${sourcesFile}`);
}

await main();
