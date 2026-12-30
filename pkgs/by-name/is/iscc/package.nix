{
  lib,
  fetchurl,
  bashNonInteractive,
  coreutils,
  innoextract,
  nix-update-script,
  runCommand,
  stdenvNoCC,
  versionCheckHook,
  wineWow64Packages,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "iscc";
  version = "7.1.1";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchurl {
    url = "https://github.com/jrsoftware/issrc/releases/download/is-${
      lib.replaceString "." "_" finalAttrs.version
    }/innosetup-${finalAttrs.version}-x64.exe";
    hash = "sha256-ilpnEcN2am5ft08oC6DjVR5xnOlFONkB/b0fj5kgs/A=";
  };

  nativeBuildInputs = [ innoextract ];
  buildInputs = [ bashNonInteractive ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out/{bin,share/iscc}
    cp -r . $out/share/iscc

    substitute ${./iscc.sh} $out/bin/iscc \
      --replace-fail "@out@" "$out" \
      --replace-fail "@path@" "${
        lib.makeBinPath [
          coreutils
          wineWow64Packages.stable
        ]
      }"
    chmod +x $out/bin/iscc

    runHook postInstall
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  dontBuild = true;
  dontConfigure = true;

  sourceRoot = "app";

  unpackCmd = "innoextract --silent $curSrc";

  passthru = {
    tests.compile =
      runCommand "iscc-compile-test"
        {
          nativeBuildInputs = [
            finalAttrs.finalPackage
            innoextract
          ];
        }
        ''
          mkdir "my project"
          echo nixpkgs > "my project/readme.txt"
          cat > "my project/setup.iss" <<EOF
          [Setup]
          AppName=Nixpkgs
          AppVersion=1.0
          DefaultDirName={autopf}\Nixpkgs
          [Files]
          Source: "readme.txt"; DestDir: "{app}"
          EOF

          iscc "/O$out" /Fnixpkgs "$PWD/my project/setup.iss"
          innoextract "$out/nixpkgs.exe"
          cmp app/readme.txt "my project/readme.txt"
        '';
    updateScript = nix-update-script {
      extraArgs = [
        # four-part tags are previews
        "--version-regex"
        "is-(\\d+)_(\\d+)_(\\d+)$"
      ];
    };
  };

  meta = {
    description = "Compiler for Inno Setup, a tool for creating Windows installers";
    homepage = "https://jrsoftware.org/isinfo.php";
    changelog = "https://jrsoftware.org/files/is${lib.versions.major finalAttrs.version}-whatsnew.htm";
    license = lib.licenses.unfreeRedistributable;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    maintainers = with lib.maintainers; [ liberodark ];
    # aarch64 Wine can't run x86 binaries
    platforms = [ "x86_64-linux" ];
    mainProgram = "iscc";
  };
})
