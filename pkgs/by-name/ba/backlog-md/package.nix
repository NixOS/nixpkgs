{
  lib,
  stdenv,
  bun,
  fetchFromGitHub,
  makeWrapper,
  nix-update-script,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:

let
  pname = "backlog-md";
  version = "2.0.0";

  src = fetchFromGitHub {
    owner = "MrLesk";
    repo = "Backlog.md";
    tag = "v${version}";
    hash = "sha256-RKxUBheNPMs2ib4vzjdsOv44Jfl/EXm7STmihPubGkI=";
  };

  node_modules = stdenv.mkDerivation {
    pname = "${pname}-node_modules";
    inherit version src;

    nativeBuildInputs = [
      bun
      writableTmpDirAsHomeHook
    ];

    dontConfigure = true;

    buildPhase = ''
      runHook preBuild

      export BUN_INSTALL_CACHE_DIR=$(mktemp -d)
      bun install \
        --cpu="*" \
        --frozen-lockfile \
        --ignore-scripts \
        --no-progress \
        --os="*" \
        --omit=optional \
        --linker=isolated \
        --backend=copyfile

      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall

      mkdir -p $out
      cp -R node_modules $out

      runHook postInstall
    '';

    dontFixup = true;

    outputHash = "sha256-zWfhVSeSCMmiLb0XcgVrlyYij/6GzlNyooUGiAk6kZw=";
    outputHashMode = "recursive";
  };
in
stdenv.mkDerivation (finalAttrs: {
  inherit pname version src;

  strictDeps = true;

  nativeBuildInputs = [
    bun
    makeWrapper
    writableTmpDirAsHomeHook
  ];

  configurePhase = ''
    runHook preConfigure

    cp -R ${node_modules}/node_modules .
    chmod -R u+w node_modules

    runHook postConfigure
  '';

  buildPhase = ''
    runHook preBuild

    BACKLOG_BUILD_VERSION=${finalAttrs.version} \
      BACKLOG_BUILD_OUTDIR=dist/nix \
      bun scripts/build.ts

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/lib/backlog"
    cp -R dist/nix/. "$out/lib/backlog/"
    makeWrapper ${lib.getExe bun} "$out/bin/backlog" \
      --add-flags "$out/lib/backlog/cli.js" \
      --set BACKLOG_BUNDLE_ASSET_DIR "$out/lib/backlog"

    runHook postInstall
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [
    versionCheckHook
    writableTmpDirAsHomeHook
  ];
  versionCheckKeepEnvironment = [ "HOME" ];
  versionCheckProgramArg = "--version";

  passthru = {
    inherit node_modules;
    updateScript = nix-update-script {
      extraArgs = [
        "--subpackage"
        "node_modules"
      ];
    };
  };

  meta = with lib; {
    description = "Markdown-native task manager and kanban board for humans and AI agents";
    homepage = "https://github.com/MrLesk/Backlog.md";
    changelog = "https://github.com/MrLesk/Backlog.md/releases/tag/v${finalAttrs.version}";
    license = licenses.mit;
    mainProgram = "backlog";
    maintainers = with maintainers; [ koral ];
    platforms = [
      "aarch64-darwin"
      "aarch64-linux"
      "x86_64-linux"
    ];
  };
})
