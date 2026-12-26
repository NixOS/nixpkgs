{
  boost186,
  cmake,
  fetchFromGitHub,
  gitMinimal,
  hidapi,
  lib,
  libsodium,
  libusb1,
  openssl,
  pkg-config,
  protobuf_21,
  python3,
  rapidjson,
  readline,
  src,
  coin,
  stdenv,
  udev,
  unbound,
  zeromq,
}:

let
  bcUr = fetchFromGitHub {
    owner = "MrCyjaneK";
    repo = "bc-ur";
    rev = "d82e7c753e710b8000706dc3383b498438795208";
    hash = "sha256-96mD5YqlJd4R5lRbavxREwaEdxp/o1bUeOjh+FEkXTw=";
  };

  polyseed = fetchFromGitHub {
    owner = "tevador";
    repo = "polyseed";
    rev = "bd79f5014c331273357277ed8a3d756fb61b9fa1";
    hash = "sha256-Vuo2FydkCNnS7OrkcevjZsqz49RzLiRq48BIg37K/AQ=";
  };

  randomwow = fetchFromGitHub {
    owner = "MrCyjaneK";
    repo = "randomwow";
    rev = "cd137b1ea7bb9f0bcb5e77b39a5c1e08ca4b4fed";
    hash = "sha256-SrYrcCAIvt0kZwVhwD46XJwacyAB9kZTyEyHxtxvrHM=";
  };

  utf8proc = fetchFromGitHub {
    owner = "JuliaStrings";
    repo = "utf8proc";
    rev = "3de4596fbe28956855df2ecb3c11c0bbc3535838";
    hash = "sha256-DNnrKLwks3hP83K56Yjh9P3cVbivzssblKIx4M/RKqw=";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "cake-wallet-${coin}-c";
  version = "0.18.4.6-rc2-unstable-2026-10-05";
  inherit src;

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [
    cmake
    gitMinimal
    pkg-config
    python3
  ];

  buildInputs = [
    boost186
    hidapi
    libsodium
    libusb1
    openssl
    rapidjson
    readline
    stdenv.cc.cc.lib
    udev
    unbound
    zeromq
  ]
  ++ lib.optional (coin == "monero") protobuf_21;

  # The upstream patches add submodules that git apply cannot populate.
  postPatch = ''
    for patch in patches/${coin}/*.patch; do
      git apply --directory=${coin} \
        --exclude=${coin}/external/{bc-ur,polyseed,randomwow,randomx,utf8proc} \
        "$patch"
    done
    ln -s ${bcUr} ${coin}/external/bc-ur
    ln -s ${polyseed} ${coin}/external/polyseed
    ln -s ${utf8proc} ${coin}/external/utf8proc
  ''
  + lib.optionalString (coin == "wownero") ''
    rm -rf wownero/external/randomwow
    ln -s ${randomwow} wownero/external/randomwow
  '';

  cmakeDir = "../${coin}_libwallet2_api_c";
  cmakeFlags = [
    (lib.cmakeFeature "MONERO_FLAVOR" coin)
    (lib.cmakeFeature "HOST_ABI" stdenv.hostPlatform.config)
    (lib.cmakeFeature "OUTPUT_MODE" "SHARED")
    (lib.cmakeBool "MANUAL_SUBMODULES" true)
    # Loading both sets of Trezor protobuf definitions crashes the wallet
    (lib.cmakeBool "USE_DEVICE_TREZOR" (coin == "monero"))
    (lib.cmakeFeature "Readline_ROOT_DIR" "${lib.getDev readline}")
    (lib.cmakeFeature "CMAKE_SHARED_LINKER_FLAGS" "-Wl,-z,noexecstack")
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 -t "$out/lib" lib${coin}_wallet2_api_c.so
    cp -P ${coin}_build/external/polyseed/libpolyseed.so* "$out/lib/"
    # CMake points libpolyseed at the build directory
    patchelf --set-rpath "$out/lib:${lib.makeLibraryPath finalAttrs.buildInputs}" \
      "$out/lib/lib${coin}_wallet2_api_c.so"
    runHook postInstall
  '';

  meta = {
    description = "C wallet library for ${coin}";
    homepage = "https://github.com/MrCyjaneK/monero_c";
    license = lib.licenses.lgpl3Only;
    platforms = lib.platforms.linux;
  };
})
