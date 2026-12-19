{
  lib,
  fetchFromGitHub,
  buildNpmPackage,
  nodejs,
}:
buildNpmPackage (finalAttrs: {
  pname = "mercury-parser";
  version = "3.1.2";
  __structuredAttrs = true;
  src = fetchFromGitHub {
    owner = "jocmp";
    repo = "mercury-parser";
    tag = "v${finalAttrs.version}";
    hash = "sha256-yE/odH1Q0TmiWe0VwcizCxuJuuYard9PEGXQp/5gRpY=";
  };
  makeCacheWritable = true;
  npmDepsHash = "sha256-/nFa2ohkfBrze5spT1OFYlgjJN5XJSDOufTGMlCe5aQ=";
  doInstallCheck = true;
  nativeInstallCheckInputs = [ nodejs ];
  installCheckPhase = ''
    runHook preInstallCheck
    "$out/bin/mercury-parser" --help | grep -F 'mercury-parser url-to-parse'
    # The CLI has no working version flag. Check the installed package and
    # load its public API from outside the build directory.
    cd "$TMPDIR"
    NODE_PATH="$out/lib/node_modules" node <<'JS'
    const assert = require("node:assert/strict");
    assert.equal(require("@jocmp/mercury-parser/package.json").version, "${finalAttrs.version}");
    assert.equal(typeof require("@jocmp/mercury-parser").parse, "function");
    JS
    runHook postInstallCheck
  '';
  meta = {
    description = "Extract article content and metadata from web pages";
    homepage = "https://github.com/jocmp/mercury-parser";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.pirate ];
    mainProgram = "mercury-parser";
  };
})
