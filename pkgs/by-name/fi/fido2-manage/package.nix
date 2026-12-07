{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  check,
  copyDesktopItems,
  gdk-pixbuf,
  glib,
  glib-networking,
  hidapi,
  libayatana-appindicator,
  libcbor,
  librsvg,
  libsoup_3,
  makeDesktopItem,
  nix-update-script,
  openssl,
  pcsclite,
  pkg-config,
  rustPlatform,
  runCommand,
  udev,
  webkitgtk_4_1,
  wrapGAppsHook3,
  zlib,
}:

let
  # Single fetch shared by the main build, libt2piv and the Token2 patch
  # (which upstream bundles in the repo root).
  fido2ManSrc = fetchFromGitHub {
    owner = "token2";
    repo = "fido2-manage";
    tag = "0.2.3";
    hash = "sha256-WZM4i5+kVi7INAeXbt3uHhsjVi0Kxqxdy1al1kemM8w=";
  };

  # libfido2 pinned to 1.15.0 and patched with Token2's CCID-tunnel /
  # credentialManagement fixes; statically linked into the binaries so a
  # system libfido2 can never shadow it (upstream's documented build).
  token2-libfido2 = stdenv.mkDerivation (finalAttrs: {
    pname = "token2-libfido2";
    version = "1.15.0";

    src = fetchFromGitHub {
      owner = "Yubico";
      repo = "libfido2";
      tag = finalAttrs.version;
      hash = "sha256-NluGnAYCvRUWDoD7NUIxuLjK11rHEydUh00DSYSAFzY=";
    };

    # Upstream applies this with `git apply --ignore-whitespace`; keep the
    # same leniency since some hunks were authored against a worktree.
    postPatch = ''
      patch -p1 --batch --ignore-whitespace < ${fido2ManSrc}/libfido2-token2.patch
    '';

    nativeBuildInputs = [
      cmake
      pkg-config
    ];

    buildInputs = [
      libcbor
      openssl
      zlib
    ]
    ++ lib.optionals stdenv.hostPlatform.isLinux [
      pcsclite
      udev
    ]
    ++ lib.optionals stdenv.hostPlatform.isDarwin [ hidapi ];

    cmakeFlags = [
      "-DBUILD_TOOLS=OFF"
      "-DBUILD_EXAMPLES=OFF"
      "-DBUILD_MAN_PAGES=OFF"
      "-DUSE_PCSC=ON"
      "-DBUILD_STATIC_LIBS=ON"
      "-DBUILD_SHARED_LIBS=OFF"
      # Absolute ${output}/lib would double up in the generated .pc file
      # (`${prefix}//nix/store/.../lib`), so keep the relative default and let
      # the multi-output handling join it with the prefix.
      "-DCMAKE_INSTALL_LIBDIR=lib"
    ]
    ++ lib.optionals stdenv.hostPlatform.isLinux [ "-DNFC_LINUX=ON" ];

    # possible redefinition of _FORTIFY_SOURCE (same workaround as nixpkgs' libfido2)
    hardeningDisable = [ "fortify3" ];

    meta = {
      description = "libfido2 with Token2 CCID-tunnel patches (statically linked into fido2-manage)";
      homepage = "https://github.com/Yubico/libfido2";
      license = lib.licenses.bsd2;
      platforms = lib.platforms.unix;
    };
  });

  # The PIV library built from token2-piv-tool (SONAME libt2piv.so.2).
  # Upstream's Linux build only ever builds the t2piv_shared target.
  libt2piv = stdenv.mkDerivation (finalAttrs: {
    pname = "libt2piv";
    version = "2.7.3";

    src = fido2ManSrc;

    sourceRoot = "${finalAttrs.src.name}/token2-piv-tool";

    nativeBuildInputs = [
      cmake
      pkg-config
    ];

    buildInputs = [
      check
      openssl
      pcsclite
      zlib
    ];

    cmakeFlags = [
      "-DBUILD_ONLY_LIB=ON"
      "-DGENERATE_MAN_PAGES=OFF"
    ];

    buildFlags = [
      "t2piv_shared"
      "test_basic"
      "test_api"
      "test_aes"
    ];

    doCheck = true;

    # `test_parse_key` is excluded: it fails identically on pristine upstream
    # 0.2.2 (its expected byte array does not match the hex-decoded input), so
    # it is an upstream test-data bug, not a packaging regression.
    checkPhase = ''
      runHook preCheck
      export LD_LIBRARY_PATH=$PWD/lib:$LD_LIBRARY_PATH
      for t in test_basic test_api test_aes; do
        echo "== $t =="
        ./lib/tests/$t
      done
      runHook postCheck
    '';

    installPhase = ''
      runHook preInstall
      mkdir -p $out/lib
      cp -a lib/libt2piv.so* $out/lib/
      runHook postInstall
    '';

    meta = {
      description = "Token2 PIV library (libt2piv) from token2-piv-tool";
      homepage = "https://github.com/token2/fido2-manage";
      license = lib.licenses.bsd2;
      platforms = lib.platforms.linux;
    };
  });
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "fido2-manage";
  version = "0.2.3";
  __structuredAttrs = true;
  strictDeps = true;

  src = fido2ManSrc;

  cargoRoot = "token2-piv-gui/src-tauri";
  buildAndTestSubdir = finalAttrs.cargoRoot;
  cargoLock.lockFile = ./Cargo.lock;

  env = {
    OPENSSL_NO_VENDOR = 1;
    T2PIV_LIB_DIR = "${libt2piv}/lib";
    FIDO2_LIB_DIR = "${token2-libfido2}/lib";
    FIDO2_LINK_STATIC = "1";
    FIDO2_LIB_NAME = "fido2";
  };

  # tauri.conf.json declares bundle resources "libs/*", resolved relative to
  # src-tauri; the glob must match at least one file or tauri-build aborts.
  # postPatch runs before the cargo build script (and before `cargo check`).
  postPatch = ''
    mkdir -p token2-piv-gui/src-tauri/libs
    touch token2-piv-gui/src-tauri/libs/.keep
  '';

  doCheck = false;

  nativeBuildInputs = [
    pkg-config
    copyDesktopItems
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ wrapGAppsHook3 ];

  buildInputs = [
    libcbor
    libt2piv
    openssl
    pcsclite
    udev
    zlib
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    gdk-pixbuf
    glib
    glib-networking
    libayatana-appindicator
    librsvg
    libsoup_3
    webkitgtk_4_1
  ];

  passthru = {
    inherit libt2piv token2-libfido2;
    tests = {
      # Headless smoke test: the CLI must start and answer its no-device
      # paths without a token plugged in, which is all CI can assert.
      smoke = runCommand "fido2-manage-smoke" { nativeBuildInputs = [ finalAttrs.finalPackage ]; } ''
        set -eu

        # No token plugged in: -json -list is an empty JSON array.
        test "$(fido2-manage -json -list)" = "[]"

        # Bare invocation reports no devices and succeeds.
        fido2-manage >dev.txt
        grep -q "No FIDO2 devices found" dev.txt

        # An unknown command is a usage error: nonzero exit, message on
        # stderr. Match on the exit status only, so the test does not
        # depend on the locale the sandbox happens to provide.
        if fido2-manage -definitely-not-a-command 2>err.txt; then
          echo "unknown command unexpectedly succeeded" >&2
          exit 1
        fi
        test -s err.txt

        touch $out
      '';
    };
    updateScript = nix-update-script { };
  };

  desktopItems = [
    (makeDesktopItem {
      name = "token2-key-manager";
      desktopName = "Token2 Key Manager";
      comment = "Manage FIDO2 security keys, with PIV and OTP";
      exec = "token2-key-manager";
      icon = "token2-key-manager";
      categories = [
        "Utility"
        "Security"
      ];
    })
  ];

  postInstall = ''
    install -Dm644 token2-piv-gui/src-tauri/icons/icon.png \
      $out/share/icons/hicolor/256x256/apps/token2-key-manager.png
  '';

  meta = {
    description = "An open-source FIDO2 key management tool (additionally with a GUI and OTP and PIV features) under different platforms";
    homepage = "https://github.com/token2/fido2-manage";
    changelog = "https://github.com/token2/fido2-manage/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.bsd2;
    maintainers = with lib.maintainers; [
      Srylax
      paepcke
    ];
    mainProgram = "fido2-manage";
    platforms = lib.platforms.linux;
  };
})
