{
  lib,
  fetchFromGitHub,
  buildNpmPackage,
  versionCheckHook,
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
  # The CLI parses --version but omits it from the call to its entry point.
  postPatch = ''
    substituteInPlace cli.js --replace-fail 'addExtractor || x' 'addExtractor || x, version'
  '';
  makeCacheWritable = true;
  npmDepsHash = "sha256-/nFa2ohkfBrze5spT1OFYlgjJN5XJSDOufTGMlCe5aQ=";
  # Keep the npm entry point discoverable via realpath for consumers of the
  # adjacent parser API. The CLI already has a patched Node shebang.
  postInstall = ''
    ln -sfn ../lib/node_modules/@jocmp/mercury-parser/cli.js "$out/bin/mercury-parser"
  '';
  doInstallCheck = true;
  postInstallCheck = ''
    test -f "$(dirname "$(realpath "$out/bin/mercury-parser")")/dist/mercury.js"
  '';
  nativeInstallCheckInputs = [ versionCheckHook ];
  meta = {
    description = "Extract article content and metadata from web pages";
    homepage = "https://github.com/jocmp/mercury-parser";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.pirate ];
    mainProgram = "mercury-parser";
  };
})
