{
  lib,
  stdenv,
  fetchFromGitHub,
  callPackage,
  rustPlatform,
  cargo,
  rustc,
  pkg-config,
  cmake,
  ninja,
  python3,
  tdlib,
  tg_owt ? callPackage ./tg_owt.nix { inherit stdenv; },
  kdePackages,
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
  pango,
  libpulseaudio,
  tlottie,
  tinyasr,
  tinylid,
  tmath,
  tmarkdown,
  libfido2,
  libavif,
  libheif,
  libjxl,
  libicns,
  wallet-engine,
  apple-sdk_15,
  swift,
  darwin,
  nix-update-script,
}:

# Main reference:
# - This package was originally based on the Arch package but all patches are now upstreamed:
#   https://git.archlinux.org/svntogit/community.git/tree/trunk/PKGBUILD?h=packages/telegram-desktop
# Other references that could be useful:
# - https://git.alpinelinux.org/aports/tree/testing/telegram-desktop/APKBUILD
# - https://github.com/void-linux/void-packages/blob/master/srcpkgs/telegram-desktop/template

stdenv.mkDerivation (finalAttrs: {
  pname = "telegram-desktop-unwrapped";
  version = "7.5.3";

  src = fetchFromGitHub {
    owner = "telegramdesktop";
    repo = "tdesktop";
    rev = "v${finalAttrs.version}";
    fetchSubmodules = true;
    hash = "sha256-/Kc6dHcjPkqWPBQZXca78bcSANC2BXY+Jcw3/pM4H9M=";
  };

  patches = [
    ./telegram-desktop-macos-widget-helper.patch
  ];

  cargoRoot = "Telegram/ThirdParty/twidget/rust";

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs)
      pname
      version
      src
      cargoRoot
      ;
    hash = "sha256-NAjFvRuwebJ3sWVNhnEfyzBa3i8MTFG3lHJ7f3Keqb4=";
  };

  postPatch = ''
    substituteInPlace Telegram/cmake/telegram_apple_swift_runtime.cmake \
     --replace-warn 'COMMAND "''${swift_bin_dir}/swift-stdlib-tool"' 'COMMAND true' \
     --replace-warn 'COMMAND xcrun swift-stdlib-tool'                'COMMAND true'
  '';

  nativeBuildInputs = [
    pkg-config
    cargo
    rustc
    rustPlatform.cargoSetupHook
    cmake
    ninja
    python3
    kdePackages.qtshadertools
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    gobject-introspection
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    swift
    darwin.sigtool
  ];

  buildInputs = [
    kdePackages.qtbase
    kdePackages.qtsvg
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
    libfido2
    (tdlib.override { tde2eOnly = true; })
    tlottie
    tinyasr
    tinylid
    tmath
    tmarkdown
    wallet-engine
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    protobuf
    kdePackages.qtwayland
    kdePackages.kcoreaddons
    hunspell
    pango
    libpulseaudio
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

  stripExclude = lib.optionals stdenv.hostPlatform.isDarwin [
    "TelegramWidgetHelper"
  ];

  passthru = {
    inherit tg_owt;
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Telegram Desktop messaging app";
    longDescription = ''
      Desktop client for the Telegram messenger, based on the Telegram API and
      the MTProto secure protocol.
    '';
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    homepage = "https://desktop.telegram.org/";
    changelog = "https://github.com/telegramdesktop/tdesktop/releases/tag/v${finalAttrs.version}";
    maintainers = with lib.maintainers; [ nickcao ];
    mainProgram = "Telegram";
  };
})
