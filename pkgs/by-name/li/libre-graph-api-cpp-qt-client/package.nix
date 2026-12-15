{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  qt6,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libre-graph-api-cpp-qt-client";
  version = "1.0.8";

  src = fetchFromGitHub {
    owner = "opencloud-eu";
    repo = "libre-graph-api-cpp-qt-client";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Lskgu+fkHwv7U3Pd3BIefpDWml32gXtBzMhKy4v6+zg=";
  };

  sourceRoot = "${finalAttrs.src.name}/client";

  nativeBuildInputs = [ cmake ];
  buildInputs = [ qt6.qtbase ];
  dontWrapQtApps = true;

  meta = {
    description = "C++ Qt API for Libre Graph, a free API for cloud collaboration inspired by the MS Graph API";
    homepage = "https://owncloud.org";
    maintainers = with lib.maintainers; [ hellwolf ];
    platforms = lib.platforms.unix;
    license = lib.licenses.asl20;
    changelog = "https://github.com/owncloud/libre-graph-api-cpp-qt-client/releases/tag/v${finalAttrs.version}";
  };
})
