{
  stdenv,
  lib,
  fetchFromGitHub,
  cmake,
  pkg-config,
  curl,
  icu,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "xerces-c";
  version = "3.3.0";

  src = fetchFromGitHub {
    owner = "apache";
    repo = "xerces-c";
    tag = "v${finalAttrs.version}";
    hash = "sha256-zdyA3+4TjE3oDZcWHBH7PyUXY2Z0sxoXEM0F8wrMxko=";
  };

  postPatch = ''
    substituteInPlace CMakeLists.txt \
      --replace-fail "set(CMAKE_CXX_STANDARD 14)" "set(CMAKE_CXX_STANDARD 17)"
  '';

  nativeBuildInputs = [
    cmake
    pkg-config
  ];

  buildInputs = [
    curl
    icu
  ];

  cmakeFlags = [
    # Disable SSE2 extensions on platforms for which they are not enabled by default
    (lib.cmakeBool "sse2" false)
    (lib.cmakeFeature "network-accessor" "curl")
    (lib.cmakeFeature "transcoder" "icu")
  ];

  enableParallelBuilding = true;

  meta = {
    homepage = "https://xerces.apache.org/xerces-c/";
    description = "Validating XML parser written in a portable subset of C++";
    maintainers = with lib.maintainers; [ evanwporter ];
    license = lib.licenses.asl20;
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
