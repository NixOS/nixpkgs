{
  lib,
  stdenv,
  SDL2,
  cmake,
  fetchFromGitHub,
  fetchpatch2,
  ffmpeg,
  libx11,
  libxdmcp,
  libxcb,
  lua5_1,
  minizip,
  pkg-config,
  qt5,
  qt6,
  x264,
  # Configurable options
  ___qtVersion ? "5",
}:

let
  qtVersionDictionary = {
    "5" = qt5;
    "6" = qt6;
  };
  inherit (qtVersionDictionary.${___qtVersion}) qttools wrapQtAppsHook;
in
assert lib.elem ___qtVersion [
  "5"
  "6"
];
stdenv.mkDerivation (finalAttrs: {
  pname = "fceux";
  version = "2.6.6-unstable-2026-04-13";

  src = fetchFromGitHub {
    owner = "TASEmulators";
    repo = "fceux";
    rev = "1e1168db6662ce86848460b5d078e17c6dc6e2ce";
    hash = "sha256-FHNMDvEMgKnZjpm0DEN2rj0aI3T244zfcS+NEYWytaU=";
  };

  patches = [
    # https://github.com/TASEmulators/fceux/pull/834
    ./0001-cmake-fix-qt6-build-on-linux.patch
    (fetchpatch2 {
      name = "CVE-2026-136918.patch";
      url = "https://github.com/TASEmulators/fceux/commit/d9132c2a37bf05e31b8a09f9ad938d46ff193bf1.patch?full_index=1";
      hash = "sha256-yNdHgS3yDTdnDt5ydb/llpFA4B49xPLJArIMRaCJGGc=";
    })
    # Needed for the CVE-2026-136919 patch to apply
    (fetchpatch2 {
      name = "ines-read-raw-prg-chr-sizes.patch";
      url = "https://github.com/TASEmulators/fceux/commit/183618a82200dab98abc7e185f78c1f45572a0ac.patch?full_index=1";
      hash = "sha256-cAxUxs6abTzjBiTNbADoBB5wPGcqnlMjlj88rtdVkaU=";
    })
    (fetchpatch2 {
      name = "CVE-2026-136919.patch";
      url = "https://github.com/TASEmulators/fceux/commit/98b5fb2ea4ec6284d2d5b0180e81f648f4f68f9c.patch?full_index=1";
      hash = "sha256-PUGBdjag5a2lIXQgb5C2vwasNy784mWMex8USzn8ApY=";
    })
    (fetchpatch2 {
      name = "CVE-2026-142492.patch";
      url = "https://github.com/TASEmulators/fceux/commit/245b4190453a47e76814227facba320531cf0c51.patch?full_index=1";
      hash = "sha256-yevlW6H+WUuizkDSrN2zvLLiGhvDQRD3WUQPM7aXnco=";
    })
  ];

  nativeBuildInputs = [
    cmake
    pkg-config
    wrapQtAppsHook
  ];

  buildInputs = [
    SDL2
    ffmpeg
    libx11
    libxdmcp
    libxcb
    lua5_1
    minizip
    qttools
    x264
  ];

  strictDeps = true;

  postInstall = ''
    substituteInPlace $out/share/applications/fceux.desktop \
      --replace-fail "/usr/bin/" "" \
      --replace-fail "/usr/share/pixmaps/" ""
  '';

  meta = {
    homepage = "http://www.fceux.com";
    description = "Nintendo Entertainment System (NES) Emulator";
    changelog = "https://github.com/TASEmulators/fceux/blob/${finalAttrs.src.rev}/changelog.txt";
    license = with lib.licenses; [ gpl2Plus ];
    mainProgram = "fceux";
    maintainers = with lib.maintainers; [ kuflierl ];
    platforms = lib.platforms.linux;
  };
})
