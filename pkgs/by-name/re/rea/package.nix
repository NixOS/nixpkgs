{
  lib,
  stdenv,
  buildNpmPackage,
  callPackage,
  fetchFromGitHub,
  nodejs_24,
  procps,
  versionCheckHook,
}:

let
  # Other Node platforms can still run REA's provider-independent commands.
  withNativePty = builtins.elem stdenv.hostPlatform.system [
    "aarch64-darwin"
    "aarch64-linux"
    "x86_64-darwin"
    "x86_64-linux"
  ];
  nodePty = callPackage ./node-pty.nix { };
in
buildNpmPackage (finalAttrs: {
  pname = "rea";
  version = "7.1.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "morluto";
    repo = "rea";
    tag = "rea-agents-${finalAttrs.version}";
    hash = "sha256-z2vRwBQ5mYwGiCGNWqPXWOKd2KtoQuRBqfk5CVEopaU=";
  };

  nodejs = nodejs_24;
  npmDepsHash = "sha256-j/9FPLiyrpq2ztrVIsyx3rjGds2c/hygSYfLvmSiyoY=";

  # Frida's install script downloads a native binding. Preserve the locked
  # platform dependencies used by PTY capture and XZ decoding.
  npmFlags = [ "--ignore-scripts" ];

  # Remove this backport once the release supports packaged Swift helpers.
  patches = lib.optional stdenv.hostPlatform.isDarwin ./prebuilt-darwin-helpers.patch;

  postPatch = ''
    substituteInPlace scripts/run-typescript.mjs \
      --replace-fail '? "tsrs"' '? "typescript"'
  ''
  + lib.optionalString stdenv.hostPlatform.isLinux ''
    # Setup registers Node and the REA script directly. Resolve ps for both entry points.
    substituteInPlace src/process/systemPs.ts \
      --replace-fail '  "/run/current-system/sw/bin/ps",' \
      '  "/run/current-system/sw/bin/ps",
        "${lib.getExe' procps "ps"}",'
  '';

  npmBuildScript = "compile";

  postBuild = ''
    npm run artifacts:skills
    node scripts/generate-skill-metadata.mjs --check
  '';

  outputs = [
    "out"
    "skills"
  ];

  # A skills-only install is documentation and has no runtime closure.
  outputChecks.skills.allowedReferences = [ ];

  postInstall = ''
    packageRoot="$out/lib/node_modules/rea-agents"

    rm -rf "$packageRoot/node_modules/frida"

    mkdir -p "$skills/share/skills/rea"
    mv "$packageRoot/skills/reverse-engineer-anything" "$skills/share/skills/rea/"
    rmdir "$packageRoot/skills"
    ln -s "$skills/share/skills/rea" "$packageRoot/skills"
    install -Dm644 LICENSE "$skills/share/licenses/rea/LICENSE"
  ''
  + lib.optionalString withNativePty (
    let
      platformPty = "@lydell/node-pty-${stdenv.hostPlatform.node.platform}-${stdenv.hostPlatform.node.arch}";
    in
    ''
      ptyRoot="$packageRoot/node_modules/${platformPty}"
      node -e '
        const [modules, platform, version] = process.argv.slice(1);
        for (const name of ["@lydell/node-pty", platform]) {
          const manifest = require(modules + "/" + name + "/package.json");
          if (manifest.version !== version)
            throw new Error(name + " version differs from the source-built PTY");
        }
      ' "$packageRoot/node_modules" "${platformPty}" "${nodePty.version}"

      install -m755 ${nodePty}/pty.node "$ptyRoot/pty.node"
      install -Dm644 ${nodePty}/share/licenses/node-pty/LICENSE \
        "$out/share/licenses/node-pty/LICENSE"
      install -Dm644 ${nodePty}/share/licenses/node-addon-api/LICENSE.md \
        "$out/share/licenses/node-addon-api/LICENSE.md"
    ''
    + lib.optionalString stdenv.hostPlatform.isDarwin ''
      install -m755 ${nodePty}/spawn-helper "$ptyRoot/spawn-helper"
    ''
  )
  + lib.optionalString stdenv.hostPlatform.isDarwin (
    let
      helpers = callPackage ./darwin-helpers.nix { inherit (finalAttrs) src version; };
    in
    ''
      install -m755 ${helpers}/bin/rea-process-token-reader "$packageRoot/bridge/process/"
      install -m755 ${helpers}/bin/rea-native-ui "$packageRoot/bridge/native/"
    ''
  );

  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "--version";
  doInstallCheck = stdenv.buildPlatform.canExecute stdenv.hostPlatform;

  passthru.tests = lib.optionalAttrs withNativePty {
    smoke = callPackage ./smoke-test.nix { rea = finalAttrs.finalPackage; };
  };

  meta = {
    description = "Reverse engineer anything from the terminal or agent with one CLI and MCP server";
    homepage = "https://github.com/morluto/rea";
    changelog = "https://github.com/morluto/rea/releases/tag/rea-agents-${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ johnrtitor ];
    mainProgram = "rea";
    outputsToInstall = [ "out" ];
    sourceProvenance = with lib.sourceTypes; [
      fromSource
      binaryBytecode # EVMole and other locked WASM assets.
      binaryNativeCode # The locked @napi-rs/lzma platform binding.
    ];
  };
})
