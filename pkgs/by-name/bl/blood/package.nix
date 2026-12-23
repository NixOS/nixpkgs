{
  lib,
  stdenv,
  fetchurl,
  fetchFromGitHub,
  makeBinaryWrapper,
  patchelf,
  cctools,
  darwin,
  apple-sdk_15,
  llvmPackages,
  versionCheckHook,
}:

let
  version = "0.0.19";

  # Blood's compiler is written in Blood, so an upstream release build
  # compiles it. The seed is only used during the build.
  seeds = {
    x86_64-linux = {
      host = "linux-x86_64";
      cpu = "x86-64-v3";
      hash = "sha256-HtnBoi8mpd4EkBoM0qxOXchvx03BFRIx0wzAH4ihucg=";
    };
    aarch64-linux = {
      host = "linux-arm64";
      cpu = "generic";
      hash = "sha256-JI0XnE1CwjigWrhQi13iye4yeCKQUyJ06AVjk+RtHpA=";
    };
    aarch64-darwin = {
      host = "macos-arm64";
      cpu = "apple-m1";
      hash = "sha256-fLtV2uWdciTi0fscaiBKTTYBBcJY96ig5GNjfO2SISg=";
    };
  };

  seedInfo =
    seeds.${stdenv.hostPlatform.system}
      or (throw "blood: unsupported system ${stdenv.hostPlatform.system}");

  seed = fetchurl {
    url = "https://github.com/anomalyco/blood/releases/download/v${version}/blood-${version}-${seedInfo.host}.tar.gz";
    inherit (seedInfo) hash;
  };

  # Blood targets macOS 15 by default. Use matching headers and libraries
  # for native dependencies when the build environment doesn't supply an SDK.
  runtimeClang =
    if stdenv.hostPlatform.isDarwin then
      llvmPackages.clang.override {
        apple-sdk = apple-sdk_15;
        bintools = llvmPackages.clang.bintools.override { apple-sdk = apple-sdk_15; };
      }
    else
      llvmPackages.clang;

  # Blood compiles through Clang and links with lld on Linux, Apple's
  # linker on macOS, and wasm-ld (from lld) for WebAssembly. The nixpkgs
  # Clang wrapper lets the linker find libc and the CRT objects.
  toolchainPath = lib.makeBinPath [
    runtimeClang
    llvmPackages.lld
  ];

  darwinBintools = runtimeClang.bintools.bintools;

  stripBinary =
    binary:
    if stdenv.hostPlatform.isDarwin then
      ''
        $STRIP -x ${binary}
        codesign --force --sign - ${binary}
      ''
    else
      ''
        $STRIP --strip-all ${binary}
      '';
in
stdenv.mkDerivation (finalAttrs: {
  pname = "blood";
  inherit version;

  src = fetchFromGitHub {
    owner = "anomalyco";
    repo = "blood";
    tag = "v${finalAttrs.version}";
    hash = "sha256-fkkoHXXP4HP/PY4C1gzUXuVzPj5fdqMgUkXZyRf23iE=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    makeBinaryWrapper
    llvmPackages.clang
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    llvmPackages.lld
    patchelf
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    darwin.sigtool
  ];

  dontConfigure = true;

  # Avoid /usr/bin/{xcrun,libtool,ld,dsymutil} and /usr/bin/clang for cdylib so
  # Darwin builds work inside the Nix sandbox and without Xcode Command Line
  # Tools. Non-LTO hot-reload dylibs keep /usr/bin/clang because ld64 and
  # ld64.lld reject Mach-O TLS relocations against `-undefined dynamic_lookup`
  # (only Apple's ld_prime accepts them).
  postPatch = lib.optionalString stdenv.hostPlatform.isDarwin ''
    substituteInPlace compiler/emit/std_archive/build.blood \
      --replace-fail 'blood.drive_core.apple_xcrun_find("libtool", "/usr/bin/libtool")' \
        '"${lib.getExe' cctools.libtool "libtool"}"'
    substituteInPlace compiler/drive_core/toolchain/link_apple.blood \
      --replace-fail 'apple_xcrun_find("libtool", "/usr/bin/libtool")' \
        '"${lib.getExe' cctools.libtool "libtool"}"' \
      --replace-fail 'apple_xcrun_find("ld", "/usr/bin/ld")' \
        '"${lib.getExe' darwinBintools "ld"}"' \
      --replace-fail 'find_host_tool("dsymutil", ToolKind.Plain)' \
        'Option<str>.Some("${lib.getExe' darwinBintools "dsymutil"}")'
    substituteInPlace compiler/drive_core/toolchain/link_toolchain.blood \
      --replace-fail 'if link_is_shared(kind) && target.obj_format() is compiler.ObjFormat.MachO {' \
        'if kind is LinkKind.Dylib && target.obj_format() is compiler.ObjFormat.MachO {'
  '';

  # `blood` hashes its own executable, and std-store is sealed against
  # that exact image, so the binary is stripped (and ad-hoc signed on
  # Darwin) before sealing and must not change afterwards.
  dontStrip = true;
  dontPatchELF = true;

  # Mirrors upstream's release builds (tools/build-linux-compiler-release.sh
  # and the macos job in .github/workflows/compiler-release.yml) with
  # ThinLTO, without PGO.
  buildPhase = ''
    runHook preBuild

    export HOME=$TMPDIR/home
    export XDG_CACHE_HOME=$TMPDIR/cache
    export XDG_STATE_HOME=$TMPDIR/state
    export BLOOD_CC=${lib.getExe llvmPackages.clang}
    export BLOOD_JOBS=$NIX_BUILD_CORES
    export BLOOD_CPU=${seedInfo.cpu}
    export BLOOD_CALLS=off BLOOD_STD_STORE=0 BLOOD_OBJ_CACHE=0 BLOOD_DIRECT_LD=0
    mkdir -p $HOME

    mkdir -p $TMPDIR/seed
    tar -xzf ${seed} -C $TMPDIR/seed
    ${lib.optionalString stdenv.hostPlatform.isLinux ''
      patchelf --set-interpreter "$(cat $NIX_CC/nix-support/dynamic-linker)" $TMPDIR/seed/blood
    ''}

    mkdir -p stage
    sh tools/stage-bootstrap-ws.sh $TMPDIR/bootstrap-ws "$PWD"
    (cd $TMPDIR/bootstrap-ws && BLOOD_LTO=thin $TMPDIR/seed/blood --db $TMPDIR/stage1-db build blood.drive.main -o "$OLDPWD/stage/blood")
    ${stripBinary "stage/blood"}

    # Unset stdenv's MACOSX_DEPLOYMENT_TARGET (14.0) so the sealed
    # std-archive matches Blood's default macOS 15.0 target at runtime.
    env -u MACOSX_DEPLOYMENT_TARGET stage/blood build --std-store stage/std-store

    mkdir -p $TMPDIR/bdev-src/pkg $TMPDIR/bdev-src/apps
    cp -R std $TMPDIR/bdev-src/std
    cp -R pkg/binfmt pkg/tar $TMPDIR/bdev-src/pkg/
    cp -R apps/bdev $TMPDIR/bdev-src/apps/bdev
    echo 'Workspace { members: ["std", "pkg/binfmt", "pkg/tar", "apps/bdev"] }' > $TMPDIR/bdev-src/workspace.blood
    (cd $TMPDIR/bdev-src && "$OLDPWD/stage/blood" --db $TMPDIR/bdev-db build bdev.main -o "$OLDPWD/stage/blood-dev")
    ${stripBinary "stage/blood-dev"}

    sh tools/stage-compiler-share.sh --stage --root "$PWD" --version ${finalAttrs.version} \
      --bdev stage/blood-dev --share-out stage/share --readme-out stage/README.md \
      --epoch "$SOURCE_DATE_EPOCH"

    runHook postBuild
  '';

  # `blood` finds std-store next to its resolved path, so keep the
  # layout together under lib/blood.
  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib/blood $out/bin $out/share/doc/blood
    cp -r stage/blood stage/blood-dev stage/std-store stage/share $out/lib/blood/
    cp stage/README.md LICENSE THIRD-PARTY-NOTICES.md UNICODE-LICENSE.txt $out/share/doc/blood/

    for prog in blood blood-dev; do
      makeWrapper $out/lib/blood/$prog $out/bin/$prog \
        --set-default BLOOD_CC ${lib.getExe runtimeClang} \
        --suffix PATH : ${toolchainPath}
    done

    runHook postInstall
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "--version";
  # versionCheckHook only runs `--version`, which never opens std-store.
  postInstallCheck = ''
    sh tools/check-packaged-std.sh "$out/bin/blood"
  '';

  passthru = {
    inherit seed;
    updateScript = ./update.sh;
  };

  meta = {
    description = "Systems programming language with incremental checks, effects and ownership";
    longDescription = ''
      Blood is a pre-alpha systems programming language that compiles to
      native code and WebAssembly. On x86-64 Linux it needs an Intel Haswell
      or AMD Zen CPU or newer (x86-64-v3). On macOS, programs it builds
      target macOS 15.0 unless MACOSX_DEPLOYMENT_TARGET is set.
    '';
    homepage = "https://github.com/anomalyco/blood";
    changelog = "https://github.com/anomalyco/blood/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    sourceProvenance = with lib.sourceTypes; [ fromSource ];
    mainProgram = "blood";
    maintainers = with lib.maintainers; [
      jamesward
      kubukoz
      syhner
    ];
    platforms = lib.attrNames seeds;
  };
})
