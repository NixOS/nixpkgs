{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  qcbor,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "qcomtee";
  version = "1.0.2";

  src = fetchFromGitHub {
    owner = "qualcomm";
    repo = "quic-teec";
    tag = "v${finalAttrs.version}";
    hash = "sha256-i3rj0DmFPlch5E/9P5wxQ9aiBYtFxaKVjo0tR4UoV7o=";
  };

  nativeBuildInputs = [ cmake ];
  buildInputs = [ qcbor ];

  cmakeFlags = [
    (lib.cmakeBool "BUILD_UNITTEST" true)
    (lib.cmakeFeature "QCBOR_DIR_HINT" "${qcbor}")
  ];

  postInstall = ''
    install -Dm755 tests/qcomteetest "$out/bin/qcomteetest"
  '';

  strictDeps = true;
  __structuredAttrs = true;
  enableParallelBuilding = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Qualcomm QTEE client library and diagnostics";
    homepage = "https://github.com/qualcomm/quic-teec";
    changelog = "https://github.com/qualcomm/quic-teec/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ dmfrpro ];
    platforms = lib.platforms.linux;
    mainProgram = "qcomteetest";
  };
})
