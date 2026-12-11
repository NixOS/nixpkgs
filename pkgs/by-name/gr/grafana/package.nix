{
  lib,
  stdenv,
  buildGo127Module,
  fetchFromGitHub,
  removeReferencesTo,
  tzdata,
  wire,
<<<<<<< HEAD
<<<<<<< HEAD
  yarn-berry_4,
  yarn-berry_4-fetcher,
=======
<<<<<<< HEAD
  yarn-berry_4,
  yarn-berry_4-fetcher,
=======
  pnpmConfigHook,
  pnpm_12,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  pnpmConfigHook,
  pnpm_12,
=======
  yarn-berry_4,
  yarn-berry_4-fetcher,
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  buildPackages,
  python3,
  jq,
  moreutils,
  nix-update-script,
  nixosTests,
  xcbuild,
  faketty,
  nodejs,
  withSourceMaps ? false,
}:

let
  wire' = wire.override { buildGoModule = buildGo127Module; };
in
let
  wire = wire';
in
buildGo127Module (finalAttrs: {
  pname = "grafana";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "13.3.2";
=======
<<<<<<< HEAD
  version = "13.3.2";
=======
  version = "13.4.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "13.4.0";
=======
  version = "13.3.2";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  subPackages = [
    "pkg/cmd/grafana"
  ];

  src = fetchFromGitHub {
    owner = "grafana";
    repo = "grafana";
    rev = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-v4kVF3ebNHqEjT4C621jvem/DSDeZKpkKbHsRpdWUEE=";
=======
<<<<<<< HEAD
    hash = "sha256-v4kVF3ebNHqEjT4C621jvem/DSDeZKpkKbHsRpdWUEE=";
=======
    hash = "sha256-etDFHtjzbi1a5bMVO3RJTTFyWo/uFYG2HvhsLIuMP8U=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-etDFHtjzbi1a5bMVO3RJTTFyWo/uFYG2HvhsLIuMP8U=";
=======
    hash = "sha256-v4kVF3ebNHqEjT4C621jvem/DSDeZKpkKbHsRpdWUEE=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  # borrowed from: https://github.com/NixOS/nixpkgs/blob/d70d9425f49f9aba3c49e2c389fe6d42bac8c5b0/pkgs/development/tools/analysis/snyk/default.nix#L20-L22
  env = {
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    CYPRESS_INSTALL_BINARY = 0;
    PUPPETEER_SKIP_DOWNLOAD = 1;

    # If this isn't turned off, a grafana build leaves behind a daemon
    # monitoring for additional file changes.
    NX_DAEMON = "false";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    # If this isn't turned off, a grafana build leaves behind a daemon
    # monitoring for additional file changes.
    NX_DAEMON = "false";
    NX_ISOLATE_PLUGINS = "false";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    CYPRESS_INSTALL_BINARY = 0;
    PUPPETEER_SKIP_DOWNLOAD = 1;

    # If this isn't turned off, a grafana build leaves behind a daemon
    # monitoring for additional file changes.
    NX_DAEMON = "false";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

    # The build OOMs on memory constrained aarch64 without this
    NODE_OPTIONS = "--max_old_space_size=4096";
  };

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  missingHashes = ./missing-hashes.json;
  # Since this is not a dependency attribute the buildPackages has to be specified.
  offlineCache = buildPackages.yarn-berry_4-fetcher.fetchYarnBerryDeps {
    inherit (finalAttrs) src missingHashes;
    hash = "sha256-Z9VZT+GP1UhGW+16T0RSTpQxv4qd8/V+HAQFAVBGy7E=";
  };

  disallowedRequisites = [ finalAttrs.offlineCache ];

  vendorHash = "sha256-jfp8PiQtVloE7LIiNCjkDnp1gh9VKpcNWnyBDlJlRIo=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
  # Since this is not a dependency attribute the buildPackages has to be specified.
  pnpmDeps = buildPackages.fetchPnpmDeps {
    inherit (finalAttrs)
      pname
      version
      src
      ;
    pnpm = pnpm_12;
    fetcherVersion = 4;
    hash = "sha256-6+lZEZ+Lh/IGGyMWRwNSR/iCWYHL0tY5zHh+ibt4EKA=";
  };

  disallowedRequisites = [ finalAttrs.pnpmDeps ];

  vendorHash = "sha256-7yVuz8z9hG/lcLc9BzWk2rdBzX9xao5gfnEh0HqURsQ=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  missingHashes = ./missing-hashes.json;
  # Since this is not a dependency attribute the buildPackages has to be specified.
  offlineCache = buildPackages.yarn-berry_4-fetcher.fetchYarnBerryDeps {
    inherit (finalAttrs) src missingHashes;
    hash = "sha256-Z9VZT+GP1UhGW+16T0RSTpQxv4qd8/V+HAQFAVBGy7E=";
  };

  disallowedRequisites = [ finalAttrs.offlineCache ];

  vendorHash = "sha256-jfp8PiQtVloE7LIiNCjkDnp1gh9VKpcNWnyBDlJlRIo=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  # Grafana seems to just set it to the latest version available
  # nowadays.
  # However, while `substituteInPlace --replace-fail` is desirable to keep
  # the section up-to-date, this gets increasingly annoying since there's
  # an inconsistent 1% with a different version. So we now blindly set all
  # `go` directives to whatever nixpkgs provides and make it the maintainer's
  # duty to ensure that the mandated
  # Go version is compatible with what we provide.
  # This is still better than maintaining some list of go.mod files (or exclusions of that)
  # where to patch the go version (and where to not do that).
  postPatch = ''
    find . \( -name go.mod -or -name "go.work" \) -type f -exec sed -i -e 's/^go .*/go ${finalAttrs.passthru.go.version}/g' {} \;
  '';

  proxyVendor = true;

  depsBuildBuild = [ buildPackages.stdenv.cc ];

  nativeBuildInputs = [
    wire
    jq
    moreutils
    removeReferencesTo
    # required to run old node-gyp
    (python3.pythonOnBuildForHost.withPackages (ps: [ ps.distutils ]))
    faketty
    nodejs
<<<<<<< HEAD
<<<<<<< HEAD
    yarn-berry_4
    yarn-berry_4-fetcher.yarnBerryConfigHook
=======
<<<<<<< HEAD
    yarn-berry_4
    yarn-berry_4-fetcher.yarnBerryConfigHook
=======
    pnpmConfigHook
    pnpm_12
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    pnpmConfigHook
    pnpm_12
=======
    yarn-berry_4
    yarn-berry_4-fetcher.yarnBerryConfigHook
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [ xcbuild.xcbuild ];

  # We have to remove this setupHook, otherwise it also runs in the `goModules`
  # derivation and fails because `offlineCache` is missing there.
  overrideModAttrs = (
    old: {
      nativeBuildInputs = lib.filter (
<<<<<<< HEAD
<<<<<<< HEAD
        x: lib.getName x != (lib.getName buildPackages.yarn-berry_4-fetcher.yarnBerryConfigHook)
=======
<<<<<<< HEAD
        x: lib.getName x != (lib.getName buildPackages.yarn-berry_4-fetcher.yarnBerryConfigHook)
=======
        x: lib.getName x != (lib.getName buildPackages.pnpmConfigHook)
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
        x: lib.getName x != (lib.getName buildPackages.pnpmConfigHook)
=======
        x: lib.getName x != (lib.getName buildPackages.yarn-berry_4-fetcher.yarnBerryConfigHook)
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      ) old.nativeBuildInputs;
    }
  );

  postConfigure = ''
    # Generate DI code that's required to compile the package.
    # From https://github.com/grafana/grafana/blob/v8.2.3/Makefile#L33-L35
    wire gen -tags oss ./pkg/server
    wire gen -tags oss ./pkg/cmd/grafana-cli/runner

    # ```
    # go-1.25.4/share/go/pkg/tool/linux_amd64/link: running aarch64-unknown-linux-gnu-gcc failed: exit status 1
    # aarch64-unknown-linux-gnu-gcc -m64 -s -o $WORK/b001/exe/gen -rdynamic /build/go-link-507658645/go.o
    # aarch64-unknown-linux-gnu-gcc: error: unrecognized command-line option '-m64'
    # ```
    # Above log is due to https://github.com/golang/go/blob/b194f5d24a71e34f147c90e4351d80ac75be55de/src/cmd/cgo/gcc.go#L1763
    CC="$CC_FOR_BUILD" LD="$CC_FOR_BUILD" GOOS= GOARCH= CGO_ENABLED=0 go generate ./kinds/gen.go
    CC="$CC_FOR_BUILD" LD="$LD_FOR_BUILD" GOOS= GOARCH= CGO_ENABLED=0 go generate ./public/app/plugins/gen.go
  '';

  postBuild = ''
    # After having built all the Go code, run the JS builders now.

    # Workaround for https://github.com/nrwl/nx/issues/22445
<<<<<<< HEAD
<<<<<<< HEAD
    faketty yarn run build
=======
<<<<<<< HEAD
    faketty yarn run build
=======
    faketty pnpm run build
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    faketty pnpm run build
=======
    faketty yarn run build
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  '';

  ldflags = [
    "-s"
    "-w"
    "-X main.version=${finalAttrs.version}"
  ];

  # Tests start http servers which need to bind to local addresses:
  # panic: httptest: failed to listen on a port: listen tcp6 [::1]:0: bind: operation not permitted
  __darwinAllowLocalNetworking = true;

  # On Darwin, files under /usr/share/zoneinfo exist, but fail to open in sandbox:
  # TestValueAsTimezone: date_formats_test.go:33: Invalid has err for input "Europe/Amsterdam": operation not permitted
  preCheck = ''
    export ZONEINFO=${tzdata}/share/zoneinfo
  '';

  postInstall = ''
    mkdir -p $out/share/grafana
    cp -r public conf $out/share/grafana/
    find "$out/share/grafana/public" -type d -name node_modules -prune -exec rm -rf {} +
    find "$out/share/grafana/public" -type f \( -name "*.ts" -o -name "*.tsx" -o -name "*.snap" \) -delete
  ''
  + lib.optionalString (!withSourceMaps) ''
    find "$out/share/grafana/public" -type f -name "*.js.map" -delete
  '';

  postFixup = ''
    while read line; do
<<<<<<< HEAD
<<<<<<< HEAD
      remove-references-to -t $offlineCache "$line"
=======
<<<<<<< HEAD
      remove-references-to -t $offlineCache "$line"
=======
      remove-references-to -t $pnpmDeps "$line"
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
      remove-references-to -t $pnpmDeps "$line"
=======
      remove-references-to -t $offlineCache "$line"
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    done < <(find $out -type f -name '*.js.map' -or -name '*.js')
  '';

  passthru = {
    tests = { inherit (nixosTests) grafana; };
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Gorgeous metric viz, dashboards & editors for Graphite, InfluxDB & OpenTSDB";
    license = lib.licenses.agpl3Only;
    homepage = "https://grafana.com";
    maintainers = with lib.maintainers; [
      fpletz
      globin
      ma27
      Frostman
      ryan4yin
    ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
      "riscv64-linux"
    ];
    mainProgram = "grafana";
  };
})
