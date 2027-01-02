{
  stdenv,
  lib,
  python3,
  fetchzip,
  testers,
  versionCheckHook,
  valgrind,
  valgrindSupport ?
    lib.meta.availableOn stdenv.hostPlatform valgrind && !(valgrind.meta.broken or false),
  librandombytes,
  libcpucycles,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "lib1305";
  version = "20250415";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchzip {
    url = "https://lib1305.cr.yp.to/lib1305-${finalAttrs.version}.tar.gz";
    hash = "sha256-QB8yd+Ul20HhUjGG/ou4lX67wUajjxqIZBbBKMTWMTU=";
  };

  patches = [
    ./environment-variable-tools.patch
    ./fulltest-main-guard.patch
    ./fulltest-no-valgrind.patch
  ];

  postPatch = ''
    patchShebangs configure
    patchShebangs scripts-build
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    find . -name '*.S' -type f -exec \
      sed -i '/^\.section\t\.note\.GNU-stack,"",@progbits/d' {} +
  '';

  # NOTE: lib1305 uses a custom Python `./configure`: it does not expect standard
  # autoconfig --build --host etc. arguments
  configurePhase = ''
    runHook preConfigure
    ./configure --host=${stdenv.hostPlatform.system} --prefix=$out ${lib.optionalString stdenv.hostPlatform.isDarwin "--darwin"} ${
      lib.optionalString (!valgrindSupport) "--no-valgrind"
    }
    runHook postConfigure
  '';

  nativeBuildInputs = [
    (python3.withPackages (ps: [ ps.capstone ]))
  ]
  ++ lib.optionals valgrindSupport [
    valgrind
  ];
  buildInputs = [
    librandombytes
    libcpucycles
  ]
  ++ lib.optionals valgrindSupport [
    valgrind
  ];

  preFixup = lib.optionalString stdenv.hostPlatform.isDarwin ''
    install_name_tool -id "$out/lib/lib1305.1.dylib" "$out/lib/lib1305.1.dylib"
    for f in $out/bin/*; do
      if [[ "$f" != "$out/bin/lib1305-fulltest" ]]; then
        install_name_tool -change "lib1305.1.dylib" "$out/lib/lib1305.1.dylib" "$f"
      fi
    done
  '';

  nativeInstallCheckInputs = [
    versionCheckHook
  ];
  doInstallCheck = true;
  versionCheckProgram = "${placeholder "out"}/bin/lib1305-test";
  versionCheckProgramArg = "--version";

  installCheckPhase = ''
    runHook preInstallCheck
    $out/bin/lib1305-test
  ''
  + lib.optionalString valgrindSupport ''
    env valgrind_multiplier=1 valgrind -q --error-exitcode=99 $out/bin/lib1305-test
  ''
  + ''
    runHook postInstallCheck
  '';

  passthru = {
    updateScript = ./update.sh;
    tests = {
      # Requires BMI2 on x86_64 hosts (upstream fails with "CPU does not support implementation" otherwise).
      fulltest = testers.runCommand {
        name = "lib1305-fulltest";
        nativeBuildInputs = [
          finalAttrs.finalPackage
          python3
        ]
        ++ lib.optionals valgrindSupport [ valgrind ];
        script = ''
          THREADS=$NIX_BUILD_CORES python3 ${lib.getExe' finalAttrs.finalPackage "lib1305-fulltest"}
          touch "$out"
        '';
      };
    };
  };

  meta = {
    homepage = "https://lib1305.cr.yp.to";
    description = "Microlibrary for Poly1305 hashing";
    changelog = "https://lib1305.cr.yp.to/download.html";
    license =
      # Upstream specifies the public domain licenses with the terms here https://lib1305.cr.yp.to/license.html
      lib.licenses.OR [
        lib.licenses.publicDomain
        lib.licenses.cc0
        lib.licenses.bsd0
        lib.licenses.mit
        lib.licenses.mit0
      ];
    teams = with lib.teams; [ ngi ];
    # This supports whatever platforms libcpucycles supports
    inherit (libcpucycles.meta) platforms;
  };
})
