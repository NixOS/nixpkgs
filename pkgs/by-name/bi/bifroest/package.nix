{
  lib,
  stdenv,
  buildGoModule,
  fetchzip,
  bun,
  jq,
  versionCheckHook,
  writableTmpDirAsHomeHook,
  zstd,
  nix-update-script,

  extended ? stdenv.hostPlatform.isLinux && (!stdenv.hostPlatform.isStatic),
  linux-pam,

  vendor ? "NixOS",
  strictVersionChecks ? false,
}:
buildGoModule (finalAttrs: {
  pname = "bifroest";
  version = "1.1.6";

  __structuredAttrs = true;

  # Upstream prepares special scripts meant for downstream source builds, and
  # using the default git source requires compiling through a different entry
  # point. (mise-en-place)
  src = fetchzip {
    url = "https://github.com/engity-com/bifroest/releases/download/v${finalAttrs.version}/bifroest-source-bundle.tzst";
    hash = "sha256-o2u6A5aY0DgOQJXxjTEuEV3nLcAeb5PT0xVSzg/QN3s=";
    nativeBuildInputs = [ zstd ];
    stripRoot = false;
    extension = "tgz";
  };

  vendorHash = null;

  node_modules = stdenv.mkDerivation {
    pname = "${finalAttrs.pname}-node_modules";
    inherit (finalAttrs) version src;

    nativeBuildInputs = [
      bun
      writableTmpDirAsHomeHook
    ];

    dontConfigure = true;

    buildPhase = ''
      runHook preBuild

      cd web/

      bun install \
        --backend=copyfile \
        --cpu="*" \
        --frozen-lockfile \
        --ignore-scripts \
        --no-progress \
        --os="*"

      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall

      mkdir -p $out
      find . -type d -name node_modules -exec cp -R --parents {} $out \;

      runHook postInstall
    '';

    dontFixup = true;

    outputHash = "sha256-zUYqfZa7GAk7tfuuoiYcBQEjUTtoBEt+iDAW0yJ9lsM=";
    outputHashMode = "recursive";
  };

  nativeBuildInputs = [
    bun
    jq
  ];

  buildInputs = lib.optionals extended [
    linux-pam
  ];

  nativeInstallCheckInputs = [
    versionCheckHook
  ];

  versionCheckProgramArg = "version";

  doInstallCheck = true;

  # Handled by the build phase.
  dontInstall = true;

  # Upstream has a bespoke build system, which is incompatible
  # with buildGoModule's checkPhase.
  doCheck = false;

  preConfigure = ''
    export SOURCE_DATE_EPOCH=$(jq .sourceDateEpoch source-bundle.json)
    ${lib.optionalString (!strictVersionChecks) "export BIFROEST_SKIP_TOOL_VERSION_CHECKS=1"}

    cp -R ${finalAttrs.node_modules}/. web/
    patchShebangs web/node_modules
  '';

  buildPhase = ''
    runHook preBuild

    ./build.sh ${
      lib.cli.toCommandLineShellGNU { } {
        os = stdenv.hostPlatform.go.GOOS;
        arch = stdenv.hostPlatform.go.GOARCH;
        arm = if (stdenv.hostPlatform.go.GOARM != "") then stdenv.hostPlatform.go.GOARM else false;
        edition = if extended then "extended" else "generic";
        output = "${placeholder "out"}/bin/bifroest";
        skip-web-install = true;
        inherit vendor;
      }
    }

    runHook postBuild
  '';

  preFixup = ''
    mkdir -p $out/share/bifroest
    mv $out/bin/bifroest.third-party-notices.txt $out/share/bifroest/THIRD_PARTY_NOTICES.txt
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "SSH server and gateway for standard SSH clients and browers featuring OIDC Device Authorization, Docker/Kubernetes sessions, verifiable audit and recording";
    homepage = "https://bifroest.engity.org";
    license = with lib.licenses; [
      # Bifroest.
      asl20
      # Bundled dependencies.
      mit
      isc
      bsd3
      bsd2
      mpl20
    ];
    maintainers = with lib.maintainers; [ sigmasquadron ];
    platforms = lib.platforms.all;
    mainProgram = "bifroest";
  };
})
