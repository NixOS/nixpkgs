{
  lib,
  fetchFromGitHub,
  bzip2,
  clangStdenv,
  gnustep-base,
  icu,
  installShellFiles,
  nix-update-script,
  runCommand,
  wavpack,
  xcbuildHook,
  zlib,
}:
clangStdenv.mkDerivation (finalAttrs: {
  pname = "unar";
  version = "1.10.8-unstable-2026-12-11";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "MacPaw";
    repo = "XADMaster";
    rev = "347adbcb3bd1936280afd99bc33d18e6bfe4837c";
    hash = "sha256-bpKsVakFVdss1MB0kjx/L1lBZrqZJHLQccx0X1twQng=";
  };

  postPatch = ''
    substituteInPlace unar.m lsar.m \
      --replace-fail "v1.10.7" "v${finalAttrs.version}"
  ''
  + (
    if clangStdenv.hostPlatform.isDarwin then
      ''
        substituteInPlace XADMaster.xcodeproj/project.pbxproj \
          --replace-fail "libstdc++.6.dylib" "libc++.1.dylib"
      ''
    else
      ''
        substituteInPlace Makefile.linux ../UniversalDetector/Makefile.linux \
          --replace-fail "-fgnu-runtime" "-fobjc-runtime=gnustep-2.0"
      ''
  );

  nativeBuildInputs = [
    installShellFiles
  ]
  ++ lib.optionals clangStdenv.hostPlatform.isDarwin [ xcbuildHook ];

  buildInputs = [
    bzip2
    icu
    wavpack
    zlib
  ]
  ++ lib.optionals clangStdenv.hostPlatform.isLinux [ gnustep-base ];

  makeFlags = [
    "OBJCC=${clangStdenv.cc.targetPrefix}cc"
    "CC=${clangStdenv.cc.targetPrefix}cc"
    "CXX=${clangStdenv.cc.targetPrefix}c++"
    "AR=${clangStdenv.cc.targetPrefix}ar"
  ];

  doCheck = clangStdenv.hostPlatform.isLinux;

  checkPhase = ''
    runHook preCheck

    $CC -std=gnu99 -I. -fobjc-runtime=gnustep-2.0 -fconstant-string-class=NSConstantString \
      CRC.m Tests/CRCFastRegression.m -o crc-fast-regression -lgnustep-base -lobjc
    ./crc-fast-regression

    runHook postCheck
  '';

  installPhase = ''
    runHook preInstall

    install -Dm555 -t $out/bin ${lib.optionalString clangStdenv.hostPlatform.isDarwin "Products/Release/"}{lsar,unar}

    runHook postInstall
  '';

  postInstall = ''
    installManPage Extra/lsar.1 Extra/unar.1
    installShellCompletion \
      --bash --name lsar Extra/lsar.bash_completion \
      --bash --name unar Extra/unar.bash_completion
  '';

  enableParallelBuilding = true;
  makefile = "Makefile.linux";

  postUnpack = ''
    cp -r --no-preserve=mode ${finalAttrs.passthru.universal-detector} UniversalDetector
  '';

  setupHook = ./setup-hook.sh;

  xcbuildFlags = [
    "-target"
    "unar"
    "-target"
    "lsar"
    "-configuration"
    "Release"
    "MACOSX_DEPLOYMENT_TARGET=${clangStdenv.hostPlatform.darwinMinVersion}"
  ];

  passthru = {
    tests.extract =
      runCommand "unar-test-extract" { nativeBuildInputs = [ finalAttrs.finalPackage ]; }
        ''
          mkdir in
          echo nixpkgs > in/a.txt
          tar -cJf in.tar.xz in
          lsar in.tar.xz | grep -F in/a.txt
          unar -o out in.tar.xz
          diff -r in out/in
          touch $out
        '';
    universal-detector = fetchFromGitHub {
      owner = "MacPaw";
      repo = "universal-detector";
      tag = "1.1";
      hash = "sha256-6X1HtXhRuRwBOq5TAtL1I/vBBZokZOXIQ+oaRFigtv8=";
    };
    updateScript = nix-update-script {
      extraArgs = [
        # skip the stray "v" release tag
        "--version-regex"
        "v(\\d.*)"
        "--version"
        "branch"
      ];
    };
  };

  meta = {
    description = "Archive unpacker program";
    longDescription = ''
      The Unarchiver is an archive unpacker program with support for the popular
      zip, RAR, 7z, tar, gzip, bzip2, LZMA, XZ, CAB, MSI, NSIS, EXE, ISO, BIN,
      and split file formats, as well as the old Stuffit, Stuffit X, DiskDouble,
      Compact Pro, Packit, cpio, compress (.Z), ARJ, ARC, PAK, ACE, ZOO, LZH,
      ADF, DMS, LZX, PowerPacker, LBR, Squeeze, Crunch, and other old formats.
    '';
    homepage = "https://theunarchiver.com";
    license = lib.licenses.lgpl21Plus;
    maintainers = with lib.maintainers; [ peterhoeg ];
    platforms = lib.platforms.unix;
    mainProgram = "unar";
  };
})
