{
  lib,
  stdenv,
  fetchurl,
  fetchFromGitHub,
  makeBinaryWrapper,
  patchelf,
  llvmPackages,
  versionCheckHook,
  apple-sdk_15,
  darwinMinVersionHook,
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

  # Blood compiles through Clang and links with lld. The nixpkgs Clang
  # wrapper lets the linker find libc and the CRT objects.
  toolchainPath = lib.makeBinPath [
    llvmPackages.clang
    llvmPackages.lld
  ];

  # Blood targets macOS 15.0 minimum
  darwinWrapperFlags = lib.optionalString stdenv.hostPlatform.isDarwin (
    lib.concatMapAttrsStringSep "" (name: value: " --set ${name} ${value}") {
      DEVELOPER_DIR = apple-sdk_15;
      "DEVELOPER_DIR_${llvmPackages.clang.suffixSalt}" = apple-sdk_15;
      SDKROOT = apple-sdk_15.sdkroot;
      MACOSX_DEPLOYMENT_TARGET = "15.0";
      "MACOSX_DEPLOYMENT_TARGET_${llvmPackages.clang.suffixSalt}" = "15.0";
    }
  );

  optionalLinux = lib.optionalString stdenv.hostPlatform.isLinux;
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
  ]
  ++ lib.optional stdenv.hostPlatform.isLinux patchelf
  ++ [
    llvmPackages.clang
    llvmPackages.lld
  ];

  buildInputs = lib.optionals stdenv.hostPlatform.isDarwin [
    apple-sdk_15
    (darwinMinVersionHook "15.0")
  ];

  dontConfigure = true;

  # `blood` hashes its own executable, and std-store is sealed against
  # that exact image, so the binary is stripped before sealing and must
  # not change afterwards.
  dontStrip = true;
  dontPatchELF = true;

  # Mirrors tools/build-linux-compiler-release.sh with ThinLTO, without PGO.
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
    ${optionalLinux ''patchelf --set-interpreter "$(cat $NIX_CC/nix-support/dynamic-linker)" $TMPDIR/seed/blood''}

    mkdir -p stage
    sh tools/stage-bootstrap-ws.sh $TMPDIR/bootstrap-ws "$PWD"
    (cd $TMPDIR/bootstrap-ws && BLOOD_LTO=thin $TMPDIR/seed/blood --db $TMPDIR/stage1-db build blood.drive.main -o "$OLDPWD/stage/blood")
    ${optionalLinux "strip --strip-all stage/blood"}

    stage/blood build --std-store stage/std-store

    mkdir -p $TMPDIR/bdev-src/pkg $TMPDIR/bdev-src/apps
    cp -R std $TMPDIR/bdev-src/std
    cp -R pkg/binfmt pkg/tar $TMPDIR/bdev-src/pkg/
    cp -R apps/bdev $TMPDIR/bdev-src/apps/bdev
    echo 'Workspace { members: ["std", "pkg/binfmt", "pkg/tar", "apps/bdev"] }' > $TMPDIR/bdev-src/workspace.blood
    (cd $TMPDIR/bdev-src && "$OLDPWD/stage/blood" --db $TMPDIR/bdev-db build bdev.main -o "$OLDPWD/stage/blood-dev")
    ${optionalLinux "strip --strip-all stage/blood-dev"}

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
        --set-default BLOOD_CC ${lib.getExe llvmPackages.clang} \
        --suffix PATH : ${toolchainPath}${darwinWrapperFlags}
    done

    runHook postInstall
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "--version";

  passthru = {
    inherit seed;
    updateScript = ./update.sh;
  };

  meta = {
    description = "Systems programming language with incremental checks, effects and ownership";
    longDescription = ''
      Blood is a pre-alpha systems programming language that compiles to
      native code and WebAssembly. On x86-64 Linux it needs an Intel Haswell
      or AMD Zen CPU or newer (x86-64-v3). On ARM Darwin `aarch64-darwin`, MacOS 15.0 or newer.
    '';
    homepage = "https://github.com/anomalyco/blood";
    changelog = "https://github.com/anomalyco/blood/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    sourceProvenance = with lib.sourceTypes; [ fromSource ];
    mainProgram = "blood";
    maintainers = with lib.maintainers; [
      jamesward
      kubukoz
    ];
    platforms = lib.attrNames seeds;
  };
})
