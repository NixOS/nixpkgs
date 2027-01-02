#!/usr/bin/env nix
/*
#!nix shell --ignore-environment --keep-env-var UPDATE_NIX_ATTR_PATH .#cacert .#nodejs .#yq-go --command node
*/
import * as assert from "node:assert/strict";
import * as child_process from "node:child_process";
import * as fsPromises from "node:fs/promises";
import * as path from "node:path";

const __dirname = import.meta.dirname;
const NIXPKGS_ROOT = path.resolve(__dirname, "../../../../..");
const DARWIN_SOURCE_PATH = path.join(__dirname, "../darwin/source.json");
const LINUX_SOURCE_PATH = path.join(__dirname, "../linux/source.json");
const ATTR_PATH = process.env.UPDATE_NIX_ATTR_PATH || "notion-desktop";

const DARWIN_RELEASE_URL =
  "https://desktop-release.notion-static.com/arm64-mac.yml";
const LINUX_RELEASE_URL =
  "https://app.linux-packages.notion.com/flathub/latest.json";

/** @typedef {{
  version: string;
  path: `${string}.zip`;
  sha512: string;
  releaseDate: string;
  files: Array<{ url: string; sha512: string; size: number }>;
}} DarwinRelease */

/** @typedef {{
  version: string;
  url: string;
  sha512: string;
}} DarwinInfo */

/** @typedef {{
  version: string;
  architectures: Record<string, { url: string; sha256: string }>;
}} LinuxRelease */

/** @typedef {{
  attrPath: string;
  oldVersion: string;
  newVersion: string;
  files: string[];
  commitMessage: string;
}} Change */

/**
 * @param {"darwin" | "linux"} platform
 * @param {string} sourcePath
 * @param {string} oldVersion
 * @param {string} newVersion
 * @returns {Change}
 */
function makeChange(platform, sourcePath, oldVersion, newVersion) {
  console.error(`[update] ${platform}: ${oldVersion} -> ${newVersion}`);
  return {
    attrPath: ATTR_PATH,
    oldVersion,
    newVersion,
    files: [path.relative(NIXPKGS_ROOT, sourcePath)],
    commitMessage: `${ATTR_PATH}: (${platform}) ${oldVersion} -> ${newVersion}`,
  };
}

/**
 * @param {string} url
 */
async function fetchBuffer(url) {
  const response = await fetch(url);
  assert.ok(response.ok, `Failed to fetch ${url}: ${response.status}`);
  return Buffer.from(await response.arrayBuffer());
}

/**
 * @param {string} filePath
 * @param {unknown} info
 */
async function writeJson(filePath, info) {
  await fsPromises.writeFile(
    filePath,
    JSON.stringify(info, null, 2) + "\n",
    "utf-8",
  );
}

/**
 * @returns {Promise<DarwinInfo>}
 */
async function getDarwinInfo() {
  /** @type {DarwinRelease} */
  const { version, path, sha512 } = JSON.parse(
    child_process
      .execFileSync("yq", ["eval", "--output-format=json"], {
        input: await fetchBuffer(DARWIN_RELEASE_URL),
      })
      .toString(),
  );
  assert.ok(version, "version is required");
  assert.ok(path, "path is required");
  assert.ok(sha512, "sha512 is required");
  return {
    version,
    url: new URL(path, DARWIN_RELEASE_URL).href,
    sha512,
  };
}

/**
 * @returns {Promise<Change | null>}
 */
async function updateDarwin() {
  /** @type {DarwinInfo} */
  const oldInfo = JSON.parse(
    await fsPromises.readFile(DARWIN_SOURCE_PATH, { encoding: "utf-8" }),
  );
  const info = await getDarwinInfo();
  if (JSON.stringify(oldInfo) === JSON.stringify(info)) {
    console.error(`[update] darwin: no updates found (${info.version})`);
    return null;
  }
  await writeJson(DARWIN_SOURCE_PATH, info);
  return makeChange(
    "darwin",
    DARWIN_SOURCE_PATH,
    oldInfo.version,
    info.version,
  );
}

/**
 * @returns {Promise<LinuxRelease>}
 */
async function getLinuxInfo() {
  /** @type {LinuxRelease} */
  const release = JSON.parse(
    (await fetchBuffer(LINUX_RELEASE_URL)).toString("utf-8"),
  );
  assert.ok(release.version, "version is required");
  assert.ok(release.architectures, "architectures is required");
  for (const [arch, { url, sha256 }] of Object.entries(release.architectures)) {
    assert.ok(url, `url is required for ${arch}`);
    assert.match(sha256, /^[0-9a-f]{64}$/, `Invalid sha256 for ${arch}`);
  }
  return release;
}

/**
 * @returns {Promise<Change | null>}
 */
async function updateLinux() {
  /** @type {LinuxRelease} */
  const oldInfo = JSON.parse(
    await fsPromises.readFile(LINUX_SOURCE_PATH, { encoding: "utf-8" }),
  );
  const info = await getLinuxInfo();
  if (JSON.stringify(oldInfo) === JSON.stringify(info)) {
    console.error(`[update] linux: no updates found (${info.version})`);
    return null;
  }
  await writeJson(LINUX_SOURCE_PATH, info);
  return makeChange("linux", LINUX_SOURCE_PATH, oldInfo.version, info.version);
}

async function main() {
  /** @type {Change[]} */
  const changes = [];
  for (const change of [await updateDarwin(), await updateLinux()]) {
    if (change !== null) {
      changes.push(change);
    }
  }
  console.error("[update] Updating Notion complete");
  console.log(JSON.stringify(changes));
}

main();
