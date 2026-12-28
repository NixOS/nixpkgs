{
  lib,
  stdenv,
  buildNpmPackage,
  callPackage,
  fetchFromGitHub,
  installAgentSkills,
  installShellFiles,
  nix-update-script,
  nodejs_24,
  procps,
  versionCheckHook,
}:

let
  inherit (stdenv) buildPlatform hostPlatform;

  # REA's Linux PTY capture requires a glibc-linked Node runtime.
  withNativePty =
    hostPlatform.system == "aarch64-darwin"
    || (
      hostPlatform.libc == "glibc"
      && builtins.elem hostPlatform.system [
        "aarch64-linux"
        "x86_64-linux"
      ]
    );
  canExecute = buildPlatform.canExecute hostPlatform;
in
buildNpmPackage (finalAttrs: {
  pname = "rea";
  version = "7.2.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "morluto";
    repo = "rea";
    tag = "rea-agents-${finalAttrs.version}";
    hash = "sha256-nwvTyF9j/Hpo4H+F8xwiWxJoEsqwXTzWeMs17fr4VmU=";
  };

  nodejs = nodejs_24;
  npmDepsHash = "sha256-XxeR0aO5B4ADtqOnBKIIGjxDKYliR6fbGDpkKAUGqTs=";

  # Frida's install script downloads a native binding. Preserve the locked
  # platform dependencies used by PTY capture and XZ decoding.
  npmFlags = [ "--ignore-scripts" ];

  # Rolldown runs on the build platform. Select host binaries when pruning
  # the production dependencies after compilation.
  npmPruneFlags = lib.optionals (buildPlatform != hostPlatform) (
    [
      "--cpu=${hostPlatform.node.arch}"
      "--os=${hostPlatform.node.platform}"
    ]
    ++ lib.optional hostPlatform.isLinux "--libc=${hostPlatform.libc}"
  );

  preBuild = lib.optionalString hostPlatform.isLinux ''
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

  nativeBuildInputs = [ installAgentSkills ] ++ lib.optional canExecute installShellFiles;

  # Install only the generated release skill.
  dontInstallAgentSkills = true;

  postInstall = ''
    packageRoot="$out/lib/node_modules/rea-agents"

    rm -rf "$packageRoot/node_modules/frida"

    installSkill "$packageRoot/skills/reverse-engineer-anything"
    rm -r "$packageRoot/skills/reverse-engineer-anything"
    rmdir "$packageRoot/skills"
    ln -s ../../../share/skills/rea "$packageRoot/skills"
    install -Dm644 LICENSE "$out/share/licenses/rea/LICENSE"
  ''
  + lib.optionalString (buildPlatform != hostPlatform) ''
    # The npm setup hook patches dependency scripts to use the build-time Node.
    patchShebangs --host --update "$packageRoot/node_modules"
  ''
  + lib.optionalString (hostPlatform.isLinux && hostPlatform.libc != "glibc") ''
    # npm's Linux PTY optional dependencies match CPU and OS regardless of libc.
    rm -rf "$packageRoot"/node_modules/@lydell/node-pty-linux-*
  ''
  + lib.optionalString withNativePty (
    let
      platformPty = "@lydell/node-pty-${hostPlatform.node.platform}-${hostPlatform.node.arch}";
      nodePty = callPackage ./node-pty.nix { inherit (finalAttrs) nodejs; };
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
    + lib.optionalString hostPlatform.isDarwin ''
      install -m755 ${nodePty}/spawn-helper "$ptyRoot/spawn-helper"
    ''
  )
  + lib.optionalString hostPlatform.isDarwin (
    let
      helpers = callPackage ./darwin-helpers.nix { inherit (finalAttrs) src version; };
    in
    ''
      install -m755 ${helpers}/bin/rea-process-token-reader "$packageRoot/bridge/process/"
      install -m755 ${helpers}/bin/rea-native-ui "$packageRoot/bridge/native/"
    ''
  )
  + lib.optionalString canExecute ''
    "$out/bin/rea" completions bash > rea.bash
    "$out/bin/rea" completions fish > rea.fish
    "$out/bin/rea" completions zsh > rea.zsh
    installShellCompletion rea.{bash,fish,zsh}
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "--version";
  doInstallCheck = canExecute;

  passthru.tests = lib.optionalAttrs (withNativePty && canExecute) {
    smoke = callPackage ./smoke-test.nix {
      inherit (finalAttrs) nodejs;
      rea = finalAttrs.finalPackage;
    };
  };

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version-regex"
      "^rea-agents-([0-9]+\\.[0-9]+\\.[0-9]+)$"
    ];
  };

  meta = {
    description = "Reverse engineer anything from the terminal or agent with one CLI and MCP server";
    homepage = "https://github.com/morluto/rea";
    changelog = "https://github.com/morluto/rea/releases/tag/rea-agents-${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ johnrtitor ];
    mainProgram = "rea";
    sourceProvenance = with lib.sourceTypes; [
      fromSource
      binaryBytecode # EVMole and other locked WASM assets.
      binaryNativeCode # The locked @napi-rs/lzma platform binding.
    ];
  };
})
