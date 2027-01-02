{
  lib,
  llvmPackages_22,
  fetchFromGitHub,
  fetchurl,
  autoPatchelfHook,
  stdenvNoCC,
  runCommand,
  gitMinimal,
  cacert,
}:

let
  inherit (llvmPackages_22) stdenv;
  # Match workspace.blood. The compiler reads std-store beside its executable.
  blood = stdenvNoCC.mkDerivation (finalAttrs: {
    pname = "blood-bootstrap";
    version = "0.0.26";
    src = fetchurl {
      url = "https://github.com/anomalyco/blood/releases/download/v${finalAttrs.version}/blood-${finalAttrs.version}-linux-x86_64.tar.gz";
      hash = "sha256-SNhVlUCDERKuNdVpnbmQ7sUXZWbu6OOsKVBf005iweY=";
    };
    sourceRoot = ".";
    nativeBuildInputs = [ autoPatchelfHook ];
    installPhase = ''
      runHook preInstall
      mkdir -p "$out/bin"
      cp -r blood std-store "$out/bin/"
      cp THIRD-PARTY-NOTICES.md "$out/BLOOD-NOTICES.md"
      runHook postInstall
    '';
  });

  # Preserve Blood's provenance receipts for the offline build.
  fetchBloodPackages =
    src:
    runCommand "bloody-deps"
      {
        nativeBuildInputs = [
          blood
          gitMinimal
          cacert
        ];
        outputHashMode = "recursive";
        outputHash = "sha256-DYUFqbDi63P3ylywErcEp+gzAPJPdCqmMvBVjZtE6Gw=";
      }
      ''
        export HOME="$TMPDIR"
        export BLOOD_PKG_CACHE="$out"
        mkdir "$out"
        cd ${src}
        blood pkg fetch
        rm -r "$out/git"
      '';
in
stdenv.mkDerivation (finalAttrs: {
  pname = "bloody";
  version = "0.3.4";

  src = fetchFromGitHub {
    owner = "madster456";
    repo = "bloody";
    tag = "v${finalAttrs.version}";
    hash = "sha256-8Sj4sfYKARDLcddJUrMt5R3EdZs4OkQxp6r3Xjl9M8E=";
  };

  strictDeps = true;
  nativeBuildInputs = [
    blood
    llvmPackages_22.lld
  ];

  env = {
    # Use Nix's wrapped linker driver so Blood can find the C runtime.
    BLOOD_CC = "${stdenv.cc}/bin/clang";
    BLOOD_CPU = "generic";
  };

  buildPhase = ''
    runHook preBuild

    export HOME="$TMPDIR"
    export BLOOD_PKG_CACHE="$TMPDIR/packages"
    cp -r ${fetchBloodPackages finalAttrs.src} "$BLOOD_PKG_CACHE"
    blood build bloody.cli.main --frozen --release -o bloody

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 bloody "$out/bin/bloody"
    install -Dm644 LICENSE THIRD-PARTY-NOTICES.md ${blood}/BLOOD-NOTICES.md \
      -t "$out/share/licenses/bloody"
    runHook postInstall
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    test "$("$out/bin/bloody" --version)" = "bloody ${finalAttrs.version}"
    cd "$TMPDIR"
    "$out/bin/bloody" new my-docs
    cd my-docs
    "$out/bin/bloody" check
    "$out/bin/bloody" build
    test -s out/index.html
    runHook postInstallCheck
  '';

  meta = {
    description = "Build and serve documentation sites from Markdown";
    homepage = "https://bloodydocs.com/";
    changelog = "https://github.com/madster456/bloody/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.cookiemonster ];
    mainProgram = "bloody";
    platforms = [ "x86_64-linux" ];
  };
})
