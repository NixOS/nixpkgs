{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch2,
  callPackage,
  pkg-config,
  cmake,
  ninja,
  python3,
  qtshadertools,
  tdlib,
  tg_owt ? callPackage ./tg_owt.nix { inherit stdenv; },
  qtbase,
  qtsvg,
  qtwayland,
  kcoreaddons,
  lz4,
  xxhash,
  ffmpeg,
  protobuf,
  openal-soft,
  minizip-ng-compat,
  range-v3,
  tl-expected,
  hunspell,
  gobject-introspection,
  rnnoise,
  microsoft-gsl,
  boost,
  ada,
  pango,
  tlottie,
  libfido2,
  libavif,
  libheif,
  libjxl,
  libicns,
  wallet-engine,
  apple-sdk_15,
  swift,
  nix-update-script,
}:

# Main reference:
# - This package was originally based on the Arch package but all patches are now upstreamed:
#   https://git.archlinux.org/svntogit/community.git/tree/trunk/PKGBUILD?h=packages/telegram-desktop
# Other references that could be useful:
# - https://git.alpinelinux.org/aports/tree/testing/telegram-desktop/APKBUILD
# - https://github.com/void-linux/void-packages/blob/master/srcpkgs/telegram-desktop/template

let
  wallet-engine' = wallet-engine.overrideAttrs {
    patches = [
      (fetchpatch2 {
        url = "https://github.com/desktop-app/patches/raw/aec474953ff7ee9b6e4cd9b8658288ea86d124f3/wallet-engine.patch";
        hash = "sha256-uBkMl6P3v8RrLFuEtv6er4LmQB9CwMc8DWBjOJQEkIo=";
      })
    ];
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "materialgram-unwrapped";
  version = "7.3.1.1";

  src = fetchFromGitHub {
    owner = "kukuruzka165";
    repo = "materialgram";
    hash = "sha256-7ov8GtHTS8nUADwah8KEg9j88ksZ8Eb6SlZc3z83UaM=";
    tag = "v${finalAttrs.version}";
    fetchSubmodules = true;
  };

  patches = [
    # Fixed nixpkgs swift build missing runtime library paths
    (fetchpatch2 {
      url = "https://github.com/telegramdesktop/tdesktop/commit/e8a7ff26b34bc180c36a1a02b34a6c1d5878c3f5.patch?full_index=1";
      hash = "sha256-3XPbKeSGqsRZcCNzxRt0weMPtycOQdiZ8yRhIU8lgA0=";
    })
  ];

  postPatch = ''
    substituteInPlace Telegram/cmake/telegram_apple_swift_runtime.cmake \
     --replace-warn 'COMMAND "''${swift_bin_dir}/swift-stdlib-tool"' 'COMMAND true' \
     --replace-warn 'COMMAND xcrun swift-stdlib-tool'                'COMMAND true'
  '';

  nativeBuildInputs = [
    pkg-config
    cmake
    ninja
    python3
    qtshadertools
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    gobject-introspection
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    swift
  ];

  buildInputs = [
    qtbase
    qtsvg
    lz4
    xxhash
    ffmpeg
    openal-soft
    minizip-ng-compat
    range-v3
    tl-expected
    rnnoise
    tg_owt
    microsoft-gsl
    boost
    ada
    libfido2
    (tdlib.override { tde2eOnly = true; })
    tlottie
    wallet-engine'
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    protobuf
    qtwayland
    kcoreaddons
    hunspell
    pango
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    apple-sdk_15
    libicns
    libavif
    libheif
    libjxl
  ];

  dontWrapQtApps = true;

  cmakeFlags = [
    # We're allowed to used the API ID of the Snap package:
    (lib.cmakeFeature "TDESKTOP_API_ID" "611335")
    (lib.cmakeFeature "TDESKTOP_API_HASH" "d524b414d21f4d37f08684c1df41ac9c")
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    (lib.cmakeFeature "CMAKE_Swift_COMPILER_TARGET" stdenv.hostPlatform.swift.triple)
  ];

  installPhase = lib.optionalString stdenv.hostPlatform.isDarwin ''
    runHook preInstall

    mkdir -p $out/Applications
    cp -r ${finalAttrs.meta.mainProgram}.app $out/Applications
    ln -sr $out/{Applications/${finalAttrs.meta.mainProgram}.app/Contents/MacOS,bin}

    runHook postInstall
  '';

  passthru = {
    inherit tg_owt;
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Telegram Desktop fork with material icons and some improvements";
    longDescription = ''
      Telegram Desktop fork with Material Design and other improvements,
      which is based on the Telegram API and the MTProto secure protocol.
    '';
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    homepage = "https://kukuruzka165.github.io/materialgram/";
    changelog = "https://github.com/kukuruzka165/materialgram/releases/tag/v${finalAttrs.version}";
    maintainers = with lib.maintainers; [
      oluceps
      aleksana
      stellessia
    ];
    mainProgram = "materialgram";
  };
})
