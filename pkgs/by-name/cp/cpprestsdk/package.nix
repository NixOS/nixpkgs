{
  boost186,
  cmake,
  fetchFromGitHub,
  lib,
  openssl,
  stdenv,
  websocketpp,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "cpprestsdk";
  version = "2.10.19";

  src = fetchFromGitHub {
    owner = "microsoft";
    repo = "cpprestsdk";
    tag = "v${finalAttrs.version}";
    hash = "sha256-zKam91x6wbG0vOxFXGQI/RKFf+fXGbn166YTjZUJ6yY=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  patches = [
    # boost_atomic and boost_system are header-only since boost 1.75/1.69
    # and are no longer installed as CMake components by our boost, so they
    # cannot be requested here.
    ./no-header-only-boost-components.patch
  ];

  nativeBuildInputs = [ cmake ];

  buildInputs = [
    # cpprestsdk uses the boost::asio io_service API that boost 1.87 removed,
    # and it is archived upstream, so build it against the last compatible
    # boost.
    boost186
    openssl
    websocketpp
    zlib
  ];

  cmakeFlags = [
    (lib.cmakeBool "BUILD_TESTS" false)
    (lib.cmakeBool "BUILD_SAMPLES" false)
    (lib.cmakeBool "WERROR" false)
  ];

  meta = {
    description = "Asynchronous C++ library for cloud-based client-server communication";
    longDescription = ''
      The C++ REST SDK is a Microsoft project for cloud-based client-server
      communication in native code using a modern asynchronous C++ API
      design. It is in maintenance mode, but still widely used for HTTP(S)
      and WebSocket clients and servers.
    '';
    homepage = "https://github.com/microsoft/cpprestsdk";
    changelog = "https://github.com/microsoft/cpprestsdk/blob/v${finalAttrs.version}/changelog.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ eymeric ];
    platforms = lib.platforms.unix;
  };
})
