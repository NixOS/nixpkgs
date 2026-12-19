{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  python3,
  eigen,
  fmt,
  nlohmann_json,
  valijson,
  enableShared ? !stdenv.hostPlatform.isStatic,
  enableStatic ? !enableShared,
}:

assert lib.assertMsg (
  enableShared || enableStatic
) "coolprop: at least one of enableShared or enableStatic must be true";

let
  # Dependencies fetched via CPM.cmake at cmake configure time.
  # When updating this package, verify and update the GIT_TAG commit hashes
  # from cmake/dependencies.cmake.

  # CoolProp's src/boost_charconv.cpp directly #includes
  # "libs/charconv/src/from_chars.cpp" to compile Boost.CharConv into
  # libCoolProp with hidden symbol visibility (avoiding a runtime Boost
  # dependency). nixpkgs' boost.dev only installs public headers and does not
  # ship libs/charconv/src, so we use CoolProp's pinned boost-headers subset.
  boost_headers_src = fetchFromGitHub {
    owner = "CoolProp";
    repo = "boost-headers";
    rev = "bb87178a4c27171ed91bfa9f314c0a71a8abcb8f";
    hash = "sha256-djo304RSFjY2coDPD1VrMirkdQ5YZHjjYdfMtkrV/fo=";
  };

  if97_src = fetchFromGitHub {
    owner = "CoolProp";
    repo = "IF97";
    rev = "50b6559a7dd91e5b88fd681b86ba52f221ef40c3";
    hash = "sha256-u5OVzI7mWTi7jxvz0v9qoNPax+HneiqqiffjCe6XOkU=";
  };

  refprop_headers_src = fetchFromGitHub {
    owner = "CoolProp";
    repo = "REFPROP-headers";
    rev = "b4faab1b73911c32c4b69c526c7e92f74edb67de";
    hash = "sha256-mfGglyfF7NjkpsWSMwqYWSSH+d6PH9ey7MasLznARQA=";
  };

  multicomplex_src = fetchFromGitHub {
    owner = "usnistgov";
    repo = "multicomplex";
    rev = "39bf9ca52c7882ff0788bb9087c7548ebd8fba4c";
    hash = "sha256-iFcOl3BPZarRGE/rd5mC7KAFrX2ooOAvx5z/efBSg/8=";
  };

  msgpack_c_src = fetchFromGitHub {
    owner = "msgpack";
    repo = "msgpack-c";
    rev = "919908742b4fdbc575e77fe1a8657e70c9573c44";
    hash = "sha256-kg4mpNiigfZ59ZeL8LXEHwtkLU8Po+vgRcUcgTJd+h4=";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "coolprop";
  version = "8.1.0";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "CoolProp";
    repo = "CoolProp";
    tag = "v${finalAttrs.version}";
    hash = "sha256-jyt5aGNw8Ut+frBWBq7DMvqD0ThUkCh/DXmxLCX42nY=";
  };

  nativeBuildInputs = [
    cmake
    pkg-config
    python3
  ];

  # Public C++ headers include Eigen and fmt, and both CoolPropConfig.cmake and
  # coolprop.pc require them when COOLPROP_VENDOR_THIRD_PARTY=OFF.
  propagatedBuildInputs = [
    eigen
    fmt
  ];

  buildInputs = [
    nlohmann_json
    valijson
  ];

  cmakeFlags = [
    (lib.cmakeBool "COOLPROP_INSTALL_CMAKE_PACKAGE" true)
    (lib.cmakeBool "COOLPROP_INSTALL_FLAT_HEADERS" false)
    (lib.cmakeBool "COOLPROP_INSTALL_LEGACY_LAYOUT" false)
    (lib.cmakeBool "COOLPROP_NO_EXAMPLES" true)
    (lib.cmakeBool "COOLPROP_SHARED_LIBRARY" enableShared)
    (lib.cmakeBool "COOLPROP_STATIC_LIBRARY" enableStatic)
    (lib.cmakeBool "COOLPROP_VENDOR_THIRD_PARTY" false)
    (lib.cmakeBool "FORCE_BITNESS_NATIVE" true)
    "-DCPM_IF97_SOURCE=${if97_src}"
    "-DCPM_REFPROP_headers_SOURCE=${refprop_headers_src}"
    "-DCPM_boost_headers_SOURCE=${boost_headers_src}"
    "-DCPM_msgpack-c_SOURCE=${msgpack_c_src}"
    "-DCPM_multicomplex_SOURCE=${multicomplex_src}"
    "-DCPM_nlohmann_json_SOURCE=${nlohmann_json}"
    "-DCPM_valijson_SOURCE=${valijson}"
  ];

  passthru = {
    cpmSources = {
      boost_headers = boost_headers_src;
      IF97 = if97_src;
      REFPROP_headers = refprop_headers_src;
      multicomplex = multicomplex_src;
      msgpack_c = msgpack_c_src;
    };
    updateScript = ./update.sh;
  };

  meta = {
    description = "Thermophysical property database and code for fluids";
    homepage = "http://www.coolprop.org";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ hzeller ];
    platforms = lib.platforms.all;
  };
})
