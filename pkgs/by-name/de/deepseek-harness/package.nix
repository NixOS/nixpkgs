{
  lib,
  stdenv,
  autoPatchelfHook,
  bashInteractive,
  bubblewrap,
  callPackage,
  fetchFromGitHub,
  fetchPnpmDeps,
  gnugrep,
  makeBinaryWrapper,
  nodejs_24,
  pnpm_11,
  pnpmBuildHook,
  pnpmConfigHook,
  ripgrep,
  writeShellScript,
  xdg-user-dirs,
  xdg-utils,
  zlib,
  nix-update-script,
}:

let
  inherit (stdenv.hostPlatform.node) platform arch;
  hostPlatformId = "${platform}-${arch}";

  runtimePath = lib.makeBinPath (
    [ pnpm_11 ] ++ lib.optionals stdenv.hostPlatform.isLinux [ bubblewrap ]
  );

  # Minimal desktops may not initialize user-dirs.dirs. Respect existing
  # configurations, including an explicitly disabled Documents directory.
  # Remove this helper and the workspace controller patch once upstream
  # resolves https://github.com/deepseek-ai/deepseek-harness/discussions/16218
  documentsDirectory = writeShellScript "dsh-documents-directory" ''
    config="''${XDG_CONFIG_HOME:-$HOME/.config}/user-dirs.dirs"
    # xdg-user-dir returns HOME for both missing and disabled entries.
    if [[ -f "$config" ]] && ${lib.getExe gnugrep} -Eq '^[[:blank:]]*XDG_DOCUMENTS_DIR[[:blank:]]*=' "$config"; then
      directory="$(${lib.getExe' xdg-user-dirs "xdg-user-dir"} DOCUMENTS)" || exit 1
      # A disabled directory resolves to $HOME/ with a trailing slash, which
      # defeats the controller's string comparison. Report it as unavailable.
      if [[ "$directory" -ef "$HOME" ]]; then
        exit 0
      fi
    else
      directory="$HOME/Documents"
    fi
    printf '%s\n' "$directory"
  '';
in
stdenv.mkDerivation (finalAttrs: {
  pname = "deepseek-harness";
  version = "0.4.1-alpha.2";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "deepseek-ai";
    repo = "deepseek-harness";
    tag = "dsh-v${finalAttrs.version}";
    hash = "sha256-VuXfn5coB0vSNC71dRz7khBg7muJTR/ka9lNhyYYcE0=";

    # Capture the commit hash at fetch time to avoid git build dependency
    leaveDotGit = true;
    postFetch = ''
      cd $out
      git rev-parse HEAD > .git-commit
      rm -rf .git
    '';
  };

  # The HMR patch uses Node's internal/test/binding API, which may change or
  # disappear without notice. After each Node.js upgrade, rerun
  # deepseek-harness.tests.hmr to verify package manifest cache invalidation.
  postPatch = ''
    # internalModules() calls node-addon-require-builtin unconditionally, but its
    # binary scan does not recognize toolchain-built Node (Unsupported/no-getter),
    # breaking every `dsh --profile …` boot. The wrapper below always passes
    # --expose-internals, so plain require() works directly.
    substituteInPlace packages/boot/app-boot/src/profile-resolution/resolver.ts \
      --replace-fail "const addon = require('node-addon-require-builtin') as { requireBuiltin(moduleId: string): unknown }" \
        "const addon = { requireBuiltin: (moduleId: string): unknown => require(moduleId) }"

    # Node 24 keeps bootstrap/realm private even with --expose-internals.
    # HMR needs its modules binding to invalidate cached package manifests.
    substituteInPlace packages/boot/hmr/src/package-manifest.ts \
      --replace-fail "requireInternal('internal/bootstrap/realm')" \
        "requireInternal('internal/test/binding')"

    # The persistent PTY shell fails to start on NixOS because it defaults to /bin/bash.
    # Remove when https://github.com/deepseek-ai/deepseek-harness/discussions/1913 is solved.
    substituteInPlace packages/terminal/terminal-bash/src/config.ts \
      --replace-fail "export const DEFAULT_BASH_SHELL = '/bin/bash'" \
        "export const DEFAULT_BASH_SHELL = '${lib.getExe bashInteractive}'"

    # Use nixpkgs ripgrep instead of the bundled prebuilt binary from @vscode/ripgrep.
    substituteInPlace packages/util/ripgrep/src/index.ts \
      --replace-fail "const dependency = (await import('@vscode/ripgrep')).rgPath" \
        "const dependency = '${lib.getExe ripgrep}'"
  ''
  + lib.optionalString stdenv.hostPlatform.isLinux ''
    # Ensure default workspace resolution works on minimal Linux installs without user-dirs.dirs.
    substituteInPlace packages/api/workspace-controller/src/default-directory.ts \
      --replace-fail "run('xdg-user-dir', ['DOCUMENTS']" \
        "run('${documentsDirectory}', []"
  '';

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) pname version src;
    pnpm = pnpm_11;
    fetcherVersion = 4;
    hash = "sha256-Y5a8Ya1jj5RNGGzD60rYfq9Hi3QBUCwrKDf1uRhhqEI=";
  };

  nativeBuildInputs = [
    autoPatchelfHook
    nodejs_24
    pnpmConfigHook
    pnpmBuildHook
    pnpm_11
    makeBinaryWrapper
  ];

  buildInputs = [
    stdenv.cc.cc.lib
    zlib
  ];

  pnpmBuildScript = "build:official";
  # Emit all runtime artifacts and stage CLI docs while skipping test/script aggregate typechecks.
  pnpmBuildFlags = [
    "--scope"
    "artifacts"
  ];

  # tsrs (used by `build`) ships an FHS-linked native binary that cannot
  # execute in the Nix sandbox. Select the pure-JS TypeScript compiler instead.
  preBuild = ''
    export DSH_TYPESCRIPT_COMPILER=typescript6
    export DSH_CLIENT_COMMIT_HASH=$(cat $src/.git-commit)
    if (( NIX_BUILD_CORES > 0 )); then
      export DSH_GATE_CONCURRENCY=$NIX_BUILD_CORES
    fi
  '';

  # `build:official` passes `--host-addon-only` to native/system/scripts/build.ts,
  # which builds flock (system.node) but skips the Linux Landlock sandbox launcher.
  postBuild = lib.optionalString stdenv.hostPlatform.isLinux ''
    mkdir -p "native/system/packages/${hostPlatformId}/bin"
    "$CC" -std=c11 -Os -Wall -Wextra -Werror \
      -o "native/system/packages/${hostPlatformId}/bin/landlock-run" \
      native/system/packages/entry/src/main.c
  '';

  installPhase = ''
    runHook preInstall

    # Reinstall only production dependencies reachable from @deepseek-ai/dsh.
    # Dropping devDependencies and non-CLI apps (desktop, website, benchmarks)
    # avoids shipping build/test toolchains and greatly reduces closure size.
    find . -name node_modules -type d -prune -exec rm -rf {} +
    pnpm install \
      --offline \
      --ignore-scripts \
      --frozen-lockfile \
      --prod \
      --filter=@deepseek-ai/dsh... \
      --config.allow-unused-patches=true

    # The webworker preview uses a fixture from its runtime's test suite.
    find packages vendor apps/cli apps/web -maxdepth 3 -type d -name tests \
      ! -path packages/experimental/webworker-runtime/tests -prune -exec rm -r {} +
    find packages vendor native apps/cli apps/web -name '*.tsbuildinfo' -delete

    mkdir -p "$out/libexec/dsh/apps"
    cp -a package.json pnpm-workspace.yaml node_modules native packages vendor "$out/libexec/dsh/"
    cp -a apps/cli apps/web "$out/libexec/dsh/apps/"
    find "$out/libexec/dsh" -xtype l -delete

    # Drop foreign-platform prebuilds and unused prebuilt binaries so autoPatchelfHook
    # only inspects host-native ELF files.
    shopt -s nullglob
    for prebuilds in "$out/libexec/dsh/node_modules/.pnpm/node-pty@"*/node_modules/node-pty/prebuilds; do
      find "$prebuilds" -mindepth 1 -maxdepth 1 ! -name "${hostPlatformId}" -exec rm -rf {} +
    done
    rm -rf "$out/libexec/dsh/node_modules/.pnpm/@koromix+koffi-"*/node_modules/@koromix/koffi-*/musl_*
    rm -f "$out/libexec/dsh/node_modules/.pnpm/@vscode+ripgrep-"*/node_modules/@vscode/ripgrep-*/bin/rg

    # Mirror hoisted packages to the root node_modules so the loader's bare import()
    # and transitive workspace imports (e.g. zod from generated typert.host.js) resolve.
    for entry in "$out/libexec/dsh/node_modules/.pnpm/node_modules/"*; do
      name=$(basename "$entry")
      if [[ "$name" == @* ]]; then
        mkdir -p "$out/libexec/dsh/node_modules/$name"
        for pkg in "$entry/"*; do
          pkg_name=$(basename "$pkg")
          # -n: do not dereference an existing symlink-to-dir
          ln -sfn "../.pnpm/node_modules/$name/$pkg_name" \
            "$out/libexec/dsh/node_modules/$name/$pkg_name"
        done
      elif [[ ! -e "$out/libexec/dsh/node_modules/$name" ]]; then
        ln -sfn ".pnpm/node_modules/$name" \
          "$out/libexec/dsh/node_modules/$name"
      fi
    done

    # --expose-internals is required by the HMR service and the loader's internal module loader
    makeBinaryWrapper ${nodejs_24}/bin/node $out/bin/dsh \
      --prefix PATH : ${runtimePath} \
      ${lib.optionalString stdenv.hostPlatform.isLinux "--suffix PATH : ${lib.makeBinPath [ xdg-utils ]}"} \
      --add-flags "--expose-internals --disable-warning=internal/test/binding $out/libexec/dsh/apps/cli/lib/bin.js"

    runHook postInstall
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    export HOME=$TMPDIR
    $out/bin/dsh --version
  '';

  passthru = {
    updateScript = nix-update-script {
      # TODO: Drop after 1.0
      extraArgs = [
        "--version"
        "unstable"
      ];
    };
    tests = callPackage ./tests.nix {
      deepseek-harness = finalAttrs.finalPackage;
      inherit nodejs_24;
    };
  };

  meta = {
    description = "AI agent harness with a plugin-based architecture";
    longDescription = ''
      DeepSeek Harness (dsh) is a self-hosted AI agent harness built around a
      plugin architecture — "Everything is a Plugin". It ships a CLI and a web
      UI and is extended through workspace plugins.
    '';
    homepage = "https://github.com/deepseek-ai/deepseek-harness";
    changelog = "https://github.com/deepseek-ai/deepseek-harness/releases/tag/dsh-v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "dsh";
    platforms = [
      "aarch64-linux"
      "x86_64-linux"
    ];
    maintainers = with lib.maintainers; [
      Dietr1ch
      Sha1rholder
      tlvince
    ];
  };
})
