{
  lib,
  cmake,
  fetchFromGitHub,
  libopus,
  openssl,
  pkg-config,
  rustPlatform,
  stdenv,
  ffmpeg-headless,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "xiu";
  version = "0.17.0";

  src = fetchFromGitHub {
    owner = "harlanc";
    repo = "xiu";
    rev = "v${finalAttrs.version}";
    hash = "sha256-pRumNWKAwxOmZ88X+B5xNC/LjNqvy4xoFcPdFNt0yok=";
  };

  cargoHash = "sha256-9mQ2Uta8aZQsWUHsnjqAXseeRzzkr7ASdkLtDwhl5x0=";

  nativeBuildInputs = [
    cmake
    pkg-config
    ffmpeg-headless
  ];

  buildInputs = [
    libopus
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    openssl
  ];

  # https://github.com/NixOS/nixpkgs/blob/master/doc/languages-frameworks/rust.section.md#tests-relying-on-the-structure-of-the-target-directory-tests-relying-on-the-structure-of-the-target-directory
  postPatch = ''
    substituteInPlace protocol/srt/tests/srt_tests.rs \
      --replace-fail "target/debug" "target/${stdenv.hostPlatform.rust.rustcTarget}/release"
  '';

  env.OPENSSL_NO_VENDOR = 1;

  meta = {
    description = "Simple, high performance and secure live media server in pure Rust (RTMP[cluster]/RTSP/WebRTC[whip/whep]/HTTP-FLV/HLS";
    homepage = "https://github.com/harlanc/xiu";
    changelog = "https://github.com/harlanc/xiu/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ cafkafk ];
    mainProgram = "xiu";
  };
})
