{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  fetchPnpmDeps,
  pnpmConfigHook,
  pnpm_10,
  nodejs,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "abxbus-js";
  version = "2.5.109";
  __structuredAttrs = true;
  strictDeps = true;
  src = fetchFromGitHub {
    owner = "ArchiveBox";
    repo = "abxbus";
    rev = "ccfcaf55063e6ffbf1ae6a42cc199e85ebe30eca";
    hash = "sha256-FWrXfKqJ6rp9u6HUcWD16vJNSb/6/MYEFuDv9GeLzqA=";
  };
  sourceRoot = "${finalAttrs.src.name}/abxbus-ts";
  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs)
      pname
      version
      src
      sourceRoot
      ;
    pnpm = pnpm_10;
    fetcherVersion = 5;
    hash = "sha256-9coeQGFsyqwX+I/klFCD3pfhcWVqHl7GFnNp+Or4FvU=";
  };
  nativeBuildInputs = [
    nodejs
    pnpm_10
    pnpmConfigHook
  ];
  buildPhase = ''
    runHook preBuild
    pnpm run build
    runHook postBuild
  '';
  installPhase = ''
    runHook preInstall
    # Only the JS runtime belongs on NODE_PATH. Leave build tools and optional transports out.
    rm -rf node_modules
    pnpm install --prod --offline --frozen-lockfile --ignore-scripts
    mkdir -p "$out/lib/node_modules/abxbus"
    cp -r package.json dist node_modules "$out/lib/node_modules/abxbus/"
    runHook postInstall
  '';
  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    cd "$TMPDIR"
    NODE_PATH="$out/lib/node_modules" node <<'JS'
    const assert = require("node:assert/strict");
    assert.equal(typeof require("abxbus").EventBus, "function");
    assert.equal(typeof require("abxbus/retry").retry, "function");
    JS
    runHook postInstallCheck
  '';
  meta = {
    description = "JavaScript event bus for ArchiveBox plugins";
    homepage = "https://github.com/ArchiveBox/abxbus";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.pirate ];
    platforms = nodejs.meta.platforms;
  };
})
