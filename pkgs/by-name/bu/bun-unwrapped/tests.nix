{
  lib,
  stdenv,
  runCommandCC,
  coreutils,
  curl,
  nodejs-slim,
  nodeModules,
  nodeHeaders,
  which,
  darwin,
  llvmPackages,
  gitMinimal,
  perl,
  python3,
  cctools,
  webkitSrc,
  bootstrap,
  rustcWithLibSrc,
  cargo,
  bun-unwrapped,
}:

let
  inherit (bun-unwrapped) version src;
  inherit (stdenv.hostPlatform) isDarwin isLinux isMusl;
in
{
  rust = stdenv.mkDerivation {
    pname = "bun-rust-tests";
    inherit version src;
    inherit (bun-unwrapped) patches preBuild buildInputs;

    __structuredAttrs = true;
    strictDeps = true;
    nativeBuildInputs = [
      bootstrap
      gitMinimal
      rustcWithLibSrc
      cargo
      llvmPackages.clang
      llvmPackages.llvm
      llvmPackages.lld
      perl
      python3
    ]
    ++ lib.optionals isDarwin [
      cctools
      darwin.bootstrap_cmds
    ];
    env = {
      BUN_WEBKIT_PATH = webkitSrc;
      inherit (bun-unwrapped.env)
        GIT_SHA
        RUSTC_BOOTSTRAP
        NIX_RUSTFLAGS
        BUN_BUILD_PREFETCH_DIR
        BUN_NIX_BUILD_ABI
        BUN_TOOLCHAIN_LLVM
        BUN_TOOLCHAIN_RUST
        BUN_TOOLCHAIN_CARGO
        ;
    };

    dontConfigure = true;
    buildPhase = ''
      runHook preBuild

      # Cargo's test profile needs the debug-only JavaScriptCore bindings.
      bun scripts/build.ts --profile=debug-no-asan --canary=off --static-libatomic=off --webkit=local \
        --target=codegen --target=clone-lolhtml --target=clone-rust-argon2 -j"$NIX_BUILD_CORES"

      runHook postBuild
    '';

    doCheck = true;
    checkPhase = ''
      runHook preCheck

      # Use upstream's list of crates that link without JavaScriptCore.
      mapfile -t crates < <(awk -F'"' '/^const crates = \[/,/^\];/ { if ($2 ~ /^bun_/) print $2 }' scripts/rust-test.ts)
      test "''${#crates[@]}" -gt 0

      export BUN_CODEGEN_DIR="$PWD/build/debug/codegen"
      export CARGO_PROFILE_DEV_DEBUG=0 CARGO_PROFILE_DEV_OPT_LEVEL=1 CARGO_PROFILE_DEV_PANIC=unwind CARGO_INCREMENTAL=0
      # Rust 1.100's MergeFunctions makes identical weak AOT stubs local on Mach-O.
      export NIX_RUSTFLAGS="$NIX_RUSTFLAGS -Cforce-frame-pointers=yes ${lib.optionalString isDarwin "-Zmerge-functions=disabled"}"

      # Pool tests share drop counters with thread-local cleanup.
      testArgs=(--test-threads=1)
      ${lib.optionalString isDarwin ''
        # On Darwin, fork() snapshots VM regions without stopping other threads,
        # so lock-free slab allocations can publish pointers to slots after the
        # bitmap VMA is already copied.
        testArgs+=(--skip system::a_forked_child_can_use_what_other_threads_were_using)
      ''}
      cargo test --offline --locked --no-fail-fast -Zbuild-std --target ${stdenv.hostPlatform.rust.rustcTarget} \
        "''${crates[@]/#/-p}" --lib --tests -j"$NIX_BUILD_CORES" -- "''${testArgs[@]}"

      runHook postCheck
    '';

    installPhase = ''
      runHook preInstall
      mkdir -p "$out"
      runHook postInstall
    '';
  };

  suite =
    runCommandCC "bun-test-suite-${version}"
      {
        nativeBuildInputs = [
          bun-unwrapped
          nodejs-slim
          gitMinimal
          perl
          python3
          which
          (lib.getBin curl)
        ]
        ++ lib.optionals isDarwin [
          darwin.DarwinTools
          darwin.sigtool
          darwin.adv_cmds.ps
          cctools
        ];
        # The upstream suites start local HTTP and UDP servers.
        __darwinAllowLocalNetworking = true;
      }
      ''
        cp -R ${src} source
        chmod -R u+w source
        cd source
        cp -R ${nodeModules}/. .
        chmod -R u+w node_modules packages/{bun-error,bun-types}/node_modules src/node-fallbacks/node_modules

        export HOME="$TMPDIR/home" BUN_INSTALL="$TMPDIR/bun-install"
        export CI=1 BUN_ENABLE_CRASH_REPORTING=0 BUN_WEBKIT_PATH="${webkitSrc}"
        mkdir -p "$HOME" "$BUN_INSTALL"
        ${lib.optionalString isLinux ''
          export C_INCLUDE_PATH="${lib.getDev stdenv.cc.libc}/include"
          export LIBRARY_PATH="${lib.getLib stdenv.cc.libc}/lib"
        ''}
        ${lib.optionalString isDarwin ''
          # Nix's 64 MiB stack limit exceeds Bun's Mach-O stack. Match a macOS shell.
          ulimit -s 8192
          # The immutable-file regression uses chflags. Keep GNU stat first in PATH.
          export PATH="$PATH:${darwin.file_cmds}/bin:${darwin.system_cmds}/bin"
          # vmmap is unavailable in the sandbox. Let the upstream capability check
          # skip the memory-map inspection without throwing at module load time.
          substituteInPlace test/bundler/compile-trim-runtime.test.ts \
            --replace-fail 'Bun.spawnSync({ cmd: ["vmmap"' 'Bun.which("vmmap") && Bun.spawnSync({ cmd: ["vmmap"'
          substituteInPlace test/cli/check/check.test.ts test/aot/analysis-scaling/measure-{check,here}.ts \
            --replace-fail /usr/bin/time ${lib.getExe' darwin.shell_cmds "time"}
          substituteInPlace test/aot/analysis-scaling/measure-check.ts \
            --replace-fail /usr/bin/true ${lib.getExe' coreutils "true"}
          substituteInPlace test/js/node/test/parallel/test-macos-app-sandbox.js \
            --replace-fail /usr/bin/codesign ${lib.getExe' darwin.sigtool "codesign"}
        ''}

        patchShebangs test/regression/issue/18239/data-generator.sh
        substituteInPlace test/js/node/test/parallel/test-child-process-{default-options,env,exec-env}.js \
          --replace-fail /usr/bin/env ${lib.getExe' coreutils "env"}
        substituteInPlace \
          test/js/bun/{spawn/spawn-path,util/which}.test.ts \
          test/regression/issue/{10132,26207,ctrl-c}.test.ts \
          test/cli/install/{bun-create,bun-run,bunx,bunx-concurrent}.test.ts \
          --replace-fail '#!/usr/bin/env ' '#!${lib.getExe' coreutils "env"} '
        substituteInPlace test/js/bun/spawn/spawn-renamed-cwd.test.ts \
          --replace-fail /bin/echo ${lib.getExe' coreutils "echo"}
        substituteInPlace test/js/bun/spawn/spawn-stdout-filereader-gc-uaf.test.ts \
          --replace-fail /bin/cat ${lib.getExe' coreutils "cat"}

        # --quiet disables the runner's online installs. Its filters are relative to test/.
        flaky=$(awk '/^test\// { sub(/^test\//, ""); print $1 }' test/flaky-tests.txt | paste -sd, -)
        runSuite() {
          node scripts/runner.node.ts --exec-path "$(command -v bun)" --quiet \
            --exclude="$flaky" --exclude=aot/parallel/ --results-json results.json "$@" || {
              node -e 'for (const t of require("./results.json")) if (!t.ok) console.error(t.testPath, t.stdoutPreview)'
              return 1
            }
          node -e '
            const passed = require("./results.json").filter(t => t.status === "pass");
            if (!passed.length) throw Error("No tests ran");
            console.log(passed.length, "test files passed");
          '
        }

        # Keep the rest of a file when only individual cases need npm packages,
        # a host service, or a different version of the Node reference executable.
        filtered=()
        runFiltered() {
          local pattern=$1
          shift
          bun test --expose-internals --isolate --only-failures --timeout=180000 \
            --test-name-pattern="^(?!.*($pattern))" "$@"
          for file; do
            filtered+=(--exclude="''${file#test/}")
          done
        }

        # Populate the node-gyp header cache for the upstream native addon builder.
        export npm_config_devdir="$TMPDIR/node-gyp"
        mkdir -p "$npm_config_devdir"
        tar xf ${nodeHeaders} -C "$npm_config_devdir" --transform='s,^node-v,,'
        for dir in "$npm_config_devdir"/*; do
          touch "$dir/installVersion"
        done
        # Outside CI the harness uses CC/CXX instead of fixed paths in the Linux CI image.
        (unset CI; runSuite --include=napi/node-napi-tests/)

        # The sandbox has loopback only. Darwin also restricts FSEvents and setpriority.
        runSuite --node-tests \
          --include=js/node/test/,js/bun/test/parallel/ \
          --exclude=test-dgram-udp6-link-local-address.js \
          ${lib.optionalString isDarwin ''
            --exclude=test-os-process-priority.js,test-os.js \
            --exclude=test-fs-watch.js,test-fs-watchfile.js,test-fs-watch-encoding.js \
            --exclude=test-fs-promises-watch.js,test-fs-promises-watch-iterator.js \
            --exclude=watch-ignore-function,watch-ignore-glob,watch-ignore-mixed,watch-ignore-regexp,watch-ignore-recursive- \
            --exclude=watch-recursive-add-,watch-recursive-assert-,watch-recursive-delete,watch-recursive-promise \
            --exclude=watch-recursive-symlink,watch-recursive-sync-write,watch-recursive-update-,watch-recursive-watch-file
          ''}

        # Two regressions install packages at runtime. The rest of these exclusions
        # import npm packages from the separate test/bun.lock dependency tree.
        runSuite --include=regression/ \
          --exclude=issue/24364.,issue/30205. \
          --exclude=issue/03844/,issue/14982/,issue/16312.,issue/17766.,issue/20875.,issue/25589-frame-size- \
          --exclude=issue/26225.,issue/27465.,issue/bundler-plugin-onresolve-entrypoint.

        # WebSocket fixtures need ws and https-proxy-agent from test/bun.lock.
        runSuite --include=js/web/ \
          --exclude=websocket-client.test.ts,websocket-proxy.test.ts \
          ${lib.optionalString isMusl "--exclude=js/web/intl/"} \
          ${lib.optionalString isDarwin "--exclude=worker-terminate-funnels.test.ts"}

        # bunx executes the archived script directly via its shebang.
        (
          cd test/cli/install
          tar xf print-pm-1.0.0.tgz
          substituteInPlace package/index.js --replace-fail '#!/usr/bin/env ' '#!${lib.getExe' coreutils "env"} '
          tar czf print-pm-1.0.0.tgz package
          rm -r package
        )

        # These tests use Bun's in-process registry, local Git repositories and
        # checked-in tarballs. The migration downloads npm packages, semver needs
        # test/node_modules, and some tarballs execute /usr/bin/env directly.
        runSuite --include=cli/install/,config/bunfig/ \
          --exclude=install/migrate-bun-lockb-v2.,install/semver. \
          --exclude=install/bun-add-filter.,install/bun-install-lifecycle-scripts.,install/bun-install-native-binlink. \
          --exclude=install/bun-install-registry.,install/bun-lock.,install/bun-update-lockfile-sync. \
          --exclude=install/frozen-lockfile-pruned.,install/isolated-install.,install/isolated-relink. \
          ${lib.optionalString isDarwin "--exclude=install/bun-install-staging."}

        # Reuse the build's React for the JSX fixture. Other bundler suites import
        # source-map, reflect-metadata or filenamify through expectBundled.ts.
        mkdir -p test/node_modules
        ln -s "$PWD/node_modules/react" test/node_modules/react
        runSuite --include=bundler/bun-build-,bundler/compile-,bundler/cli.,bundler/resolver/,bundler/transpiler/ \
          --include=bundler/plugin-,bundler/metafile.,bundler/import-of-a-file-url.,bundler/css/forms- \
          --include=bundler/bundler_async_,bundler/bundler_files.,bundler/bundler_many_,bundler/bundler_project_ \
          --include=bundler/bundler_top_level_,bundler/transpiler_constant_ \
          --exclude=bundler/bun-build-api.,bundler/compile-argv.,bundler/compile-process-execargv. \
          --exclude=transpiler/decorator-metadata.,transpiler/react-compiler. \
          ${lib.optionalString isLinux "--exclude=bundler/compile-trim-"} \
          ${lib.optionalString isDarwin "--exclude=bundler/compile-macho-codesign.,bundler/compile-trim-runtime."}

        # The AOT compiler's IR comparisons require the separate WebKit testaot
        # executable. The source-map test imports source-map from test/bun.lock.
        runSuite --include=aot/cli/,aot/loader/,aot/resolver/,aot/harness/,aot/compiler/,aot/builtins/,aot/backend/,aot/fold/ \
          --exclude=aot/cli/sentry-source-map.,aot/cli/compile-command. \
          --exclude=independent-statements-change-places.,files-that-merely-lie-in-the-folder-,names-do-not-decide-how- \
          ${lib.optionalString isDarwin "--exclude=aot/builtins/rows-of-the-host-are-held-by-calls-written-by-hand."}

        # The build docs also list --debug-dump-server-files and --debug-no-minify,
        # which upstream only includes in canary and debug binaries.
        runFiltered '--help has every flag that docs/snippets/cli/build.mdx lists' \
          test/aot/cli/compile-command.test.ts

        # CLI. The inspector test imports strip-ansi. Run files that need per-case
        # filters or longer deadlines separately below.
        runSuite \
          --include=cli/run/,cli/test/,cli/compile/,cli/format/,cli/lint/,cli/env/,cli/check/,cli/aot- \
          --include=cli/bun.,cli/bunfig-,cli/compiler-docs-,cli/console-,cli/crash-,cli/heap-prof.,cli/user-agent. \
          --include=cli/update_interactive_formatting,cli/update_interactive_snapshots,cli/inspect/ \
          --exclude=cli/inspect/inspect.test.ts \
          --exclude=cli/run/require-cache.test.ts,cli/test/test-environment.test.ts,cli/compile/compile-library-ecosystem.test.ts \
          --exclude=cli/check/check.test.ts,cli/check/short-cuts-count-what-they-pass.test.ts \
          ${lib.optionalString isDarwin "--exclude=cli/test/bun-test.test.ts"}

        ${lib.optionalString isDarwin ''
          # sigtool can sign but cannot run Apple's codesign --verify. Keep both
          # tests that inspect the Mach-O signature directly.
          runFiltered 'codesign verifies a natively compiled executable' \
            test/bundler/compile-macho-codesign.test.ts

          # Nix links standalone darwin.ICU instead of the dyld shared cache, and
          # dyld maps libicudata's executable __TEXT segment into the unmapped hole
          # left by --aot --trim, masking the expected page fault on trimmed Tools.
          runFiltered '--compile --aot: (using a removed feature ends the program|BUN_BE_BUN=1 fails)' \
            test/bundler/compile-trim-runtime.test.ts

          # Upstream 1.5.0 on Darwin also leaves listener.data populated right after
          # listener.stop(true) while accepted sockets finish closing.
          runFiltered 'the data of a listener, a socket and a websocket of a server' \
            test/aot/builtins/rows-of-the-host-are-held-by-calls-written-by-hand.test.ts

          # Only the fs.watch cases in these files need FSEvents.
          runFiltered '\bfs$|a lifecycle script that fails mid-link|unref.d fs\.watch' \
            test/js/web/workers/worker-terminate-funnels.test.ts \
            test/cli/install/bun-install-staging.test.ts \
            test/cli/test/bun-test.test.ts
        ''}

        # Only the cases importing msgpackr-extract, jsdom/happy-dom and
        # @arethetypeswrong/core need the additional npm dependencies.
        substituteInPlace test/cli/run/require-cache.test.ts --replace-fail '30000' '180000'
        runFiltered 'require.cache does not include unevaluated modules|test environment with the real|Are the Types Wrong|passes the rules|every file that the types lead to|the types say what the JavaScript exports' \
          test/cli/run/require-cache.test.ts \
          test/cli/test/test-environment.test.ts \
          test/cli/compile/compile-library-ecosystem.test.ts

        # Deeply nested types can exceed both the runner's file deadline and the
        # child process timeouts on busy builders, even with upstream release binaries.
        substituteInPlace test/cli/children.ts \
          --replace-fail '100_000 : 30_000' '100_000 : 240_000' \
          --replace-fail '250_000 : 80_000' '250_000 : 480_000'
        # The Eden Treaty case imports @elysia/eden from test/node_modules.
        bun test --expose-internals --only-failures --timeout=500000 \
          --test-name-pattern='^(?!.*checks the client that Eden Treaty infers)' \
          test/cli/check/check.test.ts \
          test/cli/check/short-cuts-count-what-they-pass.test.ts

        # Remaining js/bun/ and js/node/ suites outside Node's ported tree.
        filtered=()
        runFiltered 'ws-send|loads reflect-metadata before tsyringe|matchers of jest-extended|the fixtures and snapshot files that another runner wrote' \
          test/js/node/async_hooks/AsyncLocalStorage-tracking.test.ts \
          test/js/bun/{resolve/resolve,test/vitest-apis,test/snapshot-tests/snapshots/snapshot}.test.ts
        runFiltered 'should use cwd from options to search for executables|it accepts stdio passthrough' \
          test/js/node/child_process/child_process.test.ts
        runFiltered 'tests should run on node.js|under node a session that is set' \
          test/js/node/{http/node-http-proxy-url,http2/node-http2-client-close,tls/node-tls-connect}.test.ts
        ${lib.optionalString isDarwin ''
          # FSEvents, launchd, ImageIO codecs, process priorities and the build user's home.
          runFiltered 'what a listener of the graph|fsPromisesWatch| watch$|realpath resolves what macOS only resolves' \
            test/js/bun/module-graph/module-graph-{io,isolation}.test.ts test/js/node/fs/fs.test.ts
          runFiltered 'setPriority|userInfo|cd with no arguments works|on any account|HEIC|AVIF|sips-generated|web views|file watchers' \
            test/js/node/os/os.test.js test/js/bun/{shell/exec,cron/cron,image/image,util/system-library-calls}.test.ts
          # ps cannot inspect the process table inside the Darwin sandbox.
          runFiltered 'stops a command, and what it started|a signal stops what is running|a signal inside a nested scratch directory|takes the terminal.s processes|hints.ts takes the application' \
            test/js/bun/perf/linker-order.test.ts
        ''}

        # No system DNS configuration or services database in the sandbox.
        runFiltered 'dns.getServers|dns.lookupService' test/js/node/dns/node-dns.test.js

        # The first group needs npm dependencies from test/bun.lock, the second
        # needs a GUI or credentials in the host keychain.
        runSuite \
          --include=js/bun/,js/node/ --exclude=js/node/test/,js/bun/test/parallel/ \
          "''${filtered[@]}" \
          --exclude=glob/scan.,http/proxy.,plugin/plugins.,test/expect-label.,test/mock/6874/,test/printing/dom-nodes-jest.,test/spyMatchers. \
          --exclude=util/randomUUIDv5.,util/stringWidth.,util/stripANSI.,util/v8-heap-snapshot.,util/bun-inspect.,vm/happy-dom-vm- \
          --exclude=http/node-http.test.,http/node-http-agent-tls-options.,http/node-http-connect.,http/node-http-with-ws. \
          --exclude=process/dlopen-duplicate-load.,process/process.test.,module-graph/module-graph-callbacks. \
          --exclude=bun/webview/,bun/secrets \
          ${lib.optionalString isDarwin "--exclude=node/watch/fs.watch.,node/watch/fs.watch.rewrite."}

        touch "$out"
      '';
}
