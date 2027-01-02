#!/usr/bin/env nix-shell
/*
#!nix-shell -i node -p cacert coreutils git nix nix-prefetch-git nodejs
*/
import { execFile, execFileSync } from "node:child_process";
import {
  mkdirSync,
  mkdtempSync,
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
  hash: string;
  sparseCheckout: string[];
}

interface Sources {
  version: string;
  revision: string;
  sourceHash: string;
  cargoHash: string;
  bootstrapVersion: string;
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

async function readBuildPins(source: string) {
  const build = join(source, "scripts/build");
  // config.ts and deps/webkit.ts import each other. Evaluate config first.
  await import(join(build, "config.ts"));
  const { pins } = await import(join(build, "ci-images/spec.ts"));
  const { allDeps } = await import(join(build, "deps/index.ts"));
  const { WEBKIT_VERSION } = await import(join(build, "deps/webkit.ts"));
  const { githubArchiveUrl } = await import(join(build, "download.ts"));

  const archives: Archive[] = [];
  const config = {
    cwd: source,
    cacheDir: source,
    nodejsVersion: pins.nodejs.version,
  };
  for (const dep of allDeps) {
    if (dep.name === "WebKit") continue;
    const src = dep.source(config);
    if (src.kind === "github-archive") {
      archives.push({
        name: dep.name,
        url: githubArchiveUrl(src.repo, src.commit),
      });
    } else if (src.kind === "prebuilt") {
      archives.push({ name: dep.name, url: src.url });
    } else if (src.kind !== "in-tree") {
      throw new Error(`Unexpected source for ${dep.name}: ${src.kind}`);
    }
  }

  return {
    archives,
    bootstrapVersion: pins.bun.version,
    webkitRev: capture(
      /^autobuild-([a-f0-9]{40})$/,
      WEBKIT_VERSION,
      "WEBKIT_VERSION",
    ),
  };
}

function updateWebKitPin(
  rev: string,
  current: WebKitPin,
  force: boolean,
): WebKitPin {
  if (rev === current.rev && !force) return current;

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

  if (typeof result.hash !== "string") {
    throw new Error("nix-prefetch-git returned no WebKit hash");
  }
  return { rev, hash: result.hash, sparseCheckout: current.sparseCheckout };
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

  const args = [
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
  ];
  try {
    execFileSync("nix-build", args, {
      cwd: nixpkgsRoot,
      encoding: "utf8",
      stdio: "pipe",
      maxBuffer: 16 * 1024 * 1024,
    });
  } catch (error) {
    // Only the expected fixed-output hash mismatch supplies a new hash.
    if (
      error instanceof Error &&
      "status" in error &&
      typeof error.status === "number" &&
      "stderr" in error &&
      typeof error.stderr === "string"
    ) {
      const mismatch =
        /specified:\s+(\S+)\s+got:\s+(sha256-[A-Za-z0-9+/]{43}=)/.exec(
          error.stderr,
        );
      if (mismatch?.[1] === fakeHash && mismatch[2]) return mismatch[2];
    }
    throw error;
  }
  throw new Error("Cargo vendor build unexpectedly succeeded with a fake hash");
}

function buildBootstrap(
  version: string,
  assets: Record<string, BootstrapPin>,
): string {
  return run("nix-build", [
    "--no-out-link",
    "--argstr",
    "bootstrapVersion",
    version,
    "--argstr",
    "assetsJson",
    JSON.stringify(assets),
    "-E",
    `{ bootstrapVersion, assetsJson }:
      (import ./. {}).callPackage ./pkgs/by-name/bu/bun-unwrapped/bootstrap.nix {
        inherit bootstrapVersion;
        bootstrapAssets = builtins.fromJSON assetsJson;
      }`,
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
          "packages/bun-types/node_modules",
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
    `${bunRepo}/archive/refs/tags/bun-v${version}.tar.gz`,
    true,
  );
  const { archives, bootstrapVersion, webkitRev } = await readBuildPins(source);
  const cachedDownloads = new Map(
    current.downloads.map((item) => [item.url, item.hash]),
  );
  const downloads = await mapConcurrent(archives, 4, async (archive) => {
    const cachedHash = values.force
      ? undefined
      : cachedDownloads.get(archive.url);
    const hash = cachedHash ?? (await prefetch(archive.url)).hash;
    return { ...archive, hash };
  });
  const bootstrapAssets: Record<string, BootstrapPin> = Object.fromEntries(
    await mapConcurrent(
      Object.entries(bootstrapNames),
      4,
      async ([platform, name]) => {
        const cached = current.bootstrapAssets[platform];
        if (
          !values.force &&
          current.bootstrapVersion === bootstrapVersion &&
          cached?.name === name
        ) {
          return [platform, cached] as const;
        }
        const { hash } = await prefetch(bootstrapUrl(bootstrapVersion, name));
        return [platform, { name, hash }] as const;
      },
    ),
  );
  const webkit = updateWebKitPin(webkitRev, current.webkit, values.force);
  const cargoHash = computeCargoHash(version, source);
  const bootstrapDir = buildBootstrap(bootstrapVersion, bootstrapAssets);
  const nodeModulesHashes = computeNodeModulesHashes(source, bootstrapDir);

  const updated: Sources = {
    version,
    revision,
    sourceHash,
    cargoHash,
    bootstrapVersion,
    bootstrapAssets,
    nodeModulesHashes,
    downloads,
    webkit,
  };
  writeFileSync(sourcesFile, `${JSON.stringify(updated, null, 2)}\n`);
  console.log(`Updated ${sourcesFile}`);
}

try {
  await main();
} catch (error) {
  // Forward child diagnostics without Node's "Command failed" wrapper.
  if (
    !(error instanceof Error) ||
    !("stdout" in error) ||
    !("stderr" in error)
  ) {
    throw error;
  }
  const status =
    "status" in error ? error.status : "code" in error ? error.code : undefined;
  const signal = "signal" in error ? error.signal : undefined;
  if (typeof status !== "number" && typeof signal !== "string") throw error;
  if (typeof error.stdout === "string") process.stdout.write(error.stdout);
  if (typeof error.stderr === "string") process.stderr.write(error.stderr);
  if (typeof status === "number") process.exitCode = status;
  else if (typeof signal === "string") process.kill(process.pid, signal);
}
